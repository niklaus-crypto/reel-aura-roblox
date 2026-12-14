local T=require("./tools/Tools")
local r=T.r
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local data=r.deserializePlace(fs.readFile("tools/Base.rbxl"))
local rs=data.ReplicatedStorage
local light=data.Lighting
assert(light.Technology==r.Enum.Technology.Future)
T.new("Sky",light,"Sea sky",{CelestialBodiesShown=true,SunAngularSize=13,MoonAngularSize=9,StarCount=2300})
T.new("SunRaysEffect",light,"Reef rays",{Enabled=true,Intensity=.055,Spread=.79})
require("./tools/Import")(rs)
local gui=data:GetService("StarterGui")
T.new("ScreenGui",gui,"AbyssHUD",{ResetOnSpawn=false,ScreenInsets=r.Enum.ScreenInsets.DeviceSafeInsets,ZIndexBehavior=r.Enum.ZIndexBehavior.Sibling,DisplayOrder=5})
for _,file in fs.readDir("src") do
    local name=file:match("^([^.]+)")
    local svc=(name=="Play" and data.StarterPlayer.StarterPlayerScripts) or
        (table.find({"Codes","Rules","Save","Harbour","Equip"},name) and data.ServerScriptService) or rs
    local obj=svc:FindFirstChild(name) or T.new("ModuleScript",svc,name)
    local code=fs.readFile("src/"..file)
    luau.load(code)
    obj.Source=code
end
local binary=r.serializePlace(data,false)
fs.writeFile("ReelAura.rbxl",binary)
print("Saved",#binary,"bytes")
