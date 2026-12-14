local r=require("@lune/roblox")
local d=r.Instance.new("DataModel")
local w=d:GetService("Workspace")
local p=r.Instance.new("Part")
p.Parent=w
p.Shape=r.Enum.PartType.Ball
p.Size=r.Vector3.new(2,3,4)
p.Color=r.Color3.fromHex("acde99")
p:SetAttribute("Group",1)
print(p.Size,p.Color,p:GetAttribute("Group"), d:GetService("StarterPlayer"):GetChildren())
print(#r.serializePlace(d))
