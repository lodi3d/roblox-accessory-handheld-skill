# What was checked

The input is 1.88 studs high. The loop sits about 0.885 studs above the center of the bounding box. We measured the mean point near the very top of the mesh and expressed it relative to the full size of each axis. Moving the grip to the geometric center still aligns both weld frames, but places the palm at the glass. The height and lateral tests reject that case.

The test uses a right-hand fixture with an attachment rotated −90° about X. A fixed grip follows the hand. Gravity, animation and finger collisions are outside the numerical check.

[Recorded Lune values](report.json) · [Center](center.jpg) · [Fit](fit.jpg)

## Reproduce

Run [Lune 0.11.2](https://lune-org.github.io/docs/) from the project root.

```sh
lune run tests/run.luau
```

The test constructs a MeshPart with the dimensions measured from the included GLB. It checks a rotated limb, yaw adjustments, attachment error below 0.001 studs, script removal, preservation of the source and its surface material, cleanup, a missing slot and a deliberately displaced handle. Lune also serializes and reloads the result, then compares the packaged ModuleScript with the readable source. Use `--write` only to regenerate Fit.rbxmx and the report.

The same cases passed in Roblox Studio 0.751.0.7511608 using the official RunScript CLI with a blank baseplate. [The native test](../tests/native.luau) reads all position and index data from the example via the wrapper, reconstructs 4,896 triangles as an EditableMesh, creates the MeshPart and verifies fit, weld and cleanup. The native geometry check excludes textures and uses a test limb. It makes no external asset upload.

```text
PASS_RESULT 0.751.0.7511608 FieldLantern 4896 true 0 false
```

The last three values show fit success, joint error in studs, and the rejected bad control. To run the shared test body with Studio, supply the executable path to [the optional Python wrapper](../tests/studio.py).

```sh
python3 tests/studio.py "/Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio"
```

The export came from Tripo Studio MCP in Codex. The ChatGPT prompt is a suggested workflow. The images are Blender renders of the real mesh on simple stand-ins. These tests do not certify the Studio importer, live avatar motion, equip behavior or marketplace eligibility. No user project was published.

## Measure the actual GLB

[Dimensions and estimates](geometry.json) come directly from the [mesh measurement](../tests/measure.py). To repeat them in a disposable Python environment, run the following commands. Inspect your own centered, trusted GLB by appending its path to the second command.

```sh
python -m pip install numpy trimesh
python tests/measure.py
```

The sample has one mesh, centered bounds and Y up. Recheck orientation and scale in Studio. Use the estimates as a starting point and fit the actual avatar visually.
