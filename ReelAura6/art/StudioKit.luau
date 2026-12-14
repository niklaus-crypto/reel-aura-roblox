-- Roblox Creator Hub model templates. Only fixed, script-free geometry from the documented assets.
local T=require("./Tools")
local fs=require("@lune/fs")
local ref=T.r.deserializeModel(fs.readFile("templates/CreatorHub.rbxm"))[1]
local C,R,V,r=T.C,T.rot,T.V,T.r
local Kit={}
local function paint(p,color)
    p.Color=r.Color3.fromHex(color)
    p.Material=r.Enum.Material.SmoothPlastic
end
function Kit.place(parent,name,pose,scale)
    local copy=ref[name]:Clone()
    local pivot=({Trader=ref.Trader.Head.CFrame,Lamp=C(0,-1.01,0),Tree=C(-13.31218,1,-38.80256),
        Chest=C(-16.25967,2,-64.1581)})[name]
    if name=="Chest" then
        local base=copy:GetChildren()[1].CFrame
        pivot=C(base.X,2,base.Z)
    end
    for _,p in copy:GetChildren() do
        local cf=pivot:ToObjectSpace(p.CFrame)
        p.Size*=scale
        p.CFrame=pose*(cf+cf.Position*(scale-1))
        if name=="Trader" then
            local skin=p.Name=="Head" or p.Name:match("Hand")
            local top=p.Name:match("UpperTorso") or p.Name:match("Arm")
            if p:IsA("MeshPart") then p.TextureID="" end
            if p.Name=="Head" then
                p.Mesh:Destroy()
                p.Size=V(1.52,1.5,1.36)
                T.new("SpecialMesh",p,"Contour",{MeshType=r.Enum.MeshType.Sphere})
            end
            paint(p,skin and "FFC071" or top and "E84D3A" or "193060")
        elseif name=="Chest" then
            p.TextureID=""
            paint(p,p.Name:match("lid") and "FF9433" or "B85525")
        elseif name=="Tree" then
            local foliage=p.Size.Y>2.5*scale
            paint(p,foliage and "53CE43" or "A85133")
            p.TopSurface=r.Enum.SurfaceType.Studs
            if foliage then p.Size*=V(1.63,1.1,1.63) end
        elseif name=="Lamp" then
            paint(p,p.Name=="lamp_hood" and "2DDBBF" or "FFBC30")
            if p.Name=="lightbulb" then
                p.Material=r.Enum.Material.Neon
                T.new("PointLight",p,"Bulb",{Color=r.Color3.fromHex("FFD597"),Range=7,Brightness=1.2})
            end
        end
    end
    if name=="Chest" then
        for _,k in {-1,1} do
            T.part(copy,"Gold strapping",V(.41,1.95,3.24)*scale,pose*C(V(1.77*k,1.02,0)*scale),"FFC529",nil,nil,true)
            T.part(copy,"Lock",V(1.06,1.12,.26)*scale,pose*C(V(0,1.55,k*1.55)*scale),"FFE260",nil,nil,true)
            T.part(copy,"Keyhole",V(.19,.51,.36)*scale,pose*C(V(0,1.52,k*1.58)*scale),"422258",nil,nil,true)
        end
    end
    copy.Parent=parent
    return copy
end
function Kit.keeper(m)
    local pose=C(0,6.18,5.38)
    local npc=Kit.place(m,"Trader",pose,1.22)
    npc.Name="Captain Pippa"
    local function part(n,x,y,z,w,h,l,c,s,angle)
        return T.part(npc,n,V(w,h,l),pose*C(x,y,z)*(angle or C()),c,nil,nil,true,s)
    end
    local blue,white="122551","FFFFF0"
    -- Sou'wester, ear studs, neckerchief and face.
    for _,k in {-1,1} do
        part("Eye",k*.284,.04,-.627,.129,.238,.082,blue,"Orb")
        part("Freckle",k*.39,-.12,-.576,.142,.072,.072,"EB7956","Orb")
        part("Ring",k*.72,-.27,0,.19,.29,.16,"FFD530","Orb")
        part("Hair",k*.55,-.04,.19,.51,1.29,.8,"7D3625","Orb")
        part("Scarf",k*.29,-.92,-.68,.93,.31,.2,white,"Orb",R(0,0,k*28))
    end
    part("Smile",0,-.2,-.625,.38,.19,.074,blue,"Orb")
    part("Smile curl",0,-.147,-.643,.37,.14,.067,"FFC071","Orb")
    part("Sun brim",0,.541,-.16,.14,2.17,2.17,blue,"Cylinder",R(0,0,90))
    part("Sailor cap",0,.72,0,.44,1.77,1.77,white,"Cylinder",R(0,0,90))
    part("Peak",0,.95,0,1.95,.31,1.95,white,"Orb")
    part("Brass dot",0,.78,-.891,.31,.31,.14,"FFB91F","Orb")
    part("Knot",0,-1.14,-.7,.34,.37,.27,"1A4B9B","Orb")
    return npc
end
return Kit
