-- Sculpting vocabulary. X points out of the snout, +/- Z are the two flanks.
local T=require("./Tools")
local sculpt=require("./Sculpt")
local V,C,R=T.V,T.C,T.rot
local black,bone,red="0C0812","EEE1B4","DC3055"
local pi,sin,cos=math.pi,math.sin,math.cos
return function(m,d)
    local o,fin,bar,arc=sculpt(m)
    local a,b,c=unpack(d.palette)
    local h={o=o,fin=fin,bar=bar,arc=arc}
    local function orb(name,color,p,w,l,t,g,tilt,yaw,bank)
        o(name,color,p.X,p.Y,p.Z,w,l,t,tilt,yaw,bank,g)
    end
    h.orb=orb
    function h.sail(name,col,v,u,w,g,t)
        t=t or .25
        fin(name,col,v,u,w,t,g)
        fin("Leading ridge",b,v,v:Lerp(u,.16),w,t+.042,g)
    end
    -- Conical curving bones in arbitrary planes, no downloaded mesh IDs.
    function h.horn(name,col,start,elbow,tip,r,g)
        local prev=start
        for i=1,4 do
            local t=i*.25
            local p=start*(1-t)^2+elbow*2*t*(1-t)+tip*t*t
            bar(name,col,prev,p,r*(1.21-i*.225),g)
            prev=p
        end
    end
    function h.tail(x,y,r,up,dn,g)
        for _,j in {-1,1} do
            local tip=V(x-r*(j==1 and up or dn),y+j*r*1.73,0)
            h.sail("Caudal fin",a,V(x+.62*r,y,0),V(x-.75*r,y+j*.1*r,0),tip,g or -1,.32*r)
        end
    end
    function h.gills(x,y,z,r,count)
        for _,s in {-1,1} do
            for j=1,count or 3 do
                orb("Gill slit",black,V(x-(j-1)*.36*r,y+.04*j,z*s),.16*r,1.13*r,.19*r,nil,-24)
            end
        end
    end
    -- Gape dimensions are measured at the spread lips. Two arched tooth rows
    -- are built around the opening, with a movable lower jaw and a recessed throat.
    function h.jaws(x,y,l,top,base,r,n,f,upper,lower)
        local hinge=V(x,y,0)
        h.hinge=hinge
        h.mouth=V(x+l,y,0)
        local tissue="632D35"
        local u=upper or a
        local v=lower or b
        local rise=math.deg(math.atan2(top,l))
        local lengthRatio=({[3]=1.19,[5]=.89,[8]=1.14,[16]=1.08,[24]=.91})[d.id] or 1
        local chin=l*lengthRatio
        local dip=-math.deg(math.atan2(base,chin))
        orb("Pharynx","210F1A",hinge+V(.187*l,.15*(top-base),0),.63*l,(top+base)*.68,r*1.88)
        orb("Gullet",black,hinge+V(.408*l,.16*(top-base),0),.27*l,(top+base)*.54,r*1.68)
        orb("Skull",u,hinge+V(l*.46,.57*top,0),math.sqrt(l*l+top*top)*1.21,.56*top+.42,2.15*r,0,rise*.85)
        orb("Lower jaw",v,hinge+V(chin*.52,-.61*base,0),math.sqrt(chin*chin+base*base)*1.22,.32*base+.29,1.98*r,-5,dip*.87)
        for _,s in {-1,1} do
            for _,j in {-1,1} do
                local g=j==1 and 0 or -5
                local function row(t)
                    local z=math.sqrt(math.max(0,1-t^4))
                    local y0=(j==1 and top or -base)*(.065+.81*t+.023*math.sin(t*3))
                    return hinge+V((j==1 and l or chin)*t,y0,s*r*(.86+.21*math.sin(t*3.1))*z)
                end
                for i=0,4 do
                    local p,q=row(i/5),row((i+1)/5)
                    bar("Gum",tissue,p,q,r*.25,g)
                    bar("Lip",j==1 and u or v,p+V(0,j*.17*r,0),q+V(0,j*.17*r,0),.32*r,g)
                end
                for i=1,n do
                    local t=(i-.34)/n*.91+.047
                    local p=row(t)
                    local w=l/n*(d.id==16 and .28 or .445)
                    local length=f*(.47+.65*t)*(.95+.32*(i%2))*(j==1 and 1.14 or .87)
                    if d.id==16 then length*=i%3==1 and 1.27 or .57 end
                    if d.id==5 and j==1 and i%2==0 then length*=1.52 end
                    local root=p+V(0,j*.045,s*.065)
                    local tip=root+V(-length*.255,-j*length,-s*length*.142)
                    fin("Needle",bone,root-V(w,0,0),root+V(w,0,0),tip,w*.85,g)
                end
                local p=row(.981)
                fin("Front tooth",bone,p+V(.01,0,.13*r),p-V(.01,0,.13*r),p+V(-.26*f,-j*1.12*f,0),.14*r,g)
                local center=row(1)+V(0,0,.13*r*s)
                fin("Hook tooth",bone,center+V(0,0,.12*r),center-V(0,0,.12*r),center+V(-.29*f,-j*.73*f,0),.15*r,g)
            end
        end
    end
    function h.oculus(p,r,s,front,color,g,blind)
        local v=front and V(1,0,0) or V(.24,0,s)
        local function layer(name,col,f,size)
            orb(name,col,p+v*r*f,r*size,r*size,r*size,g or -4)
        end
        layer("Orbit",a,-.09,1.57)
        layer("Socket",black,.13,1.23)
        layer("Iris",color or c,.31,.96)
        if not blind then layer("Pupil",black,.59,.57) end
        orb("Glint","F5FFF7",p+v*r*.8+V(0,r*.15,0),r*.19,r*.19,r*.19,g or -4)
    end
    function h.ring(n,col,p,r,width,g,count)
        local function radial(t) return p+V(0,r*cos(t),r*sin(t)) end
        for k=1,count do
            bar(n,col,radial((k-1)*2*pi/count),radial(k*2*pi/count),width,g)
        end
    end
    function h.maw(p,r,n)
        orb("Oesophagus","491A25",p,.82*r,2.18*r,2.18*r)
        orb("Throat",black,p+V(.23*r,0,0),.57*r,r*1.95,r*1.95)
        h.ring("Gum","7C3436",p+V(.25*r,0,0),r,.21*r,-7,16)
        h.mouth=p+V(.62*r,0,0)
        for i=1,n do
            local q=i*2*pi/n
            local function point(t,x,distance)
                return p+V(x,cos(t)*distance,sin(t)*distance)*r
            end
            fin("Radial fang",bone,point(q-2.31/n,.33,1.02),point(q+2.31/n,.33,1.02),
                point(q+.11,.58,i%2==1 and .63 or .47),r*.117,-7)
        end
    end
    function h.coil(n,col,u,v,w,z,r,g,count)
        local prev=u
        for i=1,count do
            local t=i/count
            local q=u*(1-t)^3+v*3*(1-t)^2*t+w*3*t*t*(1-t)+z*t^3
            local width=r*(1.06-.95*t)
            bar(n,col,prev,q,width,g)
            if i<count then orb(n,col,q,width*.9,width*.9,width*.9,g) end
            prev=q
        end
    end
    function h.skull(p,r,ghost)
        local col=ghost and b or "C6BFA6"
        orb("Cranium",col,p,r*2.02,r*2.24,r*2.08)
        orb("Maxilla",col,p+V(.61,-.49,0)*r,1.36*r,1.39*r,1.48*r)
        orb("Nasal cavity",black,p+V(1.29,-.42,0)*r,.23*r,.38*r,.32*r)
        for _,s in {-1,1} do
            local pit=p+V(.96,.03,s*.516)*r
            orb("Socket",black,pit,.66*r,.95*r,.83*r,nil,0,0,-21*s)
            if not ghost then orb("Iris",c,pit+V(.3,0,0)*r,.23*r,.26*r,.26*r,-4) end
            bar("Jaw hinge",col,p+V(.59,-.43,.77*s)*r,p+V(1,-1.69,.53*s)*r,.22*r,-5)
            for i=1,3 do
                local base=p+V(1.09,-.81,s*(i-.5)*.21)*r
                fin("Incisor",bone,base-V(0,0,.11*r),base+V(0,0,.11*r),base+V(.08,-.43,0)*r,.16*r)
            end
        end
        orb("Jaw",col,p+V(1.08,-1.66,0)*r,.55*r,.34*r,1.26*r,-5)
        orb("Scream",black,p+V(.83,-1.21,0)*r,.52*r,1.08*r,1.29*r)
        h.hinge=p+V(.59,-.43,0)*r
        h.mouth=p+V(1.3,-1.16,0)*r
    end
    -- A tube follows an authored centreline. The distal end may animate in sequence.
    function h.spine(points,radii,col,mode)
        for i,p in points do
            local radius=radii[i]
            local g=mode=="fixed" and nil or (mode=="reverse" and #points-i+1 or i)
            if mode=="fixed" then g=nil end
            orb("Vertebra",col,p,2*radius,2*radius,2*radius,g)
            if i>1 then
                bar("Vertebral bridge",col,points[i-1],p,radii[i-1]+radius,g)
            end
        end
    end
    return h
end
