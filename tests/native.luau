-- Basic test on a single part, following mesh.luau.
local limb = Instance.new("Part")
limb.Anchored = true
limb.CFrame = CFrame.new(0,5,-1) * CFrame.Angles(0,.6,.17)
limb.Parent = workspace
local mount = Instance.new("Attachment")
mount.Parent = limb
limb.Name = "RightHand"
limb.Size = Vector3.new(.64,.53,.56)
mount.Name = "RightGripAttachment"
mount.CFrame = CFrame.new(0,-.1,0) * CFrame.Angles(-math.pi/2,0,0)
local ready, result = Fit.build(source,limb)
assert(result.ok and good.ok and not bad.ok)
local copy = Fit.preview(ready,limb,workspace)
assert(copy.FitWeld.Part0==limb and copy.FitWeld.Part1==copy)
local a = limb.CFrame * copy.FitWeld.C0
local b = copy.CFrame * copy.FitWeld.C1
assert((a.Position-b.Position).Magnitude < .001)
assert((a.UpVector-b.UpVector).Magnitude < .001)
Fit.clear(copy)
assert(not workspace:FindFirstChild("FitPreview"))
assert(source.Parent==workspace and source.Anchored)
print("PASS_RESULT",version(),item.Name, count, result.ok, result.offset, bad.ok)
ready:Destroy()
item:Destroy()
limb:Destroy()
source:Destroy()
editable:Destroy()
