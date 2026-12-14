local r=require("@lune/roblox")
local fs=require("@lune/fs")
local source="/tmp/reelrefs/data/"
local function place(n) return r.deserializePlace(fs.readFile(source..n..".rbxl")).Workspace end
local function model(n) return r.deserializeModel(fs.readFile(source..n..".rbxm"))[1] end
local starter=place("Intro_to_Module_Scripts_-_Starter_Project")
local folder=r.Instance.new("Folder")
folder.Name="CreatorHub"
local ids={}
local function save(m,n)
    local copy=r.Instance.new("Model")
    copy.Name=n
    copy.Parent=folder
    local parts=m:IsA("BasePart") and {m} or m:GetDescendants()
    for _,p in parts do
        if p:IsA("BasePart") and p.Transparency<1 and p.Name~="Part" or (n=="Tree" and p:IsA("Part")) then
            local clone=p:Clone()
            for _,c in clone:GetChildren() do
                if not c:IsA("SpecialMesh") then c:Destroy() end
            end
            if clone:IsA("MeshPart") then
                local id=clone.MeshId:match("%d+")
                clone.MeshId="rbxassetid://"..id
                ids[id]=true
            end
            clone.Anchored=true
            clone.CanCollide=false clone.CanTouch=false clone.CanQuery=false
            clone.Parent=copy
        end
    end
    return copy
end
local ref=model("TemplateNPC").CharacterParts
local npc=save(ref,"Trader")
npc.PrimaryPart=npc.Head
save(starter.Chests.Parts.Chest,"Chest")
save(model("BankersLamp"),"Lamp")
save(place("topDownCameraPlace").Scene.Trees.TreePack.Tree,"Tree")
local keys={}
for id in ids do table.insert(keys,id) end
fs.writeFile("/tmp/meshids",table.concat(keys,","))
fs.writeFile("templates/CreatorHub.rbxm",r.serializeModel({folder}))
print(#folder:GetDescendants(),#keys)
