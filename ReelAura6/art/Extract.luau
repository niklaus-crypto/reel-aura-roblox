-- Geometry inspector for offline previews. Reads Studio instances from the saved place.
local T=require("./Tools")
local E=T.r.Enum
return function(p)
    if not p:IsA("BasePart") or p.Transparency>=.999 then return end
    local s,c=p.Size,p.Color
    local g=p:FindFirstChild("Lettering")
    local t=g and g.Title.TextColor3
    local mesh=p:FindFirstChildOfClass("SpecialMesh")
    local kind=p:IsA("MeshPart") and p.MeshId:match("%d+") or mesh and "Orb" or p.Shape.Name
    if p.Name=="Head" then s=T.V(1.52,1.5,1.36) end
    local mask=0
    for i,face in {"Right","Left","Top","Bottom","Back","Front"} do
        if p[face.."Surface"]==E.SurfaceType.Studs then mask+=2^(i-1) end
    end
    return {kind,{p.CFrame:GetComponents()},{s.X,s.Y,s.Z},{c.R,c.G,c.B,1-p.Transparency},p.Name,
        g and {g.Title.Text,g.Face.Name,t.R,t.G,t.B} or false,mask,p.Material.Name}
end
