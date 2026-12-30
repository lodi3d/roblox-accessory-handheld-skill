-- Shared test body for the Studio command line and Lune.
return function(Fit, Instance, CFrame, Vector3)
    local function check(a,b)
        assert((a.Position-b.Position).Magnitude < .001, "position error")
        assert((a.UpVector-b.UpVector).Magnitude < .001, "up vector mismatch")
        assert((a.RightVector-b.RightVector).Magnitude < .001, "right vector mismatch")
    end
    local function reject(fn)
        local ok = pcall(fn)
        assert(not ok, "bad input accepted")
    end
    local scene = Instance.new("Folder")
    local mesh = Instance.new("MeshPart")
    mesh.Name = "Source"
    mesh.Parent = scene
    mesh.Anchored = true
    mesh.CFrame = CFrame.new(12,8,-6)
    local extra = Instance.new("Script")
    extra.Name = "DoNotClone"
    extra.Parent = mesh
    local skin = Instance.new("SurfaceAppearance")
    skin.Parent = mesh
    local old = Instance.new("Attachment")
    old.Name = "RightGripAttachment"
    old.Parent = mesh
    local part = Instance.new("Part")
    part.Parent = scene
    part.Anchored = true
    part.CFrame = CFrame.new(3.5,2,-1) * CFrame.Angles(.28,-.64,.1)
    local slot = Instance.new("Attachment")
    slot.Parent = part
    mesh.Size = Vector3.new(.9376477,1.88,.94447511)
    part.Name = "RightHand"
    part.Size = Vector3.new(.64,.53,.56)
    slot.Name = "RightGripAttachment"
    slot.CFrame = CFrame.new(0,-.1,0) * CFrame.Angles(-math.pi/2,0,0)
    local item, report = Fit.build(mesh,part)
    assert(item:IsA("Tool") and item.RequiresHandle and report.ok)
    assert(math.abs(report.heightRatio-.471) < .001)
    local mount = item.Grip
    reject(function() Fit.build(mesh,part,{y=.9}) end)
    reject(function() Fit.build(mesh,part,{height=-1}) end)
    local bad, failed = Fit.build(mesh,part,{x=0,y=0,z=0})
    assert(not failed.ok and failed.aligned and math.abs(failed.heightRatio) < .001)
    bad:Destroy()
    local handle = item.Handle
    assert(not handle.CanCollide and not handle.Anchored and handle.Massless)
    assert(not handle:FindFirstChild("RightGripAttachment"))
    assert(not handle:FindFirstChild("DoNotClone") and handle:FindFirstChild("SurfaceAppearance"))
    assert(mesh.Anchored and mesh:FindFirstChild("DoNotClone") and mesh:FindFirstChild("RightGripAttachment"))
    check(mesh.CFrame,CFrame.new(12,8,-6))
    check(part.CFrame * slot.CFrame, handle.CFrame * mount)
    local copy = Fit.preview(item,part,scene)
    check(copy.CFrame,handle.CFrame)
    assert(copy.FitWeld.Part0 == part and copy.FitWeld.Part1 == copy)
    check(copy.CFrame * copy.FitWeld.C1,part.CFrame * copy.FitWeld.C0)
    Fit.clear(copy)
    assert(not scene:FindFirstChild("FitPreview"))
    reject(function() Fit.clear(mesh) end)
    handle.CFrame = handle.CFrame * CFrame.new(0,.09,0)
    assert(not Fit.measure(item,part).ok)
    handle.CFrame = part.CFrame * slot.CFrame * mount:Inverse()
    local turned = Fit.build(mesh,part,{yaw=25})
    assert(Fit.measure(turned,part).aligned)
    turned:Destroy()
    reject(function() Fit.build(part,part) end)
    reject(function() Fit.build(mesh,part,{yaw=0/0}) end)
    slot:Destroy()
    reject(function() Fit.build(mesh,part) end)
    scene:Destroy()
    return item,report,failed
end
