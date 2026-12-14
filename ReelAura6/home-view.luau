local T=require("./art/Tools")
local A=require("./src/Atlas")
local inspect=require("./art/Extract")
local fs=require("@lune/fs")
local json=require("@lune/serde")
local data=T.r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local port=data.Workspace.Harbour
local plot=port.Plots.Plot1
local function pivot(model, to)
    local delta=to*model.PrimaryPart.CFrame:Inverse()
    for _,p in model:GetDescendants() do
        if p:IsA("BasePart") then p.CFrame=delta*p.CFrame end
    end
end
local function save(file)
    local single=file=="reelhome"
    local full=plot:Clone()
    full.Name=single and "Aquarium • 8 pods" or "Aquarium • 32 pods"
    full.PrimaryPart=full.Marker
    for _,item in full:GetDescendants() do
        if item:IsA("ProximityPrompt") then item:Destroy() end
    end
    local path=single and "Aquarium.rbxm" or "Tower.rbxm"
    fs.writeFile(path,T.r.serializeModel({full}))
    local copy=T.r.deserializeModel(fs.readFile(path))[1]
    local total=0
    for _,item in copy:GetDescendants() do
        if item:GetAttribute("Species") then total+=1 end
        assert(not item:IsA("LuaSourceContainer") and not item:IsA("ProximityPrompt"))
    end
    assert(total==(single and 8 or 32))
    print("PASS •",path,"script-free preview with",total,"monsters")
    if require("@lune/process").args[1]=="models" then return end
    local parts={}
    for _,p in port:GetDescendants() do
        if p:IsA("BasePart") then
            local pos=p.CFrame.Position
            if pos.Z< -31 or (p.Size.X<110 and (pos.X< -21 or pos.X>130)) then continue end
            local row=inspect(p)
            if row then table.insert(parts,row) end
        end
    end
    fs.writeFile("/tmp/"..file..".json",json.encode("json",parts))
end
plot.Deck1.Owner.Lettering.Title.Text="Your Aquarium"
plot.StudioExhibit:Destroy()
local origin=plot.Marker.CFrame
for n,ids in ipairs({{35,27,28,31,4,5,7,6},{34,26,18,22,30,8,9,11},{29,32,33,15,12,13,14,16},{21,19,16,24,20,23,3,17}}) do
    local deck=plot.Deck1
    if n>1 then
        deck=data.ServerStorage.Deck2:Clone()
        deck.Name="Deck"..n
        pivot(deck,origin*T.C(0,12*(n-1)-.45,17))
        for _,p in deck:GetDescendants() do
            if p.Name=="Accent" then p.Color=T.r.Color3.fromHex(plot:GetAttribute("Accent")) end
        end
        deck.Parent=plot
        local stairs=data.ServerStorage.Upstage:Clone()
        stairs.Name="Stairs"..n
        pivot(stairs,origin*T.C(0,12*(n-2),0))
        stairs.Parent=plot
    end
    for j,id in ipairs(ids) do
        local d=A.list[id]
        local pod=deck["Pod"..j]
        local m=data.ReplicatedStorage.Creatures[d.name]:Clone()
        local angle=T.rot(d.tilt,d.turn,0)
        pivot(m,pod.Anchor.CFrame*angle)
        m.Parent=pod
        pod.Plate.Lettering.Title.Text=A.plate(d)
        pod.Plate.Lettering.Title.TextColor3=T.r.Color3.fromHex(A.colors[d.tier])
    end
    if n==1 then save("reelhome") end
end
pivot(plot.Crown,origin*T.C(0,48,0))
save("reeltower")
