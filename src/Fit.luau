-- For a disposable Studio test scene. This ModuleScript performs no network calls.
local Fit = {}

local function number(value, fallback)
    local n = if value == nil then fallback else value
    assert(type(n) == "number" and math.abs(n) < math.huge, "expected a finite number")
    return n
end

local function input(mesh, target, jointName)
    assert(mesh and mesh:IsA("MeshPart"), "select one MeshPart, not a Model")
    assert(mesh.Archivable, "MeshPart must be archivable")
    assert(target and target:IsA("BasePart"), "missing rig part")
    local slot = target:FindFirstChild(jointName)
    assert(slot and slot:IsA("Attachment"), "missing " .. jointName)
    assert(mesh.Size.X > 0 and mesh.Size.Y > 0 and mesh.Size.Z > 0, "invalid mesh size")
    return slot
end

local function handleFrom(mesh, scale)
    local size = mesh.Size * scale
    assert(math.min(size.X,size.Y,size.Z) >= .05 and math.max(size.X,size.Y,size.Z) <= 16, "implausible size in studs")
    local handle = mesh:Clone()
    -- Never carry scripts, old welds, attachments or nested objects into the rig.
    for _, child in handle:GetChildren() do
        if child:IsA("SurfaceAppearance") then
            child:ClearAllChildren()
        else
            child:Destroy()
        end
    end
    handle.Name = "Handle"
    handle.Size = size
    handle.Anchored = false
    handle.Massless = true
    handle.CanCollide = false
    handle.CanTouch = false
    handle.CanQuery = false
    return handle
end

local function show(item, limb, c0, c1, container)
    assert(container, "provide a preview parent outside the avatar")
    local copy = item.Handle:Clone()
    copy.Name = "FitPreview"
    copy.CFrame = limb.CFrame * c0 * c1:Inverse()
    local weld = Instance.new("Weld")
    weld.Name = "FitWeld"
    weld.Part0, weld.Part1 = limb, copy
    weld.C0, weld.C1 = c0, c1
    weld.Parent = copy
    copy.Parent = container
    return copy
end

-- Sample loop center in fractions of the handle bounding box, relative to its center.
function Fit.build(mesh, hand, options)
    local slot = input(mesh, hand, "RightGripAttachment")
    local opt = options or {}
    local height = number(opt.height, 1.88)
    local x = number(opt.x, .0866)
    local y = number(opt.y, .471)
    local z = number(opt.z, .0054)
    local yaw = number(opt.yaw, 0)
    assert(height >= .35 and height <= 6, "height must be 0.35 to 6 studs")
    assert(math.max(math.abs(x),math.abs(y),math.abs(z)) <= .5, "grip outside handle bounds")
    local handle = handleFrom(mesh, height / mesh.Size.Y)
    local point = Vector3.new(x*handle.Size.X, y*handle.Size.Y, z*handle.Size.Z)
    local pose = CFrame.new(slot.CFrame.Position)
        * CFrame.Angles(0, math.rad(yaw), 0)
        * CFrame.new(-point)
    local tool = Instance.new("Tool")
    tool.Name = "FieldLantern"
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    -- Use Tool.Grip alone. A Handle.RightGripAttachment can change equip behavior.
    tool.Grip = pose:Inverse() * slot.CFrame
    handle.CFrame = hand.CFrame * pose
    handle.Parent = tool
    return tool, Fit.measure(tool, hand)
end

function Fit.measure(tool, hand)
    local h = tool.Handle
    local slot = hand.RightGripAttachment
    local world = hand.CFrame * slot.CFrame
    local delta = world:ToObjectSpace(h.CFrame * tool.Grip)
    local point = tool.Grip.Position
    local lift = point.Y / h.Size.Y
    local centered = math.abs(point.X/h.Size.X - .0866) <= .08 and math.abs(point.Z/h.Size.Z - .0054) <= .1
    local aligned = delta.Position.Magnitude < .001 and delta.UpVector.Y > .9999 and delta.RightVector.X > .9999
    return { ok = aligned and centered and lift >= .44 and lift <= .5, offset = delta.Position.Magnitude,
        heightRatio = lift, centered = centered, aligned = aligned }
end

function Fit.preview(tool, hand, container)
    return show(tool, hand, hand.RightGripAttachment.CFrame, tool.Grip, container)
end

function Fit.clear(preview)
    assert(preview and preview.Name == "FitPreview" and preview:FindFirstChild("FitWeld"), "expected the returned preview")
    preview:Destroy()
end

return Fit
