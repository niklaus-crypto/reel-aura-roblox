local r=require("@lune/roblox")
local fs=require("@lune/fs")
local src=r.deserializeModel(fs.readFile("templates/CreatorHub.rbxm"))[1]
local kit=r.deserializeModel(fs.readFile("HarbourKit.rbxm"))[1]
local data=r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local harbour=data.Workspace.Harbour
local ids={}
for _,root in {src,kit} do
    for _,p in root:GetDescendants() do
        assert(not p:IsA("LuaSourceContainer") and not p:IsA("ProximityPrompt"))
        if p:IsA("MeshPart") and root==src then ids[p.MeshId]=0 end
    end
end
local count=0
for _,p in data:GetDescendants() do
    if p:IsA("MeshPart") then
        assert(ids[p.MeshId] and p.TextureID=="")
        ids[p.MeshId]+=1
    end
end
for _,n in ids do count+=1 assert(n>0) end
assert(count==20)
assert(harbour.Exchange["Captain Pippa"].UpperTorso:IsA("MeshPart"))
assert(kit.Exchange and kit.Icons and kit.Catboat and kit.Crown and kit.Deck1 and kit.Deck2)
for i=1,5 do
    local plot=harbour.Plots["Plot"..i]
    assert(#plot.StudioExhibit:GetChildren()==4)
    assert(harbour["Jetty"..i]["Dock mascot"].PrimaryPart)
    for j=1,8 do assert(plot.Deck1["Pod"..j]["Port light"]["Aquarium light"].Enabled) end
end
print("PASS • script-free kit, 20 unique Creator Hub meshes, five galleries, five mascots and 40 tank lights")
local trench=data.ReplicatedStorage.Trench
assert(#trench:GetChildren()==11 and #kit.Trench:GetChildren()==11)
local function checkPanel(m)
    assert(m.Ground.Material==r.Enum.Material.Plastic)
    assert(m.Ground.BackSurface==r.Enum.SurfaceType.Studs)
    assert(m.Check.Color~=m.Ground.Color)
    for _,p in m:GetChildren() do
        assert(p.Anchored and not p.CanCollide and not p.CanQuery and p.BackSurface==r.Enum.SurfaceType.Studs)
    end
end
local colors={}
for i=1,5 do
    local level=trench["Level"..i]
    local reef=level["Reef wall"]
    checkPanel(reef)
    checkPanel(level["Cut wall"])
    assert(not colors[reef.Check.Color])
    colors[reef.Check.Color]=true
    checkPanel(trench["Garden"..i].Seafloor)
    assert(level.Pivot.CFrame==r.CFrame.identity)
    assert(reef.Ground.Size.Y==24)
    local pass=harbour["Jetty"..i]["Reef pass"]
    checkPanel(pass["Check face"])
    assert(pass["Lagoon falls"].Chute)
end
checkPanel(harbour.Exchange.Enamel)
checkPanel(harbour.Promenade["Coral carpet"])
for _,deck in {data.ServerStorage.Deck1,data.ServerStorage.Deck2} do
    checkPanel(deck["Pool tile"])
    for i=1,8 do checkPanel(deck["Pod"..i]["Water tile"]) end
end
print("PASS • 5 colour sets, 5 removable gardens, 5 waterfalls, native studded wall and path faces, both deck templates")
