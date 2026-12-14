-- Original multipart sculptures for plates 26–35. Facing local +X.
local T=require("./Tools")
local V,C=T.V,T.C
local cos,sin,pi=math.cos,math.sin,math.pi
local ink,bone,wine="0B0912","DDD0A6","762130"
return function(m,d,h)
    local a,b,c=unpack(d.palette)
    local id=d.id
    local orb,horn,fin,bar,eye,coil=h.orb,h.horn,h.fin,h.bar,h.oculus,h.coil
    local sides={-1,1}
    local function trunk(w,height,length,x,y)
        orb("Mantle",a,V(x,y,0),length,height,w)
        orb("Underbelly",b,V(x-.25,y-.24*height,0),length*.88,height*.6,w*.89)
    end
    local function fork(x,y,l)
        orb("Peduncle",a,V(x,y,0),l*1.45,l*.52,l*.58,-1,9)
        h.tail(x-l*.49,y-.08,l*.4,1.63,1.03)
    end
    if id==26 then
        h.skull(V(1.27,1.14,0),.81)
        orb("Nape",a,V(.33,1.08,0),1.9,1.05,1.5,nil,-14)
        orb("Body",a,V(-.53,.44,0),3.05,1.72,1.93,nil,32)
        orb("Waist",a,V(-1.64,-.58,0),1.81,1.39,1.56)
        for _,s in sides do
            local g=2+s
            for i=1,5 do
                local p=V(.59-.34*i,1.53-.21*i,s*.29)
                h.arc("Rib",b,p,p+V(.4,-.31,s*1.29),p+V(.6,-1.34,s*.28),.162,4)
            end
            local arm=V(.14,.86,s*1.06)
            local elbow=V(1.24,-.28,s*2.05)
            local wrist=V(2.65,-2.02,s*2.32)
            orb("Joint",b,arm,1.23,1.18,1.06,g)
            bar("Humerus",a,arm,elbow,.83,g)
            bar("Ulna",b,elbow,wrist,.45,g)
            bar("Sinew",a,elbow+V(-.21,0,0),wrist,.32,g)
            orb("Hand",a,wrist,.99,.41,.86,g)
            for k=-2,2 do horn("Claw",b,wrist+V(.19,0,.14*k),wrist+V(.98,.24,.24*k),wrist+V(1.42-.12*k*k,-.62,.47*k),.205,g) end
            local knee=V(-1.1,-.74,1.89*s)
            bar("Thigh",a,V(-1.97,-.57,.4*s),knee,1.08,g)
            bar("Shin",b,knee,V(-2.66,-2.35,1.58*s),.57,g)
            orb("Foot",a,V(-2.25,-2.47,1.64*s),1.8,.37,.77,g)
        end
    elseif id==27 then
        h.jaws(1.1,.07,2.1,1.24,2.08,1.19,11,1.17,b,a)
        local pts={V(.99,.8,0),V(.04,1.27,0),V(-1,1.23,0),V(-2,1,0),V(-3,.58,.11),V(-3.85,-.14,.2),V(-4,-1.13,.25),V(-3.43,-1.96,.19),V(-2.58,-2.44,0),V(-1.75,-2.29,0),V(-1.37,-1.74,0)}
        h.spine(pts,{1.25,1.16,1.05,.96,.83,.74,.62,.53,.43,.28,.16},a)
        for i,p in pts do
            local l=(1-i*.067)
            local n=(pts[math.max(i-1,1)]-pts[math.min(i+1,#pts)]).Unit
            local up=V(-n.Y,n.X,0)
            horn("Crest",b,p+.7*l*up,p+1.67*l*up,p+(2*up-n)*l,.59*l,i)
            for _,s in sides do
                horn("Rib",b,p+up*l,p+V(0,0,s*2.54*l),p+(-1.37*up+.33*n)*l+V(0,0,.55*s*l),.35*l,i)
                orb("Pulse",c,p+V(0,0,1.26*l*s),.24*l,.42*l,.18*l,i)
            end
        end
        for _,s in sides do
            eye(V(1.98,1.22,1.1*s),.57,s,false,c,nil,true)
            horn("Temple",b,V(2.2,1.51,.9*s),V(1.34,1.86,1.34*s),V(.58,2.41,1.54*s),.44)
            horn("Fang",bone,V(2.91,1.18,.77*s),V(3.38,.56,.92*s),V(2.75,-.68,.89*s),.28)
        end
    elseif id==28 then
        orb("Medusa",a,V(0,1.31,0),5.56,3.11,4.53)
        orb("Pulse",c,V(0,1.14,0),3.72,2.11,3.13,-7)
        for i=1,12 do
            local q=pi*i/6
            local edge=V(2.39*cos(q),.82,1.93*sin(q))
            orb("Bell",b,edge,1.21,1.12,1.29,-7)
            h.arc("Vein",c,V(0,2.9,0),edge*1.15+V(0,2,0),edge,.12,6,-7)
            local tip=V(3.9*cos(q)-1,-2.18-(i%4)*.71,2.16*sin(q))
            coil("Stinger",b,edge,edge+V(1,-2,0),tip+V(-1.7,1.89,0),tip,.24,i,9)
            if i%2==0 then
                orb("Cranium",b,tip,.89,.92,.85,i)
                orb("Chin",b,tip+V(.11,-.38,0),.5,.52,.62,i)
                for _,s in sides do
                    orb("Socket",ink,tip+V(.31,.01,s*.218),.29,.36,.29,i)
                    orb("Iris",c,tip+V(.429,.01,s*.274),.082,.14,.11,i)
                end
            end
        end
        h.mouth=V(0,.2,0)
    elseif id==29 then
        trunk(2.58,3.1,5.63,-1.47,.94)
        fork(-4.02,1.05,2.36)
        h.jaws(.04,.35,2.29,1.44,1.36,1.27,11,.82,b,a)
        for i=1,8 do
            local p=V(1.24-i*.72,2.23-.04*i,0)
            horn("Crest",b,p-V(0,.48,0),p+V(-.16,.79,0),p+V(-.77,1.19-.08*i,0),.48)
        end
        for _,s in sides do
            eye(V(.89,1.69,1.08*s),.61,s,false,c,nil,true)
            for i=1,6 do
                local p=V(.24-i*.52,1.96,1*s)
                horn("Rib",b,p,p+V(-.86,-.46,.96*s),p+V(-.41,-2.32,-.11*s),.31)
            end
            h.sail("Pectoral",a,V(-.27,1,.85*s),V(-2,-.16,.79*s),V(-2.5,-1.7,2.5*s),-2)
        end
        for i=1,7 do
            local z=(i-4)*.53
            local p=V(3.7-.8*cos(i*2.1),-1.95+.46*sin(i*2),z)
            h.arc("Hatchling","50423B",V(.92,.17,z*.43),V(3.43,.9,z*.84),p,.44,7,i,.74)
            local t=p+V(.29,-.14,0)
            orb("Skull",b,t,.84,.55,.51,i,-27)
            for _,s in sides do
                orb("Iris",c,t+V(.14,.04,s*.235),.14,.14,.14,i)
                bar("Fang",bone,t+V(.27,-.14,s*.143),t+V(.17,-.56,s*.143),.094,i)
            end
        end
    elseif id==30 then
        trunk(2.49,2.68,5.3,-.73,-.63)
        fork(-3.23,-.51,2.9)
        h.jaws(.82,-.93,2.32,.9,1.28,1.12,11,.64)
        local cap=V(.7,1.34,0)
        orb("Helmet",b,cap,3.38,3.27,3.37)
        orb("Gorget","805336",V(.73,.11,0),3.78,.58,3.76)
        orb("Valve",a,V(.64,2.97,0),1.38,.49,1.41)
        h.ring("Porthole","F5CA7D",cap+V(1.35,0,0),.9,.25,0,16)
        orb("Lens",ink,cap+V(1.48,0,0),.68,1.8,1.8)
        for _,s in sides do
            eye(V(1.93,-.13,1.03*s),.26,s)
            local port=cap+V(0,0,1.48*s)
            orb("Gorget","674735",port,1.9,1.9,.7)
            orb("Lens",ink,port+V(0,0,.28*s),1.65,1.61,.46)
            for j=-2,2 do
                local u=port+V(.247*j,0,s*.49)
                bar("Grate",b,u+V(0,.67,0),u-V(0,.67,0),.106)
            end
            for j=1,2 do
                coil("Hose","342E34",cap+V(-1.34,j*.36,.72*s),V(-4,5-j*2,1.26*s),V(-4+j,1-3*j,2.55*s),V(.17,-1.13,.88*s),.27,j,15)
            end
            h.sail("Flipper",a,V(0,0,s),V(-1,-1,s),V(-1.25,-2.47,1.82*s),-2)
        end
    elseif id==31 then
        h.jaws(.49,-.2,1.59,.86,1.49,.88,8,.9)
        orb("Abdomen",a,V(-1.32,.76,0),4.91,2.68,2.61,nil,-19)
        for _,s in sides do
            for j=1,4 do
                local g=j+(s+1)*2
                local p=V(1-j*.78,.38,s*.65)
                local elbow=V(2.41-j*1.52,1.85-.37*j,s*(2.4+.37*j))
                local wrist=elbow+V(2.23-j*.68,-1.81,s*1.15)
                bar("Leg",b,p,elbow,.348,g)
                bar("Tibia",b,elbow,wrist,.28,g)
                orb("Joint",a,elbow,.54,.53,.53,g)
                horn("Scythe",bone,wrist,wrist+V(1,-.87,s*.27),wrist+V(.57,-2.12,-s*.51),.45,g)
            end
            for j=1,5 do
                local p=V(.24-.68*j,1.33+.12*j,0)
                horn("Rib",b,p,p+V(-.8,.12,2.31*s),p+V(.07,-1.91,.96*s),.284)
                horn("Barb",b,p,p+V(-.22,1,.31*s),p+V(-1.18,1.17,.52*s),.34)
            end
            eye(V(1.08,.56,.75*s),.34,s)
            bar("Sickle arm",a,V(-.61,.41,.55*s),V(1.55,2.95,2.45*s),.442,-6)
            horn("Scythe",bone,V(1.55,2.95,2.45*s),V(4.65,3.62,2.63*s),V(4.14,.68,2.33*s),.668,-6)
        end
    elseif id==32 then
        trunk(3.8,3.05,5.89,-1.18,0)
        h.jaws(.47,-.27,3.12,.98,1.14,1.43,13,.69)
        for i=-2,2 do
            for j=-1,1 do
                local p=V(i*1.13-.95,1.51-i*i*.178-.37*j*j,1.16*j)
                orb("Scute",b,p,1.84,.96,1.65,nil,-i*14,0,24*j)
                local top=p+V(-.71,.68+.41*((i+2*j)%4),.32*j)
                fin("Scute",a,p-V(.66,0,0),p+V(.66,0,0),top,.75)
                horn("Coral",c,p+V(.31,.07,0),top+V(.49,-.54,.13),top,.16)
            end
        end
        for _,s in sides do
            eye(V(1.92,.55,1.31*s),.38,s)
            for j=1,2 do
                local u=V(3-j*2.86,-.58,s*1.17)
                local v=u+V(-.53,-1.04,s*1.94)
                bar("Limb",a,u,v,1.46,j)
                for k=-1,1 do horn("Talon",bone,v+V(k*.32,0,0),v+V(.1+k*.36,-.21,.64*s),v+V(.2+k*.58,-.64,s),.36,j) end
            end
        end
    elseif id==33 then
        trunk(4.16,4.94,7.81,-.26,.58)
        orb("Melon",a,V(2.06,1.58,0),4.87,2.88,3.93,nil,-9)
        for _,s in sides do
            for j=1,4 do
                local p=V(-.93-.49*j,1.3,1.83*s)
                horn("Keel",b,p,p+V(-.1,-1.43,.4*s),p+V(.52,-2.53,-.54*s),.19)
            end
            for j=1,3 do eye(V(2+j*.64,1.8-.24*j,(1.98-.105*j)*s),.33,s,false,c,nil,true) end
        end
        fork(-3.74,0,3.62)
        h.jaws(1.16,-.24,3.21,1.18,1.59,1.56,17,.76)
        h.sail("Keel",a,V(.14,1.46,0),V(-2.96,1.21,0),V(-3.47,3.17,0),nil,.51)
        for _,s in sides do
            h.sail("Flipper",a,V(.97,.11,1.46*s),V(-1.31,-.67,s),V(-2.21,-2.24,3.88*s),-2,.36)
            for j=1,6 do eye(V(1.19+.417*j,.54+.27*sin(j*3.95),s*(1.56+.074*cos(j))),.32-j*.017,s,false,c,nil,true) end
            for j=1,4 do
                local p=V(.29-.37*j,.28+.18*sin(j),s*2.04)
                orb("Scar",wine,p,.242,1.42,.19,nil,32)
                bar("Suture",b,p+V(-.25,.13,.11*s),p+V(.19,.19,.11*s),.07)
            end
        end
    elseif id==34 then
        trunk(3.37,4.31,4.48,-.77,0)
        fork(-2.82,.13,2.51)
        h.jaws(.44,-.29,2.25,1.58,2.29,1.45,9,1.28,a,b)
        h.arc("Stalk",b,V(.11,1.67,0),V(2.23,5.76,0),V(3.43,2.71,0),.24,12,-8,.38)
        orb("Lure",c,V(3.43,2.51,0),.65,.9,.65,-8)
        for i=1,6 do
            local p=V(.14-i*.45,1.88-.05*i*i,0)
            h.sail("Web",b,p,p-V(.71,.44,0),p+V(-.94,1.18,0))
        end
        for _,s in sides do
            eye(V(1.12,1.16,1.43*s),.74,s)
            horn("Brow",b,V(1.89,1.42,1.42*s),V(.42,2.69,1.57*s),V(-.87,1.66,s),.42)
            h.sail("Pectoral",a,V(0,.5,1.51*s),V(-.8,-.79,1.14*s),V(-2.47,-1.54,2.69*s),-2)
            horn("Fang",bone,V(2.52,-2.24,.66*s),V(3.58,-1.59,1.17*s),V(2.79,-.38,s),.32,-5)
            for j=1,3 do
                local p=V(2.55-.48*j,-2.51+.48*j,s)
                orb("Drip",wine,p,.124,.59+.32*cos(j),.12,-5)
            end
        end
    else
        orb("Mantle",a,V(0,-.75,0),3.02,2.43,3.58)
        for i=1,8 do
            local q=(i+.5)*pi/4
            local dir=V(sin(q),0,cos(q))
            local tip=dir*4.36+V(.22,(-1)^i*1.58-.48,0)
            coil("Arm",a,dir*.67-V(0,.64,0),dir*3-V(0,4.21,0),dir*5.75+V(0,(-1)^i*3.91,0),tip,1.04,i,12)
            for j=1,4 do orb("Sucker",b,dir*(1.52+.27*j)+V(.36,-1.93+.09*j*(-1)^i,0),.29,.29,.33,i) end
        end
        for _,s in sides do
            local last=V(0,-.84,s*.21)
            for j=1,12 do
                local q=j/12
                local z=s*(.25+1.63*sin(q*2.51))
                local p=V(0,-.84+q*5.06,z)
                bar("Jaw",a,last,p,.94-.39*q,-6)
                bar("Gum",b,last+V(.41,0,0),p+V(.41,0,0),.29,-6)
                local root=p+V(.37,0,0)
                fin("Fang",bone,root,root-V(0,.33,0),root+V(.31,-.42,-.77*s),.22,-6)
                last=p
            end
            bar("Decoy",c,V(.17,1.39,.22*s),V(.16,.42,.66*s),.14,-7)
            bar("Decoy",c,V(.21,.71,.11*s),V(.22,-.46,.22*s),.21,-7)
        end
        orb("Decoy",b,V(.14,1,0),.47,1.21,.66,-7)
        orb("Pulse",c,V(.14,1.91,0),.6,.67,.56,-7)
        h.mouth=V(.7,1,0)
    end
end
