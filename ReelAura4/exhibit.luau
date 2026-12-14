local T=require("./art/Tools")
local fs=require("@lune/fs")
local json=require("@lune/serde")
local inspect=require("./art/Extract")
local data=T.r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local port=data.Workspace.Harbour
local parts={}
for _,p in port:GetDescendants() do
    local row=inspect(p)
    if row then table.insert(parts,row) end
end
fs.writeFile("/tmp/exhibit.json",json.encode("json",parts))
