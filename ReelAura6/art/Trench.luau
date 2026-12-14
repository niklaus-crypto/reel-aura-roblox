-- Reusable local-coordinate sets. During Play the angler borrows just the unlocked length.
local T=require("./Tools")
local M=require("./Tiles")
local A=require("../src/Atlas")
local V,C,R,new=T.V,T.C,T.rot,T.new
local function add(m,n,cf,w,h,z,color,shape,material)
    local p=T.part(m,n,V(w,h,z),cf,color,material,nil,true,shape)
    p.CastShadow=true
    return p
end
local function set(folder,name)
    local m=new("Model",folder,name)
    local p=T.part(m,"Pivot",V(.1,.1,.1),C(),"FFFFFF",nil,1,true)
    m.PrimaryPart=p
    return m
end
local function shelf(m,x,y,z,p,seed)
    local cf=C(x,y,z)*R(0,x<0 and 21 or -21,0)
    M.stud(add(m,"Lip",cf,4.5,1.36,3.5,p[3]),"Top","Back","Front")
    M.stud(add(m,"Cap",cf*C(0,.92,0),4.85,.62,3.93,p[4]),"Top","Back")
    add(m,"Shelf rock",cf*C(0,-.96,0)*R(0,13,0),3.2,1.35,2.43,p[1],nil,"Slate")
    M.kelp(m,cf*C(-1.2,1.2,0),.91,p[5],p[4])
    if seed%3==1 then
        for j=-1,1 do
            local c=cf*C(.62,1.2,0)*R(8,j*23,j*25)
            local h=j==0 and 3.48 or 2
            add(m,"Prism",c*C(0,h*.45,0),.69,h,.7,p[7])
            add(m,"Crown",c*C(0,h*.95+.37,0)*R(0,90,0),.7,.77,.69,p[5],"Wedge")
        end
    elseif seed%3==2 then
        for j=-1,1 do
            local c=cf*C(.6+j*.7,1.6,0)*R(0,0,-j*12)
            local h=1.55+.44*math.cos(j*4+1)
            add(m,"Sponge",c*C(0,h/2,0)*R(0,0,90),h,.71,.71,p[6],"Cylinder")
            add(m,"Sponge rim",c*C(0,h,0)*R(0,0,90),.3,.88,.88,p[7],"Cylinder")
            add(m,"Pore",c*C(0,h+.16,0)*R(0,0,90),.1,.51,.51,p[1],"Cylinder")
        end
    else M.fan(m,cf*C(.52,1.13,.3),1,p[6],p[7]) end
end
local function zone(folder,i)
    local p=M.palette[math.max(i,1)]
    local m=set(folder,i==0 and "Sunshaft" or "Level"..i)
    M.panel(m,"Reef wall",C(0,0,-12),24.4,24,6,6,p[1],p[2])
    for _,s in {-1,1} do
        M.panel(m,"Cut wall",C(s*12,0,0)*R(0,-s*90,0),24,24,6,6,p[1],p[2])
        M.stud(add(m,"Ridge",C(s*11.25,11,0),1.85,2,24,p[3]),"Front","Back","Left","Right","Top")
        M.stud(add(m,"Stripe",C(s*10.16,11.22,0),.46,.65,24,p[4]),"Right","Left")
        for j=1,3 do
            local z=-9+(j-1)*8
            local h=1+((i+j+s)%3)*1.5
            M.stud(add(m,"Drift",C(s*11.4,10-h*.5,z),1.38,h,3,p[3]),"Right","Left","Front","Back")
            if j<3 then
                local y=j==1 and -5 or 3+s*1.5
                shelf(m,s*(j==1 and 7.6 or 10),y,z,p,i+s+j)
            end
        end
        for j=1,2 do
            local z=-3+(j-1)*9
            local cf=C(11.8*s,-j*3.6,z)*R(0,-s*90,0)
            if j==1 then M.star(m,cf,1.36,p[7],"FFF3BB")
            else M.kelp(m,cf,.83,p[4],p[5]) end
        end
        M.star(m,C(7.35*s,4+s,-11.7)*R(0,0,19*s),1.14,p[6],p[7])
    end
    M.stud(add(m,"Sill",C(0,11,-11.18),21,2,2,p[3]),"Top","Back")
    add(m,"Ribbon",C(0,11.26,-10.03),21,.57,.46,p[4])
    for j=-2,2 do
        local h=1.5+(j*i+j*j)%3
        M.stud(add(m,"Fringe",C(j*4,10-h/2,-11.37),2.8,h,1.41,p[3]),"Back")
    end
    -- Distant architecture frames the reveal without intersecting the actor.
    if i>0 then
        local source=add(m,"Lens",C(0,6,-11),.38,4.3,4.3,p[4],"Cylinder",nil)
        source.CFrame*=R(0,90,0)
        add(m,"Dial",C(0,6,-10.68)*R(0,90,0),.35,3.7,3.7,p[1],"Cylinder")
        for _,s in {-1,1} do
            add(m,"Descent",C(.58*s,6.02,-10.43)*R(0,0,36*s),1.72,.56,.35,"FFF9E9")
        end
    end
end
local function bed(folder,i)
    local p=M.palette[i]
    local m=set(folder,"Garden"..i)
    M.path(m,"Seafloor",C(0,-6,0),24,24,6,6,p[8],p[9])
    for _,s in {-1,1} do
        for j=0,3 do
            local cf=C(s*(5.4+j*.95),-5.84,-9+j*4)
            add(m,"Stone",cf,2.32,1.26,2.11,p[3],"Orb")
            M.kelp(m,cf,.71+j*.03,p[5],p[4])
            if j%2==0 then M.fan(m,cf*C(-1.43*s,0,.74),.87,p[6],p[7]) end
        end
        for j=1,3 do
            add(m,"Pearl",C(s*(3+j*.8),-5.67,-4+j*1.17),.64,.64,.64,"FFF6DF","Orb")
        end
        M.star(m,C(4.7*s,-5.88,3.33)*R(-90,s*28,0),1.05,p[6],p[7])
    end
    local lamp=add(m,"Bounce",C(0,-5.8,3),.1,.1,.1,"FFF7D2")
    lamp.Transparency=1
    new("PointLight",lamp,"Caustic light",{Range=16,Brightness=1.38,Color=T.r.Color3.fromHex(p[9])})
end
return function(rs)
    local folder=new("Folder",rs,"Trench")
    zone(folder,0)
    for i=1,#A.waters do zone(folder,i) bed(folder,i) end
end
