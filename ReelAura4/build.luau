local T=require("./art/Tools")
local r,new=T.r,T.new
local fs=require("@lune/fs")
local A=require("./src/Atlas")
local fish=require("./art/Bestiary")
local makeWorld=require("./art/Island")
local luau=require("@lune/luau")
local data=r.Instance.new("DataModel")
local function service(name) return data:GetService(name) end
local work=service("Workspace")
local rs,ss=service("ReplicatedStorage"),service("ServerStorage")
local server=service("ServerScriptService")
local starter=new("StarterPlayerScripts",service("StarterPlayer"),"StarterPlayerScripts")
local credits=fs.readFile("templates/CREDITS.md")
new("StringValue",ss,"Creator Hub credits",{Value=credits})
local lighting=service("Lighting")
lighting.Brightness=2.4
lighting.Ambient=r.Color3.fromHex("ABB7D2")
lighting.OutdoorAmbient=r.Color3.fromHex("C0CDDF")
lighting.GlobalShadows=true
lighting.TimeOfDay="14:12:00"
lighting.ShadowSoftness=.38
lighting.EnvironmentDiffuseScale=.32
lighting.EnvironmentSpecularScale=.24
new("ColorCorrectionEffect",lighting,"Sunshine",{Brightness=.015,Saturation=.12,Contrast=.06})
new("BloomEffect",lighting,"Glints",{Intensity=.105,Size=14,Threshold=1.8})
new("Atmosphere",lighting,"Sea air",{Density=.19,Offset=.22,Color=r.Color3.fromHex("CEECFF"),Decay=r.Color3.fromHex("9CD9FF"),Glare=.04,Haze=.27})
work.StreamingEnabled=false
local function source(parent,name,class,suffix)
    local code=fs.readFile("src/"..name..(suffix or "")..".luau")
    luau.load(code)
    return new(class or "ModuleScript",parent,name,{Source=code})
end
local models=new("Folder",rs,"Creatures")
for _,d in A.list do fish(models,d) end
require("./art/Rods")(rs)
require("./art/Trench")(rs)
require("./art/Icons")(rs,models)
local port=makeWorld(work,ss,A.plots)
-- Editable example displays also make the place visible in Studio before Play.
for i=1,A.plots do
    local plot=port.Plots["Plot"..i]
    plot:SetAttribute("Gallery",i)
    local display=new("Folder",plot,"StudioExhibit")
    plot.Deck1.Owner.Lettering.Title.Text=A.galleryNames[i]
    for j,id in ipairs(A.exhibits[i]) do
        local d=A.list[id]
        local pod=plot.Deck1["Pod"..j]
        local m=models[d.name]:Clone()
        m.Parent=display
        local angle=T.rot(d.kind=="ray" and -28 or 0,d.kind=="crab" and 79 or 21,0)
        for _,p in m:GetChildren() do p.CFrame=pod.Anchor.CFrame*angle*p.CFrame end
        pod.Plate.Lettering.Title.Text=A.plate(d)
        pod.Plate.Lettering.Title.TextColor3=r.Color3.fromHex(A.colors[d.tier])
    end
end
new("RemoteEvent",rs,"Tide")
for _,name in {"Atlas","Kit","Motion","Dive","Phone"} do source(rs,name) end
for _,name in {"Codes","Rules","Save"} do source(server,name) end
server.Save:SetAttribute("UseTestStore",false)
source(server,"Harbour","Script",".server")
source(starter,"Play","LocalScript",".client")
local cam=new("Camera",work,"Camera",{CFrame=r.CFrame.lookAt(T.V(45,12,-44),T.V(34,7,1)),FieldOfView=54})
work.CurrentCamera=cam
local function place(path,xml)
    local bytes=r.serializePlace(data,xml)
    fs.writeFile(path,bytes)
    local copy=r.deserializePlace(bytes)
    assert(#copy.ReplicatedStorage.Creatures:GetChildren()==#A.list)
    assert(copy.StarterPlayer.StarterPlayerScripts.Play.Source==starter.Play.Source)
    assert(copy.ServerStorage.Deck1.PrimaryPart.Name=="Foundation")
    print(path,#bytes,#copy:GetDescendants())
end
place("ReelAura.rbxl",false)
place("ReelAura.rbxlx",true)
fs.writeFile("Creatures.rbxm",r.serializeModel({models}))

-- Selectable art pieces, independent of scripts and inventory.
local pack=new("Folder",nil,"Reel Aura | Harbour kit")
for _,item in {rs.Trench,port.Exchange,ss.Deck1,ss.Deck2,ss.Crown,ss.Upstage,port.Jetty1,port.Seafront.Catboat,port["Coconut palm"],port.Seafront["Tackle stand"],rs.Icons} do
    item:Clone().Parent=pack
end
for _,item in pack:GetDescendants() do
    if item:IsA("ProximityPrompt") then item:Destroy() end
end
new("StringValue",pack,"Creator Hub credits",{Value=credits})
fs.writeFile("HarbourKit.rbxm",r.serializeModel({pack}))
