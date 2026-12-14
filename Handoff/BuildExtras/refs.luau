local fs=require("@lune/fs")
local r=require("@lune/roblox")
for _,file in fs.readDir("/tmp/reelrefs/data") do
 local bytes=fs.readFile("/tmp/reelrefs/data/"..file)
 local function details(m)
 print(file,m.ClassName,m.Name,#m:GetDescendants())
 local seen={}
 for _,p in m:GetDescendants() do
 if (p:IsA("Model") or p:IsA("BasePart") or p:IsA("Folder")) and not seen[p.Name] then
  seen[p.Name]=true
  print(p:GetFullName(),p.ClassName,p:IsA("MeshPart") and p.MeshId or "")
 end
 end
 end
 if file:match("rbxm$") then for _,m in r.deserializeModel(bytes) do details(m) end elseif file:match("rbxl$") then details(r.deserializePlace(bytes).Workspace) end
end
