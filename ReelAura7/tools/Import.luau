-- The Blender authoring pass exports exact transforms in the game's coordinate system.
-- Use native geometry so the place can work before custom meshes are uploaded.
local T=require("./Tools")
local fs=require("@lune/fs")
local json=require("@lune/serde")
local r,V,C,rot=T.r,T.V,T.C,T.rot
local function vec(list) return V(unpack(list)) end
local library=r.deserializeModel(fs.readFile("templates/CreatorHub.rbxm"))[1]
local gem=library:FindFirstChild("plastic_holder",true)
local function rig(parent,recipe)
    local name=recipe.name
    local rod=name=="MythicAuraRod"
    local id=({ReefSerpent=36,AbyssalLeviathan=37,VoidKraken=38})[name]
    local scale=rod and 1 or ({[36]=.84,[37]=.73,[38]=.575})[id]
    local offset=rod and V(0,0,0) or id==38 and V(0,.64,0) or V(0,.12,0)
    local function point(v) return (vec(v)-offset)*scale end
    local m=T.new("Model",parent,name)
    m:SetAttribute("Articulated",true)
    if id then
        m:SetAttribute("Species",id)
        m:SetAttribute("Hinge",point(recipe.joints.Mandible[2]))
        m:SetAttribute("Bite",point(recipe.mouth))
    end
    local function bone(key,p)
        local b=T.part(m,key,V(.06,.06,.06),C(p),"152036",nil,1,true)
        b.Massless=true
        b.Anchored=key=="Pivot"
        return b
    end
    local root=bone("Pivot",V(0,0,0))
    m.PrimaryPart=root
    local nodes={Pivot=root}
    for k,v in recipe.joints do nodes[k]=bone(k,point(v[2])) end
    for k,v in recipe.joints do
        local u,w=nodes[v[1]],nodes[k]
        T.new("Motor6D",u,k.."Motor",{Part0=u,Part1=w,C0=u.CFrame:ToObjectSpace(w.CFrame),C1=C()})
    end
    local function make(group,label,mat,col,kind,sz,frame)
        local p
        if kind=="Gem" then
            p=gem:Clone() p.Name=label p.Size=sz p.CFrame=frame
            p.Material=r.Enum.Material.Metal p.Color=r.Color3.fromHex(col)
            p.CanTouch=false p.CanQuery=false p.CanCollide=false p.Parent=m
            T.new("SurfaceAppearance",p,"Pearlescent",{Color=p.Color})
        else
            p=T.part(m,label,sz,frame,col,mat,0,true,kind)
        end
        p.Massless=true p.Anchored=false
        local link=nodes[group]
        T.new("Weld",p,"Bind",{Part0=link,Part1=p,C0=link.CFrame:ToObjectSpace(frame),C1=C()})
    end
    for _,v in ipairs(recipe.parts) do
        local g,n,k,col,f,pos,dims,axes=unpack(v)
        local cf=C(point(pos))*C(0,0,0,unpack(axes))
        local sz=vec(dims)*scale
        if k=="Fang" then
            -- Pair two inward-sloping triangular faces to make a point along local Z.
            for _,side in {-1,1} do
                make(g,n,f,col,"Wedge",V(sz.X*.55,sz.Y*.5,sz.Z),cf*rot(0,180,side==1 and 0 or 180)*C(0,sz.Y*.25,0))
            end
        elseif k=="Rod" then
            make(g,n,f,col,"Cylinder",V(sz.Z,sz.Y,sz.X),cf*rot(0,90,0))
        elseif k=="Blade" then
            make(g,n,f,col,"Wedge",sz,cf*rot(0,180,180))
        else
            -- The same polished inset is used on the hood, eyes and rod.
            if n=="Eye socket" then
                make(g,"Socket band","Metal","D7A558","Gem",sz*1.04,cf*C(-.05,0,0))
            end
            make(g,n,f,col,k,sz,cf)
        end
    end
    return m
end
return function(rs)
    local assets=T.new("Folder",rs,"Assets")
    local fish=T.new("Folder",assets,"Monsters")
    local rods=T.new("Folder",assets,"Rods")
    for _,item in rs.Rods:GetChildren() do item:Clone().Parent=rods end
    local recipes=json.decode("json",fs.readFile("Assets/rigs.json"))
    for name,recipe in recipes do
        local m=rig(name=="MythicAuraRod" and rods or fish,recipe)
        print("Imported",name,#m:GetChildren(),"parts")
    end
    fs.writeFile("Assets/AbyssCollection.rbxm",r.serializeModel({assets}))
end
