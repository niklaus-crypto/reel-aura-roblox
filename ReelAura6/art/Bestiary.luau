-- Each numbered entry defines one species, including its own body plan and motion groups.
local T=require("./Tools")
local anatomy=require("./Anatomy")
local V,C,R=T.V,T.C,T.rot
local pi,sin,cos=math.pi,math.sin,math.cos
local ink,bone,red="0A0913","EEE2C0","932938"
local sides={-1,1}
return function(parent,d)
    local m=T.new("Model",parent,d.name)
    m.PrimaryPart=T.part(m,"Pivot",V(.2,.2,.2),C(),ink,nil,1,true)
    local id=d.id
    local a,b,c=unpack(d.palette)
    local h=anatomy(m,d)
    local o,orb,fin,sail,bar,arc,horn,eye=h.o,h.orb,h.fin,h.sail,h.bar,h.arc,h.horn,h.oculus
    local jaws,coil=h.jaws,h.coil
    local function dorsal(x,y,length,height,number,col,g)
        local last=V(x,y,0)
        for i=1,number do
            local t=i/number
            local p=V(x-length*t,y+height*sin(t*pi*.9)*(1.83-t),0)
            local u=V(x-length*t,y-.26,0)
            fin("Web",col,u,last,p,.14,g)
            bar("Dorsal ray",b,u,p+V(-.19,.22,0),.092,g)
            last=p
        end
    end
    local function fluke(x,y,len,up,down)
        local root=V(x,y,0)
        for _,s in sides do
            local prev=V(x-len*.57,y,0)
            for j=1,4 do
                local tip=V(x-len*(.57+.11*j),y+s*(s==1 and up or down)*j/4,0)
                fin("Tail web",a,root,prev,tip,.18,-1)
                bar("Tail ray",b,root,tip,.085,-1)
                prev=tip
            end
        end
    end
    local function lateral(x,y,z,length,sweep)
        for _,s in sides do
            local p=V(x,y,z*s)
            local tip=p+V(-length,-sweep,1.26*s)
            fin("Pectoral",a,p+V(-.96,.26,0),p+V(.33,-.49,0),tip,.28,-2)
            for j=0,2 do bar("Ray",b,p+V(-.48*j,.14*j,0),tip,.092,-2) end
        end
    end
    local function lure(u,v,w,col)
        arc("Filament",b,u,v,w,.18,10,-8,.81)
        orb("Bulb",a,w,.49,.77,.53,-8)
        orb("Lure",col,w+V(.06,-.22,0),.53,.72,.54,-8)
        orb("Glint",bone,w+V(.14,-.23,-.19),.22,.33,.24,-8)
    end
    if id==1 then
        -- The first encounter. Concave jaw, lantern and a ribbed, swelling flank.
        o("Bellows",a,-.42,.26,0,6.8,4.12,3.76,9)
        o("Cowl",a,1.12,.82,0,4.41,3.18,3.8,12)
        o("Caudal stock",a,-3.03,.01,0,2.85,1.18,1.56)
        fluke(-3.62,.03,1.97,1.51,1.42)
        dorsal(.28,1.59,3.11,1,8,a)
        lateral(-.56,-.34,1.43,2.94,1.97)
        jaws(.99,-.71,3.31,2.26,1.93,1.66,10,.97,a,"667E6C")
        for _,s in sides do
            eye(V(2.04,1.29,s*1.45),.71,s,nil,nil,nil,true)
            horn("Brow",b,V(.57,1.8,s*1.56),V(1.96,2.26,s*2),V(2.77,1.43,s*1.31),.32)
            for j=1,4 do
                local x=.87-.51*j
                local z=(1.92-.056*j)*s
                arc("Gill",ink,V(x,.95,z),V(x-.75,0,z*1.12),V(x-.12,-.92,z),.27,4,nil,.71)
                bar("Gill rim",b,V(x-.11,.87,z),V(x-.48,.11,z*1.1),.085)
            end
        end
        lure(V(1.86,2,0),V(4.71,4.58,0),V(5.14,.71,0),"FF6B47")
    elseif id==2 then
        -- Bones bridge the gaps between exposed ribs. The head breaches first.
        for j=0,13 do
            local x=1.96-j*.64
            local y=.37+.61*cos(j*.36)
            local r=.47-.017*j
            local p=V(x,y,0)
            orb("Joint",b,p,.83,r*1.37,r*2,j+1)
            fin("Neural spine",b,p+V(.29,0,0),p-V(.3,0,0),p+V(-.66,1.91-.105*j,0),.24,j+1)
            if j<10 then
                for _,s in sides do
                    local span=(.33+1.39*sin(.4+j*.28))
                    local knee=p+V(-.1,-.74*span,s*span)
                    arc("Rib",b,p,p+V(.46,.15,s*span),knee,.282,3,j+1,.92)
                    horn("Rib tip",b,knee,knee+V(-.26,-1.1*span,0),p+V(-.23,-1.8*span,.22*s),.26,j+1)
                end
            end
        end
        o("Vestige","63212A",-.23,-.61,0,3.82,1.51,1.43)
        o("Cranium",b,2.79,.43,0,3,2.53,2.48,-12)
        jaws(2.73,-.11,2.93,.51,1.86,1.05,6,.84,b,b)
        for _,s in sides do
            eye(V(3.32,.71,s*1.07),.81,s,nil,nil,nil,true)
            horn("Horn",b,V(2.71,1.16,s*.72),V(1.08,2.09,s*1.22),V(1.61,3.64,s*1.42),.73)
            local elbow=V(.2,-1.9,2.35*s)
            bar("Humerus",b,V(1.59,.17,s),elbow,.47,1)
            bar("Radius",b,elbow,V(1.12,-3.41,2.55*s),.32,2)
            for i=-1,1 do horn("Finger",b,V(1.12,-3.36,s*2.51),V(1.89,-3.86,s*(2.6+i*.36)),V(1.47,-4.46,s*(2.53+i*.42)),.19,2) end
        end
    elseif id==3 then
        -- A pale miniature decoy is suspended from a long arch.
        o("Body",a,-.06,.11,0,6.73,4.31,3.75,8)
        o("Belly","493840",-.56,-.81,0,5.68,3.1,3.29)
        o("Caudal peduncle",a,-3,.09,0,3,1.64,1.7)
        fluke(-3.72,0,1.94,1.88,1.63)
        dorsal(1.76,1.74,3.76,1.14,9,"803D3A")
        jaws(.93,-.54,3.07,1.54,1.9,1.56,6,.98,a,b)
        for _,s in sides do
            horn("Chin barb",b,V(3.83,-1.96,s*.94),V(4.23,-2.74,s),V(3.37,-3.11,s*.79),.36,-5)
        end
        for _,s in sides do
            eye(V(1.56,1.24,s*1.42),.63,s)
            eye(V(-1.31,.31,s*1.64),.52,s,nil,"E57342")
            bar("Gill flap",b,V(.82,.6,s*1.91),V(-.16,-1.41,s*1.42),.24)
        end
        lateral(-.4,-.5,1.46,2.37,1.45)
        local endpt=V(6.84,1.64,0)
        lure(V(2.26,1.52,0),V(5.57,5.62,0),endpt,c)
        orb("Decoy",b,endpt-V(0,.86,0),.8,1.39,.69,-8)
        for _,s in sides do
            bar("Decoy arm",b,endpt+V(0,-.37,0),endpt+V(s*.85,-1.82,0),.19,-8)
            bar("Decoy tail",b,endpt-V(0,1.32,0),endpt+V(.33*s,-2.72,0),.205,-8)
        end
    elseif id==4 then
        o("Medusa",a,.89,1.59,0,4.43,3.26,4.12,23)
        o("Inner bell",c,1.22,1.33,0,3.66,2.27,3.53,23)
        local last
        for i=0,11 do
            local q=i*pi/6
            local rim=V(1+2.04*cos(q),1+.72*cos(q),2.06*sin(q))
            arc("Canal",b,V(.39,3.07,0),rim+V(0,1.63,0),rim,.21,4,-7)
            orb("Fringe",b,rim,.97,.85,1.02,-7)
            if i%2==0 then orb("Organ",c,rim-V(0,.31,0),.59,.82,.61,-7) end
            local tip=V(-5.51+1.78*sin(i*7),-1.64+1.67*sin(q*3.5),sin(q)*3.11)
            coil("Stinger",i%3==0 and c or b,rim,rim-V(.25,5.36,0),tip+V(1.49,2.62*cos(q*3.11),0),tip,i%3==0 and .32 or .17,i+1,8)
        end
    elseif id==5 then
        o("Host",a,-.46,.16,0,7.43,4.49,4.53)
        o("Stock",a,-3.54,0,0,2.6,1.56,1.64)
        fluke(-3.96,0,1.76,1.86,1.99)
        jaws(.74,-.29,3.4,1.49,1.94,1.57,11,.79,a,a)
        for _,s in sides do
            eye(V(1.94,1.11,1.46*s),.49,s,nil,"FFAA89")
            for j=0,6 do
                local x=.86-(j%4)*1.15
                local y=j<4 and 1.21 or -.57
                local p=V(x,y,(1.86-.09*x*x)*s)
                local r=.85+.23*sin(j*4.8+1)
                orb("Brood blister",b,p,1.83*r,2.16*r,1.48*r,-7,17*j)
                orb("Embryo",c,p+V(0,.06,.59*s)*r,r,r*1.33,r*.5,-7)
                orb("Larva","873D45",p+V(-.05,-.11,.81*s)*r,r*.55,r*.63,r*.24,-7)
                orb("Fleck",bone,p+V(.17,.34,.79*s)*r,.28,.33,.21,-7)
            end
        end
        dorsal(.63,1.93,3.08,.67,6,a)
        lateral(1,-1.12,1.31,1.2,1.8)
    elseif id==6 then
        o("Abdomen",a,-1.21,.46,0,3.82,3.01,3.4)
        for j=0,5 do o("Shell segment",b,-.22-j*.44,.31,0,.31,3.35-.09*j,3.54-.03*j,13) end
        h.skull(V(1.14,.69,0),1.37,false)
        for _,s in sides do
            for i=1,4 do
                local g=i+(s+1)*2
                local p=V(-3.32+i*1.52,.06,1.39*s)
                local knee=V(p.X-.62,3.52-i*.34,s*(3.01+i*.56))
                local ankle=V(p.X+.03,.11,s*(5.68+i*.32))
                bar("Femur",b,p,knee,.37,g)
                orb("Joint",a,knee,.62,.61,.67,g)
                bar("Tibia",b,knee,ankle,.31,g)
                horn("Stilt",b,ankle,ankle+V(-.08,-1.2,s*.43),ankle+V(.21,-3.32,.67*s),.31,g)
            end
        end
    elseif id==7 then
        o("Mantle",a,-.71,1.67,0,3.62,5.04,3.69,31)
        o("Hood",a,.72,.47,0,3.58,2.51,3.61)
        for _,s in sides do
            eye(V(1.99,.61,s*1.01),.61,s,true,c,nil,true)
            horn("Beak",ink,V(1.91,.27,.17*s),V(2.92,-.56,.26*s),V(2.71,-1.14,.11*s),.81,-5)
            for j=1,4 do
                local g=j+(s+1)*2
                local u=V(.95*j-2,-.27,s)
                local mid=V(-3.41+j*1.53,-2.46-.71*cos(j),s*(5.87-.61*j))
                local tip=V(-1.92+j*1.43,j==1 and 2.88 or .41-j*.4,s*(5.46-.19*j))
                coil("Tentacle",a,u,V(u.X,-1.9,1.91*s),mid+V(-1,-1.36,-s),mid,1.26,g,5)
                arc("Tip",a,mid,mid+V(.72,1.01,2*s),tip,.56,6,g,.26)
                for k=1,4 do
                    local t=k/5
                    local q=u*(1-t)^3+V(u.X,-1.9,1.91*s)*3*(1-t)^2*t+(mid+V(-1,-1.36,-s))*3*t*t*(1-t)+mid*t^3
                    local rad=.53-.3*t
                    orb("Sucker",b,q+V(.96*rad,0,0),rad,rad,rad,g)
                end
            end
        end
    elseif id==8 then
        o("Hunched back",a,-.42,.56,0,6.96,4.41,3.99,11)
        o("Hind body",a,-2.98,-.33,0,4.12,2.14,1.97,12)
        fluke(-4.53,-.6,1.04,1.41,1.26)
        jaws(.31,-.33,3.66,3.03,3.41,1.94,11,1.02,a,b)
        for _,s in sides do
            for i=0,5 do
                orb("Iris",c,V(1.44+.51*i,-1.64-i*.394,(2.06-.024*i*i)*s),.29,.26,.29,-5)
            end
        end
        for _,s in sides do
            for j=0,8 do
                local x=1.48-(j%5)*1.04
                local y=j<5 and 1.96-x*x*.074 or .27
                local p=V(x,y,s*((j<5 and 1.26 or 1.9)-.071*x*x))
                eye(p,.42+.23*math.cos(j*1.67)^2,s,nil,c,-7,true)
            end
            for j=0,4 do
                local x=1.51-j*.93
                fin("Barb",b,V(x,2,.64*s),V(x-.56,1.82,.61*s),V(x-.61,3.76-.31*j,1.26*s),.19)
            end
        end
        lateral(-1.33,-.28,1.33,2.21,1.53)
    elseif id==9 then
        -- A continuous ivory ridge interlocks over a dark jointed underbody.
        o("Muscle",a,-.52,0,0,7.49,2.77,2.47)
        o("Occiput",b,2.35,.64,0,3.73,2.72,3.13,-8)
        jaws(1.69,-.22,3.58,.79,1.44,1.24,7,.77,b,b)
        for j=0,7 do
            local x=1.01-.75*j
            local r=1.92-.16*j
            o("Rib guard",a,x,0,0,1.13,r*1.73,r*1.84,-8,0,0,j+1)
            o("Rib ridge","AE967B",x-.22,.17,0,.49,r*1.69,r*1.94,-12,0,0,j+1)
            o("Plating",b,x,.67*r,0,1.88,r*.96,r*1.77,21,0,0,j+1)
            fin("Plate crest",b,V(x+.41,r,0),V(x-.51,r*.68,0),V(x-1.08,r*1.71,0),.47,j+1)
        end
        for _,s in sides do
            eye(V(3.1,.89,s*1.29),.59,s)
            horn("Socket spur",b,V(3.6,1.12,1.11*s),V(2.24,2.19,1.44*s),V(1.43,2.16,1.58*s),.51)
            for i=1,3 do o("Pit",a,3.31+i*.48,.67-i*.08,s*(1.21-.072*i),.34,.26,.21) end
            sail("Bone fin",b,V(1.74,0,1.25*s),V(.64,-.34,1.37*s),V(-.57,-2.43,2.46*s),-2,.44)
        end
        h.tail(-4.29,0,1.24,1.52,1.17)
    elseif id==10 then
        -- A corroded copper diving bell with a bolted glass port and octopus legs.
        o("Helmet",b,0,1.52,0,4.3,4.65,4.37)
        o("Gorget","674834",0,-.46,0,5.01,1.87,4.71)
        local function drum(col,y,r,depth)
            T.part(m,"Collar",V(depth,r,r),C(0,y,0)*R(0,0,90),col,"Metal",nil,true,"Cylinder")
        end
        drum(b,3.68,2.13,.45)
        drum(ink,3.88,1.81,.22)
        drum(b,-.02,4.71,.37)
        drum("916638",-.88,4.57,.39)
        for _,s in sides do
            o("Valve","45776A",0,1.33,2.01*s,1.96,1.84,.74)
            o("Inlet",ink,0,1.33,2.37*s,1.43,1.43,.32)
            bar("Pipe",b,V(-1.82,.03,s*1.47),V(-1.82,2.83,s*1.47),.32)
            o("Control",b,-1.82,2.81,s*1.47,.67,.71,.71)
            for j=1,4 do
                local v=V(-2+j*.82,-.6,1.64*s)
                local q=V(-3.7+j*1.67,1.2+1.31*cos(j*1.71),s*(5.42-.47*j))
                local g=j+(s+1)*2
                coil("Tentacle",a,v,V(v.X,-3.94,s*2.51),q+V(1,-4.09,s*1.19),q,1.11,g,8)
                arc("Curl",a,q,q+V(0,1.36,.19*s),q+V(.54,1.01,-.82*s),.27,5,g,.21)
            end
        end
        local center=V(1.96,1.48,0)
        orb("Port",ink,center,.88,2.84,2.84)
        orb("Glass","0D2E36",center+V(.21,0,0),.71,2.1,2.1)
        h.ring("Bronze rim","976633",center+V(.3,0,0),1.22,.34,0,18)
        for i=0,9 do
            local t=i*pi/5
            orb("Bolt","E2C386",center+V(.46,1.21*cos(t),1.21*sin(t)),.17,.19,.19)
        end
        o("Reflection",c,2.52,1.84,-.34,.13,.61,.18,0,0,-36)
    elseif id==11 or id==14 then
        local ghost=id==14
        local p=V(1.64,1.32,0)
        h.skull(p,1.13,ghost)
        o("Chest",a,.09,.16,0,3.51,2.58,2.23,24)
        arc("Body",a,V(-.41,-.08,0),V(-1.91,-1.61,0),V(-4.51,-.83,0),2.14,6,-1,.36)
        for _,s in sides do
            local elbow=V(.69,-.91,3.17*s)
            local wrist=V(2.09,-2.04,4.61*s)
            bar("Arm",b,V(.25,.67,s*.61),elbow,.74,-2)
            orb("Joint",a,elbow,.62,.75,.66,-2)
            bar("Wrist",b,elbow,wrist,.54,-2)
            for j=-1,2 do
                horn("Finger",b,wrist,wrist+V(.83,.27*j,s*.52),wrist+V(.96,.42*j-.81,s*(.86+.12*j)),.175,-2)
            end
            for j=0,3 do
                local z=(1.2-.13*j)*s
                bar("Rib",b,V(1.13-.51*j,.46-.21*j,z),V(1.08-.49*j,-.49-.21*j,z),.16)
            end
        end
        if ghost then
            for j=0,9 do
                local q=j*.2*pi
                coil("Wake",j%2==0 and b or c,V(.33,1.22*sin(q),cos(q)),V(-2.21,2.71*sin(q),2*cos(q)),V(-3.91,.22,cos(q)),V(-6.01+sin(j*4),2.13*sin(q),1.42*cos(q)),.47,j+1,7)
            end
        else
            for _,s in sides do
                sail("Ear",a,V(1.63,1.42,s),V(1.24,.56,s*.93),V(-.49,2.42,s*1.34))
                sail("Fluke",a,V(-3.21,-.87,0),V(-4.54,-.93,0),V(-5.99,-2.43,s*2.17),-1)
            end
            dorsal(.71,1.14,2.78,1.27,6,a)
            coil("Tongue",red,V(2.76,.07,0),V(4.81,-.37,0),V(2.61,-2.31,.53),V(4.51,-1.66,-.36),.51,-5,7)
        end
    elseif id==12 then
        -- Kelp tendrils curl tangentially away from the round throat.
        o("Core",a,0,0,0,3.94,5.34,5.34)
        h.maw(V(1.52,0,0),2.09,22)
        for i=0,12 do
            local q=i*2*pi/13
            local function point(x,r,t) return V(x,r*cos(q+t),r*sin(q+t)) end
            local tip=point(.31,5.23+.73*sin(i*2.1),.28)
            coil("Kelp",i%2==1 and a or b,point(.12,1.94,0),point(.38,3.72,-.31),point(.64,4.32,.63),tip,.81,i+1,7)
            fin("Leaf",b,point(.46,2.17,0),point(.62,3,.25),point(.06,3.76,-.24),.27,i+1)
        end
    elseif id==13 then
        -- Seven overlapping carapace rings, paired claws and long forward antennae.
        for j=0,6 do
            local x=2.16-.88*j
            local y=.93-.142*(j-3)^2
            local r=2.24-.116*(j-3)^2
            o("Tergite",a,x,y,0,1.98,r*1.54,r*2.21,13+5*j,0,0,j+1)
            o("Rim",b,x-.24,y+.22,0,1.57,r*1.57,r*2.28,24,0,0,j+1)
            for _,s in sides do
                local knee=V(x,-.41,s*(r+.95))
                bar("Leg",a,V(x,-.34,r*.57*s),knee,.52,j+1)
                horn("Foot",b,knee,knee+V(-.11,-1.36,.35*s),knee+V(.68,-2.08,.57*s),.51,j+1)
            end
        end
        o("Mask",a,2.53,-.01,0,2.96,2.41,3.78)
        jaws(2.84,-.61,1.58,.59,1.36,1.14,5,.72,a,a)
        for _,s in sides do
            eye(V(3.29,.36,1.27*s),.61,s)
            horn("Chelicera",b,V(3.36,-.74,s*1.41),V(5.49,-.83,s*2),V(4.74,-1.86,.32*s),.61,-5)
            arc("Feelers",b,V(3.37,.61,s*.59),V(5.4,1.6,s*2.7),V(6.87,.09,3.72*s),.21,7,-8)
            sail("Paddle",a,V(-3.3,0,s*.91),V(-3.01,-.12,0),V(-5.01,.36,s*1.94),-1)
        end
    elseif id==15 then
        o("Shell",a,-.87,.34,0,7.41,5.58,5.89)
        o("Lip",b,-.87,-.63,0,7.73,1.26,6.26)
        o("Neck",a,1.96,-.31,0,3.43,2.45,2.75)
        o("Head",b,3.58,-.24,0,3.64,3,3.08)
        jaws(3.21,-.78,2.21,.87,1.47,1.29,5,1.1,b,b)
        for _,s in sides do
            eye(V(4.12,.11,1.42*s),.59,s)
            for j=0,3 do
                local x=-3.53+j*1.67
                local r=1.65-.22*(j-1.5)^2
                o("Scute",b,x,1.22,s*1.72,r*1.31,2.11,r,-8,0,33*s)
                fin("Ridge",b,V(x+.76,1.11,0),V(x-1.32,1.03,0),V(x-.51,3.96-.41*(j-1.5)^2,0),1.03)
                for k=1,3 do
                    local p=V(x+.43*cos(2.1*k),1.15+.55*sin(2.1*k),s*(1.8+r*.43))
                    orb("Barnacle","D2BB84",p,.54,.69,.54)
                    orb("Pore","533C2D",p+V(.03,.09,.22*s),.31,.38,.19)
                end
            end
            for _,x in {1.12,-2.93} do
                local p=V(x,-1.61,s*2.45)
                orb("Paddle",a,p,1.77,2.11,3.69,-2,14,-17*s,27*s)
                for j=1,3 do
                    horn("Claw",b,p+V(.63,-.37,.31*j*s),p+V(1,-.68,.52*j*s),p+V(1.41,-1.26,.59*j*s),.37,-2)
                end
            end
        end
    elseif id==16 then
        o("Torso",a,-.09,.16,0,8.3,3.28,2.69,5)
        o("Stock",a,-3.11,-.11,0,3.72,1.61,1.39)
        o("Cranium",b,1.82,.63,0,4.65,3.42,3.08)
        jaws(1.96,-.35,3.51,1.84,2.49,1.61,10,1.73,a,b)
        for _,s in sides do
            horn("Sabre fang",bone,V(5.21,-2.36,s*1.07),V(6.32,-.87,s*1.64),V(4.59,.93,s*1.17),.38,-5)
        end
        fluke(-4.37,-.12,1.95,1.92,1.86)
        dorsal(1.19,1.34,3.46,1.47,9,"903F4B")
        lateral(-.64,-.48,1,2.21,1.41)
        for _,s in sides do
            eye(V(2.39,1.21,1.46*s),.92,s,nil,c,nil,true)
            for j=0,5 do
                local x=1.19-j*.51
                arc("Open gill",j%2==1 and red or b,V(x,.91,s*1.24),V(x-.69,.09,s*1.79),V(x,-.84,1.22*s),.27,4)
            end
        end
    elseif id==17 or id==20 then
        local single=id==20
        o("Orb",single and b or a,0,0,0,4.85,5.07,5.07)
        if single then
            o("Iris",c,2.17,0,0,1.06,3.18,3.18,0,0,0,-4)
            o("Pupil",ink,2.58,0,0,.68,1.82,1.82,0,0,0,-4)
            o("Glint","F6FFFF",2.94,.49,-.47,.16,.34,.34,0,0,0,-4)
        end
        for i=0,11 do
            local q=i*pi/6
            local function point(x,r,t) return V(x,r*cos(q+t),r*sin(q+t)) end
            if single then
                local root=point(1.89,1.62,0)
                local fork=point(1.39,2.1,.07)
                bar("Vein",a,root,fork,.092)
                bar("Vein",a,fork,point(.6,2.46,0),.09)
                bar("Vein",a,fork,point(.92,2.27,.22),.057)
                coil("Optic nerve",a,point(.19,2,0),point(-.31,4,.58),point(1.53,4.62,-.57),point(.1,5.65+.59*sin(i*3),.09),.68,i+1,8)
            else
                coil("Feelers",a,point(.21,1.99,0),point(-1.67,3.35,.35),point(1,3.47,-.46),point(.22,4.51+.86*sin(i*2.1),.18),.63,i+1,7)
            end
        end
        if not single then
            for i=1,28 do
                local x=1-2*(i-.5)/28
                local r=math.sqrt(1-x*x)
                local p=V(x,r*cos(i*2.4),r*sin(i*2.4))
                local rad=.74+.19*sin(i*4.18)
                orb("Lid",b,p*2.36,rad*2.02,rad*2.02,rad*2.02,-7)
                orb("Sclera","E2C9B4",p*2.72,rad*1.51,rad*1.51,rad*1.51,-4)
                orb("Pupil",ink,p*(2.72+rad*.51),rad*.83,rad*.83,rad*.83,-4)
                orb("Glint",bone,p*(2.72+rad*.88)+V(0,.13,0),.15,.15,.15,-4)
            end
        end
    elseif id==18 then
        -- Submersible fused with a crustacean. Pressure hull and rusty riveted bands.
        o("Hull",a,0,.26,0,10.24,4.09,4.21)
        for j=-2,2 do
            local r=2.11*math.sqrt(1-(j*.28)^2)
            T.part(m,"Band",V(.23,2*r,2*r),C(j*1.4,.26,0),b,"Metal",nil,true,"Cylinder")
        end
        T.part(m,"Conning tower",V(1.5,1.62,1.62),C(0,2.68,0)*R(0,0,90),a,"Metal",nil,true,"Cylinder")
        for j=-1,1 do
            bar("Aerial",b,V(j*.4,3,0),V(j*.4,3.91+.32*j,0),.18)
        end
        fin("Rudder",b,V(-3.71,.46,0),V(-5.77,.31,0),V(-5.26,2.18,0),.42)
        for _,s in sides do
            o("Sensor",ink,.59,.59,2.06*s,1.62,1.61,.78)
            o("Iris",c,.59,.59,2.29*s,1.11,1.11,.96)
            for j=0,2 do
                o("Porthole",ink,2.13+j*.79,.36,s*(1.96-j*.23),.49,.51,.25)
                o("Port light","F59451",2.13+j*.79,.36,s*(2.01-j*.23),.26,.31,.24)
            end
            local u=V(1.07,-.4,s*1.4)
            local k=V(.11,-1.23,s*3.62)
            local v=V(3.09,-1.84,3.73*s)
            bar("Arm",a,u,k,1.37,-6)
            bar("Piston",b,k,v,.83,-6)
            orb("Joint",b,k,1.49,1.48,1.48,-6)
            orb("Claw",a,v,1.94,1.65,1.43,-6)
            for _,j in sides do
                horn("Pincer",b,v+V(.34,.36*j,0),v+V(1.7,1.47*j,0),v+V(2.76,.28*j,0),.81,-6)
            end
            for j=1,4 do orb("Rivet",b,V(-j*.49,.24,(2.1-.024*j*j)*s),.19,.19,.19) end
        end
    elseif id==19 then
        o("Body",a,-.67,0,0,4.07,5.34,4.18,-27)
        o("Crown",b,.88,1.14,0,3.76,3.14,3.8)
        h.maw(V(2.16,.26,0),1.64,19)
        for _,s in sides do
            eye(V(2.27,1.97,s*1.04),.56,s,true)
            for j=1,4 do
                local p=V(-.76+.24*j,1.82,s*(2.41-.39*j))
                local q=p+V(-.81,1.27+.41*j,s*(2.21-.35*j))
                horn("Antler",b,p,q-V(.11,.93,0),q,.72)
                horn("Branch",b,p:Lerp(q,.49),q+V(.36,-1.29,s),q+V(.53,-.24,s*1.17),.39)
                bar("Breastplate",b,V(.03,-.47*j,s*1.52),V(1.43,-.47*j-.37,.53*s),.39)
            end
            local elbow=V(-.34,.81,4.01*s)
            local claw=V(1.67,-2.51,s*5.21)
            bar("Upper limb",a,V(0,1,s),elbow,1.15,-2)
            bar("Forelimb",b,elbow,claw,.96,-2)
            for j=0,3 do
                local p=elbow:Lerp(claw,j/4)
                horn("Coral",b,p,p+V(-.2,.47,s*.93),p+V(-.73,1.42,s*1.16),.47,-2)
                horn("Talon",bone,claw,claw+V(.96,-.48,j*.34*s),claw+V(.98,-1.36,j*.39*s),.37,-2)
            end
        end
    elseif id==21 then
        local pts,widths={},{}
        for j=0,15 do
            local x=2.69-.79*j
            local y=.54+1.36*sin(1.13-j*.39)
            table.insert(pts,V(x,y,.91*sin(j*.51)))
            table.insert(widths,1.64-.091*j)
        end
        h.spine(pts,widths,a)
        for j,p in pts do
            local r=widths[j]
            fin("Ridge",b,p+V(.61,r*.32,0),p-V(.61,-.29*r,0),p+V(-1.79,2.13*r,0),.36,j)
            for _,s in sides do
                orb("Pulse",c,p+V(0,.06,r*.94*s),.36*r,.76*r,.27*r,j,-29)
                bar("Rib",b,p+V(.36,.48*r,r*.84*s),p+V(-.14,-.66*r,.78*r*s),.146,j)
            end
        end
        o("Skull",a,3.38,1.74,0,5.36,3.62,3.76,-12)
        jaws(3.46,1.54,4.79,.83,2.67,1.71,9,1.27,a,b)
        for _,s in sides do
            eye(V(4.76,2.41,s*1.44),.71,s,nil,c,nil,true)
            horn("Horn",b,V(3.71,2.64,s),V(2.41,4.48,1.64*s),V(1.32,4.79,2.26*s),.79)
            horn("Whisker",b,V(6.87,2.07,s*1.33),V(4.69,-.9,s*3.81),V(1.47,.39,3.67*s),.29,-2)
            sail("Fin",b,V(2.31,1.4,1.36*s),V(1.04,1.84,1.19*s),V(-.59,-1.37,3.06*s),-2,.39)
        end
    elseif id==22 then
        for i=0,12 do
            local r=2.81-.151*i
            local p=V(2.51-.89*i,1.54*sin(.45*i+.15),1.71*cos(i*.38))
            orb("Ring",a,p,r*1.38,r*2,r*2,i+1)
            orb("Band",b,p+V(.24,.08,0),r*1.21,r*2,r*2.03,i+1)
            for _,s in sides do
                local u=p+V(.31,-.39*r,r*.9*s)
                horn("Hook",b,u,u+V(-.37,-.89,.54*s),u+V(-1,-.81,.42*s),.37,i+1)
            end
        end
        local mouth=V(4.12,.41,1.71)
        h.maw(mouth,2.66,23)
        for j=0,12 do
            local q=j*pi/6.5
            local u=mouth+V(0,2.65*cos(q),2.65*sin(q))
            horn("Grasper",bone,u,u+V(1.43,0,0),mouth+V(1.57,1.84*cos(q),1.84*sin(q)),.42,-7)
        end
    elseif id==23 then
        for i=0,12 do
            local q=i*2.4
            local r=1.33+.61*cos(i*.71)
            local p=V(cos(q)*1.41,1.89-.32*i,sin(q)*1.87)
            orb("Lobe",i%2==0 and a or b,p,r*2.07,r*2.21,r*2,i+1)
            if i%2==0 then eye(p+V(r*.93,.04,0),r*.47,1,true,c,i+1) end
        end
        h.maw(V(3.09,.41,.37),1.29,14)
        for _,s in sides do
            for j=1,5 do
                local tip=V(-2.7+j*1.21,-2.76+sin(j*.87),s*(4.84+.71*sin(j*3.53)))
                coil("Pseudopod",j%2==0 and a or b,V(0,-.6,.91*s),V(0,-.99,3.71*s),tip+V(1,1.76,0),tip,1.34,j,7)
            end
            local p=V(.63,.52,s*1.76)
            local k=V(0,3.01,s*3.38)
            local v=V(.71,2.01,s*5.22)
            bar("Arm",b,p,k,.81,-2)
            bar("Arm",b,k,v,.69,-2)
            for j=-1,1 do horn("Digit",a,v,v+V(1.33,.11,j*.67),v+V(1.26,-1.73,j*.92),.39,-2) end
        end
    elseif id==24 then
        o("Body",a,-.06,.33,0,9.44,3.44,3.04,4)
        o("Peduncle",a,-3.33,0,0,4.61,1.64,1.67,6)
        o("Belly",b,.46,-.45,0,7.64,2.22,2.91,7)
        o("Snout",a,3.11,.61,0,5.04,1.91,2.71,2)
        jaws(2.21,.11,2.83,.4,1.61,1.12,8,.7,a,b)
        h.tail(-5.06,.13,1.59,1.36,.73)
        sail("Fin",a,V(.14,1.59,0),V(-2.52,1.31,0),V(-1.93,4.47,0),nil,.51)
        lateral(1.04,-.19,1.23,3.31,1.84)
        for _,s in sides do
            eye(V(3.32,.89,s*1.22),.34,s,nil,c,nil,true)
            for i=0,3 do
                bar("Scar",i==2 and red or ink,V(1.21-.43*i,1.39,1.23*s),V(.57-.45*i,-.07,1.56*s),.18)
            end
        end
    elseif id==25 then
        -- The crown is grown into the skull. The feelers part as the mouth opens.
        o("Mantle",a,-1.37,.33,0,6.7,4.62,5.03,-6)
        o("Mask","504047",1.09,.61,0,4.44,3.91,4.91,-16)
        jaws(1.83,-.24,2.95,1.61,2.83,2.16,8,1.31,a,"766458")
        for _,s in sides do
            eye(V(3.38,1.64,s*1.79),.82,s,nil,c,nil,true)
            horn("Brow",b,V(3.99,1.88,s*1.41),V(2.54,2.64,2.29*s),V(.22,2.28,2.73*s),.56)
            horn("Great horn",b,V(1.31,1.96,s*1.17),V(-.84,2.84,6.36*s),V(1.53,5.94,4.02*s),1.29)
            horn("Cheek horn",b,V(2.1,.17,2.31*s),V(.41,.63,4.84*s),V(-.96,2.74,4.58*s),.76)
            horn("Crest","FEE7AC",V(3.07,1.73,.16*s),V(2.91,3.48,.22*s),V(3.46,5.79,.36*s),.62)
            for j=1,3 do
                local k=.72*j
                fin("Diadem",j==1 and "F6DA91" or b,V(3.53-k,1.76,k*s),V(1.76-k,1.81,k*s),V(2.81-1.06*k,5.81-.49*j,(k+.43)*s),.54)
            end
            for i=1,4 do
                local p=V(2.76,-.31,1.99*s)
                local tip=V(-3.32+1.61*i,-2.52+1.32*sin(i*1.66),s*(5.79-i*.62))
                coil("Tendril",i%2==0 and "764A4A" or a,p,p+V(3.21,-2.12,1.54*s),tip+V(1,-1.21,1.26*s),tip,.77,i+(s+1)*2,8)
            end
            for j=1,5 do
                local x=1.31-j*1.04
                orb("Scale",j%2==0 and a or "574F50",V(x,.19,2.02*s),1.83,3.37,1.16,nil,26)
                fin("Dorsal spur",b,V(x+.63,2,.97*s),V(x-.66,1.38,s),V(x-1.84,4.57-.31*j,1.42*s),.47)
            end
            horn("Canine",bone,V(4.05,1.28,s*1.73),V(5.43,.54,s*2.02),V(4.39,-1.49,s*1.78),.57)
        end
    end
    if id>25 then require("./Horrors")(m,d,h) end
    require("./Hide")(m,d)
    -- Fit in tank space after posing so a broad kraken and a tall siren can both
    -- use the full window. All parts stay editable with their individual pivots.
    local rest=R(d.tilt,d.turn,0)
    local low,high=V(1e4,1e4,1e4),V(-1e4,-1e4,-1e4)
    for _,p in m:GetChildren() do
        if p==m.PrimaryPart then continue end
        local cf=rest*p.CFrame
        local x,y,z=cf.XVector*p.Size.X*.5,cf.YVector*p.Size.Y*.5,cf.ZVector*p.Size.Z*.5
        local function ext(k)
            if p.Shape.Name=="Wedge" then return math.abs(x[k])+math.abs(y[k])+math.abs(z[k]) end
            return math.sqrt(x[k]^2+y[k]^2+z[k]^2)
        end
        local half=V(ext("X"),ext("Y"),ext("Z"))
        low=low:Min(cf.Position-half)
        high=high:Max(cf.Position+half)
        if id==14 then
            if p.Name=="Wake" then p.Transparency=.32 elseif p.Name=="Arm" or p.Name=="Body" then p.Transparency=.18 end
        elseif id==4 and p.Name=="Medusa" then p.Transparency=.32 end
        if p.Name=="Iris" or p.Name=="Lure" or p.Name=="Pulse" or p.Name=="Glint" then
            p.Material=T.r.Enum.Material.Neon
        elseif p.Name=="Helmet" or p.Name=="Gorget" or id==18 and p.Name~="Sensor" then
            p.Material=T.r.Enum.Material.Metal
        elseif p.Name=="Scute" or p.Name=="Scale" or p.Name=="Plating" or p.Name=="Tergite" or p.Name=="Shell" then
            p.Material=T.r.Enum.Material.Slate
        elseif p.Name=="Cranium" or p.Name=="Joint" and id==2 or p.Name=="Diadem" or p.Name=="Great horn" then
            p.Material=T.r.Enum.Material.Marble
        end
    end
    local mid=rest:Inverse()*(low+high)*.5
    local bounds=high-low
    local scale=math.min(8.96/bounds.X,5.43/bounds.Y,6.9/bounds.Z)
    for _,p in m:GetChildren() do
        if p==m.PrimaryPart then continue end
        p.Size*=scale
        p.CFrame=p.CFrame+(scale-1)*p.CFrame.Position-mid*scale
    end
    m:SetAttribute("Species",id)
    m:SetAttribute("Hinge",((h.hinge or V(1,0,0))-mid)*scale)
    m:SetAttribute("Bite",((h.mouth or V(2.1,0,0))-mid)*scale)
    return m
end
