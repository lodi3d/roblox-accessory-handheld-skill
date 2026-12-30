"""Run tests in a disposable baseplate using the official Studio CLI."""
import argparse
import base64
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile


def geometry(path):
    """Read the specific one-mesh test file. No general purpose importer."""
    raw = path.read_bytes()
    size, = struct.unpack_from("<I", raw, 12)
    info = json.loads(raw[20:20 + size])
    primitive = info["meshes"][0]["primitives"][0]
    assert len(info["meshes"]) == len(info["meshes"][0]["primitives"]) == 1
    assert primitive.get("mode", 4) == 4
    assert all(not set(node).intersection({"translation", "rotation", "scale", "matrix"})
               for node in info["nodes"])

    def attr(index, element_size):
        accessor = info["accessors"][index]
        view = info["bufferViews"][accessor["bufferView"]]
        assert view.get("byteStride", element_size) == element_size
        start = 28 + size + view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
        block = raw[start:start + accessor["count"] * element_size]
        return base64.b64encode(block).decode("ascii")

    pos = primitive["attributes"]["POSITION"]
    idx = primitive["indices"]
    assert info["accessors"][pos]["componentType"] == 5126
    assert info["accessors"][idx]["componentType"] == 5123
    return attr(pos, 12), attr(idx, 2)


def run_native():
    args = argparse.ArgumentParser()
    args.add_argument("studio", type=Path, help="path to the Roblox Studio executable")
    args.add_argument("--r15", action="store_true",
                      help="test a generated R15 rig in a temporary Studio server")
    parsed = args.parse_args()
    exe = parsed.studio.resolve(strict=True)
    root = Path(__file__).resolve().parents[1]
    with tempfile.TemporaryDirectory() as folder:
        script = Path(folder, "sample.luau")
        output = Path(folder, "sample.log")
        code = ""
        for name, source in [("Fit", "src/Fit.luau"), ("run", "tests/cases.luau")]:
            code += f"local {name}=(function()\n" + (root / source).read_text() + "\nend)()\n"
        positions, indices = geometry(root / "examples" / "FieldLantern.glb")
        code += f'local positions = "{positions}"\nlocal indices = "{indices}"\n'
        code += (root / "tests/mesh.luau").read_text()
        if parsed.r15:
            code += (root / "tests/r15.luau").read_text()
            if "]====]" in code:
                raise ValueError("unexpected embedded delimiter in test source")
            wrapper = (root / "tests/server.luau").read_text()
            code = wrapper.replace("__TEST_CODE__", code)
        else:
            code += (root / "tests/native.luau").read_text()
        script.write_text(code, encoding="utf-8")
        cli = [str(exe), "--task", "RunScript", "--runScriptFile", str(script),
               "--outputFile", str(output), "--quitAfterExecution"]
        if sys.platform == "darwin":
            cli.append("--background")
        result = subprocess.run(cli, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=240)
        log = output.read_text(encoding="utf-8", errors="replace") if output.is_file() else ""
        lines = (log + "\n" + result.stdout.decode("utf-8", errors="replace")).splitlines()
        if parsed.r15:
            for line in lines:
                if "R15_REPORT " not in line or "print(" in line:
                    continue
                raw = line.split("R15_REPORT ", 1)[1].strip()
                if not raw.startswith("{"):
                    raise SystemExit(raw[:240])
                report = json.loads(raw)
                if (report["part"] != "RightHand" or report["triangles"] != 4896
                        or report["rig"] != "R15" or report["mode"] != "Studio server"
                        or not report["rejectedOffset"] or not report["joint"]
                        or len(report["errorsAfterMove"]) != 3
                        or not all(0 <= v < .001 for v in [
                            report["previewError"], report["initialError"], *report["errorsAfterMove"]
                        ])):
                    raise SystemExit("Incomplete or failed R15 report")
                print(json.dumps(report, sort_keys=True, indent=2))
                return
            raise SystemExit("No R15 report. Check local Studio and test-server access.")
        report = next((ln for ln in lines if "PASS_RESULT " in ln and "print(" not in ln), None)
        if not report:
            errors = [ln[-280:] for ln in lines if ("CreatorError" in ln or "assertion failed" in ln)]
            raise SystemExit("No PASS_RESULT in Studio output. " + "\n".join(errors[-5:]))
        print("PASS_RESULT " + report.split("PASS_RESULT ", 1)[1])


if __name__ == "__main__":
    run_native()
