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
local lighting=service("Lighting")
lighting.Brightness=2.4
lighting.Ambient=r.Color3.fromHex("91A1C2")
lighting.OutdoorAmbient=r.Color3.fromHex("C0CDDF")
lighting.GlobalShadows=true
lighting.TimeOfDay="13:30:00"
work.StreamingEnabled=false
local function source(parent,name,class,suffix)
    local code=fs.readFile("src/"..name..(suffix or "")..".luau")
    luau.load(code)
    return new(class or "ModuleScript",parent,name,{Source=code})
end
local models=new("Folder",rs,"Creatures")
for _,d in A.list do fish(models,d) end
require("./art/Rods")(rs)
local port=makeWorld(work,ss,#A.list==1 and 1 or 8)
new("RemoteEvent",rs,"Tide")
for _,name in {"Atlas","Kit","Motion","Phone"} do source(rs,name) end
for _,name in {"Codes","Rules","Save"} do source(server,name) end
server.Save:SetAttribute("UseTestStore",false)
source(server,"Harbour","Script",".server")
source(starter,"Play","LocalScript",".client")
local cam=new("Camera",work,"Camera",{CFrame=r.CFrame.lookAt(T.V(-42,54,-97),T.V(7,4,-7)),FieldOfView=55})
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
