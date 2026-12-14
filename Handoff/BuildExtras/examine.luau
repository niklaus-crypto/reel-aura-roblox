local r=require("@lune/roblox")
local fs=require("@lune/fs")
local folder="/tmp/reelrefs/data/"
local function model(n) return r.deserializeModel(fs.readFile(folder..n..".rbxm"))[1] end
local lamp=model("BankersLamp")
local npc=model("TemplateNPC")
for _,p in lamp:GetDescendants() do print(p.Name,p.ClassName,p:IsA("BasePart") and p.Size,p:IsA("BasePart") and p.CFrame) end
for _,p in npc.CharacterParts.Head:GetChildren() do print(p.ClassName,p.Name) end
print(npc.CharacterParts.Head.CFrame,npc.CharacterParts.HumanoidRootPart.CFrame)
local c=r.deserializePlace(fs.readFile(folder.."Intro_to_Module_Scripts_-_Starter_Project.rbxl"))
for _,p in c.Workspace.Chests.Parts.Chest:GetChildren() do print(p.Name,p.ClassName,p:IsA("BasePart") and p.CFrame) end
print(c.Workspace.Keys.Parts.Key.CFrame,c.Workspace.Keys.Parts.Key.Size)
