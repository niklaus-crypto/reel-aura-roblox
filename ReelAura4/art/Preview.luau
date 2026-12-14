local fs=require("@lune/fs")
local json=require("@lune/serde")
local function write(model,path)
    local parts={}
    for _,p in model:GetDescendants() do
        if p:IsA("BasePart") and p.Transparency<1 then
            local s,c=p.Size,p.Color
            table.insert(parts,{p:FindFirstChild("Contour") and "Orb" or p.Shape.Name,
                {p.CFrame:GetComponents()},{s.X,s.Y,s.Z},{c.R,c.G,c.B,1-p.Transparency},p.Name})
        end
    end
    fs.writeFile(path,json.encode("json",parts))
end
return write
