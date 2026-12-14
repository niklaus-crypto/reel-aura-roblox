local fs=require('@lune/fs')
local r=require('@lune/roblox')
local place=r.deserializePlace(fs.readFile('ReelAura6/ReelAura.rbxl'))
local work=place.Workspace
local l=place.Lighting
for _,k in {'LightingStyle','Technology','PrioritizeLightingQuality','UnifiedLighting','UnifiedLightingBeta','ExposureCompensation','TimeOfDay','GeographicLatitude'} do
    print(k,pcall(function() return l[k] end))
end
local db=r.getReflectionDatabase()
for k,v in db:GetClass('Lighting').Properties do if k:find("Light") or k:find("Tech") then print(k,v.Datatype) end end
print('Workspace.Map',work:FindFirstChild('Map'))
for _,v in work:GetChildren() do print(v.Name,v.ClassName,#v:GetDescendants()) end
local function summary(a)
    local lo,hi=r.Vector3.new(1e5,1e5,1e5),r.Vector3.new(-1e5,-1e5,-1e5)
    local n=0
    for _,v in a:GetDescendants() do if v:IsA('BasePart') then
        n+=1 lo=lo:Min(v.CFrame.Position) hi=hi:Max(v.CFrame.Position)
    end end
    print(a.Name,n,lo,hi)
end
local port=work:FindFirstChild("Harbour")
if port then
    summary(port)
    for _,v in port:GetChildren() do if v.Name=='Plots' or v.Name:match('^Jetty') or v.Name=='Exchange' or v.Name=='Seafront' then summary(v) end end
end
