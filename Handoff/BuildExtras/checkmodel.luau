local r=require("@lune/roblox")
local fs=require("@lune/fs")
local dir="/workspace/shared/downloads/"
local models=r.deserializeModel(fs.readFile(dir.."Creatures.rbxm"))[1]
local place=r.deserializePlace(fs.readFile(dir.."ReelAura.rbxl"))
assert(#models:GetChildren()==25)
for _,m in models:GetChildren() do assert(place.ReplicatedStorage.Creatures[m.Name].PrimaryPart.Name=="Pivot") end
print("Verified binary export and 25 model templates")
