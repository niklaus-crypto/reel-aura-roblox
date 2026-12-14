local fs,r=require("@lune/fs"),require("@lune/roblox")
local data=r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local mesh={}
for _,p in data:GetDescendants() do
 if p:IsA("MeshPart") then mesh[p.MeshId]=p.TextureID end
 if p:IsA("SpecialMesh") and p.MeshType~=r.Enum.MeshType.Sphere then print(p.MeshType,p.MeshId,p.Scale) end
end
for a,b in mesh do print(a,b) end
