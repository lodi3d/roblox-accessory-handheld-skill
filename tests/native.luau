-- This final block is appended after Fit, run and the local sample buffers.
assert(game.PlaceId == 0, "Use an unpublished baseplate")
local item, good, bad = run(Fit, Instance, CFrame, Vector3)
local api = game:GetService("AssetService")
local codec = game:GetService("EncodingService")
local verts = codec:Base64Decode(buffer.fromstring(positions))
local faces = codec:Base64Decode(buffer.fromstring(indices))
local editable = api:CreateEditableMesh()
assert(editable, "EditableMesh not available")
local ids = {}
for i=0,buffer.len(verts)-12,12 do
    local value = Vector3.new(buffer.readf32(verts, i),buffer.readf32(verts, i+4),buffer.readf32(verts, i+8))
    table.insert(ids,editable:AddVertex(value))
end
for i=0,buffer.len(faces)-6,6 do
    editable:AddTriangle(ids[1+buffer.readu16(faces,i)],ids[1+buffer.readu16(faces,i+2)],ids[1+buffer.readu16(faces,i+4)])
end
local count = #editable:GetFaces()
assert(count == 4896 and count*6 == buffer.len(faces))
local source = api:CreateMeshPartAsync(Content.fromObject(editable))
assert(source:IsA("MeshPart"))
source.Anchored = true
source.CFrame = CFrame.new(7,6,-1)
source.Parent = workspace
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
