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
-- Compare the geometry without colours, part names, instance order or materials.
local library=r.deserializeModel(fs.readFile("Creatures.rbxm"))[1]
local fingerprints,attacks={},{}
local function shape(model)
    local fields={}
    for _,p in model:GetChildren() do
        assert(p:IsA("BasePart") and p.Anchored)
        if p==model.PrimaryPart then continue end
        local kind=p:FindFirstChildOfClass("SpecialMesh") and "Orb" or p.Shape.Name
        local relative=model.PrimaryPart.CFrame:ToObjectSpace(p.CFrame)
        local values={p.Size.X,p.Size.Y,p.Size.Z,relative:GetComponents()}
        local words={kind}
        for _,v in values do table.insert(words,string.format("%.3f",v)) end
        table.insert(fields,table.concat(words,","))
    end
    table.sort(fields)
    return table.concat(fields,"|")
end
assert(#A.list==25 and #library:GetChildren()==25)
for i,d in ipairs(A.list) do
    local m=rs.Creatures[d.name]
    assert(#m:GetChildren()>25 and m.PrimaryPart.Name=="Pivot")
    local identity=shape(m)
    assert(not fingerprints[identity],d.name.." has duplicate geometry")
    assert(not attacks[d.attack],d.name.." repeats an attack name")
    assert(m:GetAttribute("Species")==i and m:GetAttribute("Bite") and m:GetAttribute("Hinge"))
    local item=library[d.name]
    local imported=item:GetChildren()
    assert(#imported==#m:GetChildren())
    assert(math.abs(item.PrimaryPart.CFrame.X-(3-d.tier)*12.21)<.001)
    assert(math.abs(item.PrimaryPart.CFrame.Y-(5-d.water)*8.21-5.02)<.001)
    for j,p in m:GetChildren() do
        local sibling=imported[j]
        local ref=item.PrimaryPart.CFrame:ToObjectSpace(sibling.CFrame)
        assert(sibling.Name==p.Name and sibling.Size==p.Size and p.Shape==sibling.Shape)
        assert((ref.Position-p.CFrame.Position).Magnitude<.001)
        assert((ref.XVector-p.CFrame.XVector).Magnitude<.001 and (ref.YVector-p.CFrame.YVector).Magnitude<.001)
    end
    assert(d.water==math.ceil(i/5) and d.tier==1+(i-1)%5)
    fingerprints[identity]=d.name
    attacks[d.attack]=true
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
print("PASS • 25 distinct models ignoring colour, matching standalone library, 64 aquarium poses and 21 attack poses each")
print("Plots",#copy.Workspace.Harbour.Plots:GetChildren())
