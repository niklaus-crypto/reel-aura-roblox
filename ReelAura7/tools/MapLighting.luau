-- In Roblox Studio, run this once in the Command Bar in Edit mode.
-- The only writes are to Lighting and its direct child effects.
local RunService = game:GetService("RunService")
assert(not RunService:IsRunning(), "Stop the playtest and run this in Edit mode.")
local workspace = game:GetService("Workspace")
local map = assert(workspace:FindFirstChild("Map"), "Workspace.Map is missing. Lighting was left alone.")
local lighting = game:GetService("Lighting")
local history = game:GetService("ChangeHistoryService")
local original = {}
local count = 0
local function inspect(part)
    original[part] = {part.CFrame, part.Size, part.Parent}
    count += 1
end
local function inspectGroup(group)
    local countBefore = count
    local low = Vector3.new(math.huge, math.huge, math.huge)
    local high = -low
    local function visit(part)
        if not part:IsA("BasePart") then return end
        inspect(part)
        local cf, half = part.CFrame, part.Size * .5
        local function abs(v) return Vector3.new(math.abs(v.X),math.abs(v.Y),math.abs(v.Z)) end
        local reach = abs(cf.XVector)*half.X + abs(cf.YVector)*half.Y + abs(cf.ZVector)*half.Z
        low = low:Min(cf.Position - reach)
        high = high:Max(cf.Position + reach)
    end
    visit(group)
    for _, obj in group:GetDescendants() do visit(obj) end
    if count > countBefore then
        print("Layout", group.Name, count-countBefore, "parts, bounds", low, high)
    end
end
if map:IsA("BasePart") then inspect(map) end
for _, group in map:GetChildren() do inspectGroup(group) end
assert(count > 0, "No map parts found. Lighting was left alone.")
print("Inspected", map.Name, count, "parts before lighting changes")
local function verifyLayout()
    assert(workspace:FindFirstChild("Map")==map, "Map changed during this operation")
    local checked = map:IsA("BasePart") and 1 or 0
    for _,item in map:GetDescendants() do
        if item:IsA("BasePart") then
            assert(original[item], "A map part was added")
            checked+=1
        end
    end
    assert(count==checked, "Map part count changed")
    for part, state in pairs(original) do
        assert(part.CFrame==state[1] and part.Size==state[2] and part.Parent==state[3],
            "Layout changed during the operation for "..part.Name)
    end
end
local presets = {
    {"Atmosphere", "Sea air", {
        Density=.235, Offset=.18, Color=Color3.fromRGB(207,232,250),
        Decay=Color3.fromRGB(141,183,212), Glare=.065, Haze=.48,
    }},
    {"BloomEffect", "Glints", {
        Enabled=true, Intensity=.16, Size=20, Threshold=1.55,
    }},
    {"ColorCorrectionEffect", "Sunshine", {
        Enabled=true, Brightness=.008, Contrast=.095, Saturation=.085,
        TintColor=Color3.fromRGB(255,250,245),
    }},
}
-- Reuse the existing effect for each class. Leave unrelated lighting children intact.
for _, spec in presets do
    local match = nil
    for _,obj in lighting:GetChildren() do
        if obj:IsA(spec[1]) then
            if not match or obj.Name==spec[2] or (spec[1]~="Atmosphere" and not match.Enabled and obj.Enabled) then
                match = obj
            end
        end
    end
    spec[4]=match
end
local function apply()
    local future = pcall(function()
        lighting.Technology = Enum.Technology.Future
        assert(lighting.Technology==Enum.Technology.Future)
    end)
    local realistic = pcall(function()
        lighting.LightingStyle = Enum.LightingStyle.Realistic
        lighting.PrioritizeLightingQuality = true
        assert(lighting.LightingStyle==Enum.LightingStyle.Realistic and lighting.PrioritizeLightingQuality)
    end)
    if not (future or realistic) then
        warn("Studio restricted the renderer setting. In Lighting properties select Realistic and enable PrioritizeLightingQuality, or choose Future in older Studio versions.")
    end
    lighting.GlobalShadows=true
    lighting.ShadowSoftness=.28
    lighting.Brightness=2.55
    lighting.EnvironmentDiffuseScale=.47
    lighting.EnvironmentSpecularScale=.52
    lighting.ExposureCompensation=-.07
    lighting.Ambient=Color3.fromRGB(104,121,151)
    lighting.OutdoorAmbient=Color3.fromRGB(157,177,198)
    for _,spec in presets do
        local effect = spec[4] or Instance.new(spec[1])
        if not spec[4] then effect.Name=spec[2] end
        for key,value in pairs(spec[3]) do effect[key]=value end
        if not spec[4] then effect.Parent=lighting end
    end
    verifyLayout()
    print("Renderer settings applied", "Future",future,"Realistic with quality priority",realistic)
end
local token = history:TryBeginRecording("ReelAuraLighting", "Upgrade harbour lighting")
assert(token, "Studio could not start an undo recording. No changes made.")
local ok, err = pcall(apply)
history:FinishRecording(token, ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel)
assert(ok, tostring(err))
print("Lighting updated. Checked",count,"unchanged map parts.")
