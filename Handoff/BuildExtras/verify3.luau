local r=require("@lune/roblox")
local fs=require("@lune/fs")
local path="../shared/downloads/ReelAura-3"
local live=r.deserializePlace(fs.readFile(path..".rbxl"))
local version=r.deserializePlace(fs.readFile("ReelAura.rbxlx"))
local props=r.deserializeModel(fs.readFile(path.."-HarbourKit.rbxm"))[1]
local pets=r.deserializeModel(fs.readFile(path.."-Creatures.rbxm"))[1]
assert(#pets:GetChildren()==25 and props.Exchange and props.Deck2)
for _,data in {live,version} do
assert(data.Workspace.Harbour.Exchange["Captain Pippa"].UpperTorso:IsA("MeshPart"))
assert(data.StarterPlayer.StarterPlayerScripts.Play.Source==fs.readFile("src/Play.client.luau"))
assert(#data.Workspace.Harbour.Plots:GetChildren()==5)
end
print("Both place exports, script source, both model libraries verified.")
