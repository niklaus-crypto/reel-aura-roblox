-- Read the exact Workspace from the saved place for a Blender material and layout check.
local T=require("./art/Tools")
local fs=require("@lune/fs")
local json=require("@lune/serde")
local A=require("./src/Atlas")
local data=T.r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local port=data.Workspace.Harbour
local parts={}
for _,p in port:GetDescendants() do
    if not p:IsA("BasePart") or p.Transparency>=.99 then continue end
    local s,c=p.Size,p.Color
    local g=p:FindFirstChild("Lettering")
    local t=g and g.Title.TextColor3
    local mesh=p:FindFirstChildOfClass("SpecialMesh")
    local kind=p:IsA("MeshPart") and p.MeshId:match("%d+") or mesh and "Orb" or p.Shape.Name
    if p.Name=="Head" then s=T.V(1.52,1.5,1.36) end
    table.insert(parts,{kind,{p.CFrame:GetComponents()},{s.X,s.Y,s.Z},{c.R,c.G,c.B,1-p.Transparency},p.Name,
        g and {g.Title.Text,g.Face.Name,t.R,t.G,t.B} or false,
        p.TopSurface==T.r.Enum.SurfaceType.Studs})
end
fs.writeFile("/tmp/exhibit.json",json.encode("json",parts))
