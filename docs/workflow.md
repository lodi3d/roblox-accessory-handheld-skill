# From a ChatGPT brief to a fitted FieldLantern

## Start with words

Use ChatGPT for proportions, the generation prompt and the import checklist. A chat without a 3D connector cannot create a Roblox asset by itself. Try this request.

```text
Write a 60-word generation prompt for a one-piece camping lantern, no hand. Leave an open loop above the glass with room for fingers. Follow with a Roblox R15 grip checklist.
```

## Generate or reuse

Try the [included GLB](../examples/FieldLantern.glb) first. For a new mesh, use the [setup request](../README.md) in a compatible agent. With confirmed access and credit approval, use `tripo_text_to_model`, poll for success and export a textured GLB. The [original prompt and settings](run.json) are available. Center the bounds at the object origin. Apply rotation and scale. The file uses +Y up and the loop is at the top.

## Run a reversible preview

1. In a blank Studio place, create a block R15 rig called `Rig`. Check for `Workspace.Rig.RightHand.RightGripAttachment`. If the rig lacks that attachment, switch to a compatible rig. The sample does not add anything to a user's avatar.
2. In Explorer, insert [Fit.rbxmx](../Fit.rbxmx) from file into `ServerStorage`. Alternatively, add one ModuleScript named `Fit` there and replace its contents with [the same source](../src/Fit.luau). Choose only one method.
3. Use Studio's [3D importer](https://create.roblox.com/docs/art/modeling/3d-importer). Keep the test local where the importer allows it. Avoid publishing the model. If the client needs an upload, review the destination before proceeding. If a Model contains a MeshPart, select only that MeshPart. Move the source aside so it cannot obscure the preview.
4. Run the two [Command Bar blocks](../README.md) separately in Edit mode. Inspect the first result before cleanup. `Fit.build` returns an unparented item. `Fit.preview` places one sanitized copy in Workspace and welds it to the chosen limb. The second block removes only that preview.
5. Check the original MeshPart, the visible material and the imported axes. When swapping in new geometry, recompute the fitting ratios. Do not change the rig to hide an incorrect pivot.

## Adjust the fit

The loop is slightly off center. Its reference point in local coordinates is the bounding-box center plus the componentwise product of `Size` and `(0.0866, 0.471, 0.0054)`. For a new model, divide the local grip position by each component of `Size`. Pass these fractions as `{x=..., y=..., z=...}`. Recalibrate the expected window in `Fit.measure` to match the new loop. The default limits belong only to this lantern. Rotate the handle with `{yaw=90}` if the palm runs along the loop.

To test equip behavior, remove the preview. Build a **fresh** item on a test server for the player's loaded R15 character, put it in their Backpack, then equip and unequip it. Watch for an extra RightGripAttachment, a changing wrist pose or a scripted override. The temporary weld is only for the local preview. The tool is a static prop and has no use action or scripted light.

[Roblox Tool reference](https://create.roblox.com/docs/reference/engine/classes/Tool) · [Studio CLI](https://create.roblox.com/docs/studio/cli)


### Local R15 check

For a server-side example, run [the R15 test](results.md#check-a-running-r15-rig). It starts with an empty baseplate and a new R15 humanoid. The preview is removed before equipping the lantern. Check the hand and the tool handle for a direct grip joint. Matching a position in Edit mode is only a preview. The server moves only the root so an unattached child cannot pass just by being inside the model.

## Using the task skill

Download this repository, or clone it into a new directory.

```sh
git clone https://github.com/lodi3d/roblox-accessory-handheld-skill.git
```

Open the folder in a coding agent that supports local files and ask it to read [SKILL.md](../SKILL.md) and run only the bundled sample first. To register it permanently, follow your client's skill installation instructions and keep the example files alongside the skill. The Studio connector and this local project are separate installations. A chat that cannot access local files can still help you follow the steps manually.
