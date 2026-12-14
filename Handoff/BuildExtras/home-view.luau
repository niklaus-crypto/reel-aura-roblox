local T=require("../workspace/ReelAura4/art/Tools")
local A=require("../workspace/ReelAura4/src/Atlas")
local inspect=require("../workspace/ReelAura4/art/Extract")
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
for n,ids in ipairs({{25,1,17,9,4,5,2,6},{14,5,18,22,7,8,10,11},{11,7,8,15,12,13,14,16},{20,19,10,24,21,23,3,17}}) do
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
        pivot(stairs,origin*T.C(0,12*(n-2),0))
        stairs.Parent=plot
    end
    for j,id in ipairs(ids) do
        local d=A.list[id]
        local pod=deck["Pod"..j]
        local m=data.ReplicatedStorage.Creatures[d.name]:Clone()
        local angle=T.rot(d.kind=="ray" and -30 or 0,d.kind=="crab" and 87 or 22,0)
        pivot(m,pod.Anchor.CFrame*angle)
        m.Parent=pod
        pod.Plate.Lettering.Title.Text=A.plate(d)
        pod.Plate.Lettering.Title.TextColor3=T.r.Color3.fromHex(A.colors[d.tier])
    end
    if n==1 then save("reelhome") end
end
pivot(plot.Crown,origin*T.C(0,48,0))
save("reeltower")
