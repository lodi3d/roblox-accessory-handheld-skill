-- Runs on a temporary Studio test server after mesh.luau loads the bundled GLB.
local clock = game:GetService("RunService")
assert(clock:IsStudio() and clock:IsServer() and clock:IsRunning(), "Studio server required")
assert(game.GameId == 0 and game.PlaceId == 0, "Use a blank, unpublished place")
local players = game:GetService("Players")
local description = Instance.new("HumanoidDescription")
local rig = players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R15)
local human = rig:FindFirstChildOfClass("Humanoid")
assert(human and human.RigType == Enum.HumanoidRigType.R15)
local root = rig.HumanoidRootPart
root.Anchored = true
rig.Parent = workspace
rig:PivotTo(CFrame.new(1,4,2) * CFrame.Angles(0,.4,0))

local limb = rig.RightHand
local slot = limb.RightGripAttachment
assert(slot:IsA("Attachment"))
local prop, initial = Fit.build(source, limb)
assert(initial.ok and good.ok and not bad.ok, "fixture or initial fit failed")

-- Moving the handle alone must break alignment before attachment.
local shifted = Fit.build(source, limb)
shifted.Handle.CFrame += Vector3.new(.25,0,0)
assert(not Fit.measure(shifted, limb).ok, "offset control unexpectedly passed")
shifted:Destroy()

local preview = Fit.preview(prop, limb, workspace)
local weld = preview.FitWeld
assert(weld.Part0 == limb and weld.Part1 == preview)
local c0 = limb.CFrame * weld.C0
local c1 = preview.CFrame * weld.C1
local previewError = (c0.Position - c1.Position).Magnitude
assert(previewError < .001 and (c0.UpVector - c1.UpVector).Magnitude < .001)
Fit.clear(preview)
assert(not workspace:FindFirstChild("FitPreview"))

-- The temporary preview weld is gone. Require a connection made by the engine.
human:EquipTool(prop)
local function jointFor(handle)
    for _, joint in handle:GetJoints() do
        local a, b
        if joint:IsA("JointInstance") or joint:IsA("WeldConstraint") then
            a, b = joint.Part0, joint.Part1
        elseif joint:IsA("RigidConstraint") and joint.Attachment0 and joint.Attachment1 then
            a, b = joint.Attachment0.Parent, joint.Attachment1.Parent
        end
        if (a == limb and b == handle) or (a == handle and b == limb) then
            return joint
        end
    end
end

for _ = 1, 120 do
    if prop.Parent == rig and jointFor(prop.Handle) then break end
    clock.Heartbeat:Wait()
end
assert(prop.Parent == rig, "engine did not equip item")
local joint = assert(jointFor(prop.Handle), "missing direct link to target body part")
local function inspect()
    task.wait(.15)
    assert(jointFor(prop.Handle) == joint)
    assert(prop.Handle.AssemblyRootPart == limb.AssemblyRootPart)
    local measured = Fit.measure(prop, limb)
    assert(measured.ok and measured.offset < .001, "alignment changed after equip")
    return measured.offset
end

local report = {
    version = version(), rig = "R15", mode = "Studio server", triangles = count,
    part = limb.Name, slot = slot.Name, joint = joint.Name, jointType = joint.ClassName,
    previewError = previewError, initialError = inspect(), rejectedOffset = true,
    errorsAfterMove = {},
}
-- A whole-model PivotTo would also move an unattached child. Move only the root.
for _, target in {
    CFrame.new(-2,6,8) * CFrame.Angles(0,.75,0),
    CFrame.new(4,5,-3) * CFrame.Angles(0,-1.25,0),
    CFrame.new(-3,4,0) * CFrame.Angles(0,math.pi,0),
} do
    local previous = limb.Position
    root.CFrame = target
    table.insert(report.errorsAfterMove, inspect())
    assert((limb.Position - previous).Magnitude > 1, "limb did not follow root")
end
prop:Destroy()
item:Destroy()
rig:Destroy()
description:Destroy()
assert(source.Parent == workspace and source.Anchored, "source changed during test")
source:Destroy()
editable:Destroy()
return report
