local fs=require("@lune/fs")
local r=require("@lune/roblox")
local path="/tmp/reelrefs/data/"
local function props(m)
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then print(p.Name,p.Size,p.CFrame.Position,p.Color,p.Transparency,p:IsA("MeshPart") and p.TextureID or p.Shape.Name) end end
end
props(r.deserializeModel(fs.readFile(path.."TemplateNPC.rbxm"))[1])
props(r.deserializePlace(fs.readFile(path.."topDownCameraPlace.rbxl")).Workspace.Scene.Trees.TreePack:FindFirstChild("Tree"))
props(r.deserializePlace(fs.readFile(path.."Intro_to_Module_Scripts_-_Starter_Project.rbxl")).Workspace.Chests)
