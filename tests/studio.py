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
    exe = args.parse_args().studio.resolve(strict=True)
    root = Path(__file__).resolve().parents[1]
    with tempfile.TemporaryDirectory() as folder:
        script = Path(folder, "sample.luau")
        output = Path(folder, "sample.log")
        code = ""
        for name, source in [("Fit", "src/Fit.luau"), ("run", "tests/cases.luau")]:
            code += f"local {name}=(function()\n" + (root / source).read_text() + "\nend)()\n"
        positions, indices = geometry(root / "examples" / "FieldLantern.glb")
        code += f'local positions = "{positions}"\nlocal indices = "{indices}"\n'
        code += (root / "tests/native.luau").read_text()
        script.write_text(code, encoding="utf-8")
        cli = [str(exe), "--task", "RunScript", "--runScriptFile", str(script),
               "--outputFile", str(output), "--quitAfterExecution"]
        if sys.platform == "darwin":
            cli.append("--background")
        result = subprocess.run(cli, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=240)
        log = output.read_text(encoding="utf-8", errors="replace") if output.is_file() else ""
        lines = (log + "\n" + result.stdout.decode("utf-8", errors="replace")).splitlines()
        report = next((ln for ln in lines if "PASS_RESULT " in ln and "print(" not in ln), None)
        if not report:
            errors = [ln[-280:] for ln in lines if ("CreatorError" in ln or "assertion failed" in ln)]
            raise SystemExit("No PASS_RESULT in Studio output. " + "\n".join(errors[-5:]))
        print("PASS_RESULT " + report.split("PASS_RESULT ", 1)[1])


if __name__ == "__main__":
    run_native()
