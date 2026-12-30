-- Inserted by tests/studio.py in a new, unsaved Studio process.
local session = game:GetService("StudioTestService")
assert(game.GameId == 0 and game.PlaceId == 0 and session.EditModeActive, "fresh baseplate required")
-- Let Studio finish starting before switching the data model to Run mode.
task.wait(5)
local check = Instance.new("Script")
check.Name = "LocalR15EquipmentTest"
check.Source = [====[
local session = game:GetService("StudioTestService")
local ended = false
local function finish(payload)
    if ended then return end
    ended = true
    session:EndTest(payload)
end
task.delay(60, function() finish("R15 check timed out") end)
local ok, report = pcall(function()
__TEST_CODE__
end)
if ok then
    finish(game:GetService("HttpService"):JSONEncode(report))
else
    finish("R15 failure: " .. tostring(report))
end
]====]
check.Parent = game:GetService("ServerScriptService")
local ok, result = pcall(function() return session:ExecuteRunModeAsync({}) end)
check:Destroy()
assert(ok and type(result) == "string", "Studio did not return an R15 report")
print("R15_REPORT", result)
