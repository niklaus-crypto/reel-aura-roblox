local r=require("@lune/roblox")
local m=r.deserializeModel(require("@lune/fs").readFile("templates/CreatorHub.rbxm"))[1]
for _,p in m:GetDescendants() do if p:IsA("MeshPart") then print(p.Name,p.MeshId,p.Size) end end
for k,v in r.getReflectionDatabase():GetClass("SurfaceAppearance").Properties do print(k,v.Datatype) end
