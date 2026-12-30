-- This prelude is appended after Fit, run and the local sample buffers.
assert(game.PlaceId == 0 and game.GameId == 0, "Use an unpublished baseplate")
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
