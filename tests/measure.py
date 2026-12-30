"""Measure one centered GLB without changing it. Requires trimesh and numpy."""
from pathlib import Path
import argparse
import json
import numpy as np
import trimesh

parser = argparse.ArgumentParser()
parser.add_argument("file", type=Path, nargs="?", default=Path(__file__).resolve().parents[1] / "examples" / "FieldLantern.glb")
file = parser.parse_args().file
if file.suffix.lower() != ".glb":
    raise SystemExit("Use a standalone, trusted GLB")
model = trimesh.load(file, file_type="glb", force="mesh", process=False, skip_materials=True, allow_remote=False)
dims = model.extents
if not np.all(np.isfinite(model.vertices)) or np.min(dims) < 1e-6:
    raise SystemExit("Expected a solid-scale model with finite coordinates")
center = model.bounds.mean(axis=0)
result = {"triangles": len(model.faces), "xyz": dims.tolist(), "bounds_center": center.tolist()}

# Vertex samples can be biased by triangulation and UV splits. Check visually.
normalized = (model.vertices - center) / dims
top = normalized[normalized[:, 1] > .447]
if len(top) < 3:
    raise SystemExit("Too few vertices near the top. Pick a grip manually.")
guess = top.mean(axis=0)
result["top_vertices"] = len(top)
result["candidate_grip_xyz"] = guess.tolist()
result["fitted_lift_studs"] = float(guess[1] * 1.88)
result["assumptions"] = "Top loop, +Y up, centered handle and 1.88 stud target height."
print(json.dumps(result, indent=2))
