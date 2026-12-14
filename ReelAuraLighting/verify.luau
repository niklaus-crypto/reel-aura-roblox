local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local src=fs.readFile("ReelAuraLighting/MapLighting.luau")
local function run(place,source)
    local history={TryBeginRecording=function() return "test" end,FinishRecording=function(_,token,action)
        assert(action==r.Enum.FinishRecordingOperation.Commit)
    end}
    local env={GetService=function(_,name)
        if name=="RunService" then return {IsRunning=function() return false end} end
        if name=="ChangeHistoryService" then return history end
        return place:GetService(name)
    end}
    luau.load("local game,Instance,Enum,Vector3,Color3=...\n"..source)(env,r.Instance,r.Enum,r.Vector3,r.Color3)
end
local path="ReelAura6/ReelAura.rbxl"
local input=fs.readFile(path)
local place=r.deserializePlace(input)
local ok,msg=pcall(run,place,src)
assert(not ok and string.find(tostring(msg),"Workspace.Map is missing",1,true),tostring(msg))
assert(place.Lighting.Technology==r.Enum.Technology.Voxel)
print("PASS  Missing Map guard")
local dummy=r.Instance.new("DataModel")
local map=r.Instance.new("Folder")
map.Name="Map" map.Parent=dummy:GetService("Workspace")
local part=r.Instance.new("Part")
part.CFrame=r.CFrame.new(103,22,-8)*r.CFrame.Angles(.3,.7,.25)
part.Parent=map
run(dummy,src) run(dummy,src)
assert(#dummy.Lighting:GetChildren()==3)
print("PASS  Test fixture, repeated application, three effects")
-- The fallback runs against an in-memory copy of the previously generated place.
-- Substitute only the read-only root selector. Never rename the harbour.
local fallback=src:gsub('FindFirstChild%("Map"%)','FindFirstChild("Harbour")')
run(place,fallback)
local data=r.serializePlace(place,false)
local output=r.deserializePlace(data)
local before=r.deserializePlace(input)
local ls=output.Lighting
assert(ls.Technology==r.Enum.Technology.Future and ls.LightingStyle==r.Enum.LightingStyle.Realistic and ls.PrioritizeLightingQuality)
assert(#ls:GetChildren()==3 and ls.Sunshine.Enabled and ls.Glints.Enabled and ls:FindFirstChildOfClass("Atmosphere"))
assert(math.abs(ls["Sea air"].Density-.235)<.00001 and math.abs(ls.Glints.Intensity-.16)<.00001 and math.abs(ls.Sunshine.Contrast-.095)<.00001)
assert(ls.TimeOfDay==before.Lighting.TimeOfDay)
print("PASS  Reopened",ls.Technology,ls.LightingStyle,ls.PrioritizeLightingQuality,ls.TimeOfDay)
local n,total,scripts=0,0,0
local function compare(a,b)
    assert(a.Name==b.Name and a.ClassName==b.ClassName,a.Name)
    if a:IsA("Lighting") then return end
    total+=1
    if a:IsA("BasePart") then
        assert(a.CFrame==b.CFrame and a.Size==b.Size,a:GetFullName())
        if a:IsDescendantOf(before.Workspace) then n+=1 end
    elseif a:IsA("LuaSourceContainer") then
        assert(a.Source==b.Source) scripts+=1
    end
    local x,y=a:GetChildren(),b:GetChildren()
    assert(#x==#y)
    for i,c in x do compare(c,y[i]) end
end
compare(before,output)
print("PASS  Compared",total,"non-lighting objects by hierarchy, class and name.",scripts,"script sources unchanged.",n,"workspace parts retained all CFrames and dimensions.")
assert(fs.readFile(path)==input)
fs.writeFile("ReelAuraLighting/ReelAura-Future.rbxl",data)
