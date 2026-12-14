local T=require("./art/Tools")
local fs=require("@lune/fs")
local r=T.r
local copy=r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local A=require("./src/Atlas")
local write=require("./art/Preview")
local g=T.new("Model",nil,"Gallery")
for i,d in ipairs(A.list) do
    local m=copy.ReplicatedStorage.Creatures[d.name]:Clone()
    m.Parent=g
    local origin=T.C((2-(i-1)%5)*11, (3-d.water)*8,0)*T.rot(d.kind=="ray" and -46 or 0,d.kind=="crab" and 79 or d.kind=="leviathan" and 12 or 24,0)
    for _,p in m:GetChildren() do p.CFrame=origin*p.CFrame end
end
write(g,"/tmp/fish.json")
write(copy.Workspace.Harbour,"/tmp/island.json")
fs.writeFile("/tmp/atlas.json",require("@lune/serde").encode("json",{tiers=A.tiers,waters=A.waters,colors=A.colors,rods=A.rods,list=A.list}))
