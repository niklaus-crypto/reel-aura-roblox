local r=require("@lune/roblox")
local fs=require("@lune/fs")
local dir="/workspace/shared/downloads/ReelAura-2"
local models=r.deserializeModel(fs.readFile(dir.."-Monsters.rbxm"))[1]
local place=r.deserializePlace(fs.readFile(dir..".rbxl"))
assert(#models:GetChildren()==25 and place.ReplicatedStorage.Dive.Source==fs.readFile("src/Dive.luau"))
for _,m in models:GetChildren() do assert(place.ReplicatedStorage.Creatures[m.Name].PrimaryPart.Name=="Pivot") end
local bases=place.Workspace.Harbour.Plots:GetChildren()
assert(#bases==5)
for _,p in bases do
 for i=1,8 do assert(p.Deck1["Pod"..i].Anchor) end
end
print("Verified exported place and native model pack")
