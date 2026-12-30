-- Run from the repository root with Lune 0.11.2.
local rb = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local source = fs.readFile("src/Fit.luau")
local Fit = luau.load(source, {environment={Instance=rb.Instance,CFrame=rb.CFrame,Vector3=rb.Vector3},injectGlobals=true})()
local cases = require("./cases")
local item, good, bad = cases(Fit,rb.Instance,rb.CFrame,rb.Vector3)
local encoded = rb.serializeModel({item})
local reload = rb.deserializeModel(encoded)[1]
assert(reload:IsA(item.ClassName) and reload.Handle:IsA("MeshPart"))
assert((reload.Grip.Position-item.Grip.Position).Magnitude<.001 and reload.RequiresHandle)
local module = rb.Instance.new("ModuleScript")
module.Name = "Fit"
module.Source = source
local xml = rb.serializeModel({module},true)
assert(rb.deserializeModel(xml)[1].Source == source)
local p = require("@lune/process")
if p.args[1] == "--write" then
    fs.writeFile("Fit.rbxmx",xml)
    fs.writeFile("docs/report.json",serde.encode("json",{sample=good,negativeControl=bad},true) .. "\n")
else
    local installed = rb.deserializeModel(fs.readFile("Fit.rbxmx"))[1]
    assert(installed.Source == source and installed.Name == "Fit" and #installed:GetChildren() == 0)
end
print("PASS",item.Name,good,bad)
