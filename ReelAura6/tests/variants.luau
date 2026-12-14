local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local A=require("../src/Atlas")
local rs=r.deserializePlace(fs.readFile("ReelAura.rbxl")).ReplicatedStorage
local bind=luau.load("local CFrame,Vector3,Instance,Color3,Enum=...\n"..rs.Motion.Source)(r.CFrame,r.Vector3,r.Instance,r.Color3,r.Enum)
local n=0
for id,base in A.list do
    for mut=1,5 do
        local d=A.look({id=id,mut=mut,size=3})
        assert(d.aura>base.aura and d.sale>base.sale and d.rate>base.rate)
        local m=rs.Creatures[base.name]:Clone()
        local f=bind(m,d)
        local p=m[A.mutations[mut].name.." · 1"]
        f(r.CFrame.identity,1,"reveal",nil,0,0)
        assert(p.Transparency==1)
        f(r.CFrame.identity,2,"reveal",nil,1,1)
        assert(p.Transparency==0)
        for j=1,6 do
            f(r.CFrame.identity,j*1.76,"tank")
            for _,v in m:GetChildren() do
                local cf=v.CFrame
                local x,y,z=cf.XVector*v.Size.X*.5,cf.YVector*v.Size.Y*.5,cf.ZVector*v.Size.Z*.5
                local function axis(k)
                    return math.abs(cf.Position[k])+ (v.Shape.Name=="Wedge" and (math.abs(x[k])+math.abs(y[k])+math.abs(z[k])) or math.sqrt(x[k]^2+y[k]^2+z[k]^2))
                end
                if axis("X")>=5.57 or axis("Y")>=3.49 or axis("Z")>=4.51 then
                    print("OUT",id,mut,v.Name,axis("X"),axis("Y"),axis("Z"))
                    n+=1
                    break
                end
            end
        end
        m:Destroy()
    end
end
assert(n==0,n)
print("PASS • all 175 Colossal mutation combinations animate, change colour and fit 6 sampled tank poses")
