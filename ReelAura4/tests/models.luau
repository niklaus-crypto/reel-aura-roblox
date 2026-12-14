local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local A=require("../src/Atlas")
local copy=r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local rs=copy.ReplicatedStorage
local bind=luau.load("local CFrame,Vector3=...\n"..rs.Motion.Source)(r.CFrame,r.Vector3)
local C,V=r.CFrame,r.Vector3
local function bounds(model)
    local xmax,ymax,zmax=0,0,0
    for _,p in model:GetChildren() do
        local cf=p.CFrame
        local x,y,z=cf.XVector*p.Size.X*.5,cf.YVector*p.Size.Y*.5,cf.ZVector*p.Size.Z*.5
        local function axis(i) if p.Shape.Name=="Wedge" then return math.abs(cf.Position[i])+math.abs(x[i])+math.abs(y[i])+math.abs(z[i]) end return math.abs(cf.Position[i])+math.sqrt(x[i]^2+y[i]^2+z[i]^2) end
        xmax=math.max(xmax,axis("X"))
        ymax=math.max(ymax,axis("Y"))
        zmax=math.max(zmax,axis("Z"))
    end
    return xmax,ymax,zmax
end
for i,d in ipairs(A.list) do
    local m=rs.Creatures[d.name]
    assert(#m:GetChildren()>25 and m.PrimaryPart.Name=="Pivot")
    local f=bind(m,d)
    local x,y,z=0,0,0
    for t=0,63 do
        f(C.identity,t*.35,"tank")
        local a,b,c=bounds(m)
        x,y,z=math.max(x,a),math.max(y,b),math.max(z,c)
    end
    for q=-1,1,.1 do f(C.identity,1,"fight",q) end
    assert(x<5.57 and y<3.49 and z<4.51,d.name.." outside pod")
    print(string.format("%-18s %.2f %.2f %.2f %s",d.name,x,y,z,(x>5.57 or y>3.49 or z>4.51) and "ADJUST" or ""))
end
print("Plots",#copy.Workspace.Harbour.Plots:GetChildren())
