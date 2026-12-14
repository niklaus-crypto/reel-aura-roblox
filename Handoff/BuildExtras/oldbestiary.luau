-- Each numbered entry defines one species, including its own body plan and motion groups.
local T=require("./Tools")
local anatomy=require("./Anatomy")
local V,C,R=T.V,T.C,T.rot
local pi,sin,cos=math.pi,math.sin,math.cos
local ink,bone,red="0A0920","FFF4CA","DD2655"
local sides={-1,1}
return function(parent,d)
    local m=T.new("Model",parent,d.name)
    m.PrimaryPart=T.part(m,"Pivot",V(.2,.2,.2),C(),ink,nil,1,true)
    local id=d.id
    local a,b,c=unpack(d.palette)
    local h=anatomy(m,d)
    local o,orb,fin,sail,bar,arc,horn,eye=h.o,h.orb,h.fin,h.sail,h.bar,h.arc,h.horn,h.eye
    if id==1 then
        -- Armoured porcupine fish. A hinged beak sits forward of the round air sac.
        o("Air sac",a,-.49,.01,0,5.41,4.36,4.07)
        o("Belly shield",b,-.11,-.89,0,4.94,2.96,3.93)
        o("Skull",a,1.05,.51,0,3.43,2.78,3.48)
        h.bite(.5,-.49,2.6,1.76,1.56,5,a,.83)
        h.tail(-2.89,-.1,1.06,1.41,1.1)
        for _,s in sides do
            eye(V(1.55,.76,1.47*s),1.21,s)
            for k=0,2 do
                local x=-1.77+k*.99
                local y=1.53+.36*sin(k*1.8)
                sail("Quill",b,V(x-.65,y,.73*s),V(x+.62,y,.71*s),V(x-1.13,y+1.21,1.18*s),nil,.39)
                sail("Cheek spine",b,V(x,.58,1.72*s),V(x,-.26,1.8*s),V(x-1.21,.39,2.58*s),-2)
                o("Armour pore",ink,x,-.41,1.98*s,.31,.49,.19,-14)
            end
            sail("Swim paddle",a,V(-.45,-.12,1.52*s),V(-1.6,-.53,1.4*s),V(-2.88,-1.6,2.46*s),-2)
        end
    elseif id==2 then
        -- Fiddler crab with a single enormous crushing claw and one slender hook.
        o("Carapace",a,0,0,0,4.2,2.94,5.22)
        o("Apron",b,.65,-.52,0,3.45,1.74,4.82)
        o("Mouth",ink,2.12,-.34,0,.43,1.03,2.16)
        for _,s in sides do
            bar("Stalk",a,V(1.02,.28,s*.7),V(1.7,1.79,s*1.28),.68)
            eye(V(1.75,1.69,1.23*s),1.13,s,true)
            horn("Mandible",bone,V(2.2,-.69,s*.86),V(2.75,.06,s*.73),V(2.54,-.35,s*.2),.49,-5)
            for j=1,3 do
                local p=V(2-j*1.11,-.2-j*.21,s*(3.36+.59*j))
                bar("Merus",a,V(.23,-.52,s*1.75),p,.65,j)
                orb("Joint",b,p,.78,.86,.75,j)
                fin("Walking leg",a,p+V(0,.06,.42),p-V(0,0,.42),p+V(.67,-2.25,.67*s),.62,j)
            end
            local scale=s==1 and 1.22 or .71
            local base=V(2.15,s*.46,s*(3.71+scale*.39))
            local function at(x,y,z) return base+V(x,y,z*s)*scale end
            bar("Elbow",ink,V(.31,-.72,s*1.56),base,.98,-2)
            orb("Crusher",a,base,2.71*scale,2.37*scale,2.41*scale,-2)
            horn("Hook",b,at(0,0,.64),at(0,3.42,1.64),at(.5,3.14,-.76),1.28*scale,-2)
            sail("Pincer",a,at(.16,-.41,-1.03),at(.16,.38,.41),at(.25,2.06,-1.54),-6,1.2*scale)
            for i=1,3 do
                orb("Grip",bone,at(.34,.14+.58*i,.37),.54*scale,.5*scale,.64*scale,-2)
            end
        end
    elseif id==3 then
        -- A split delta with swept edges and paired cephalic horns.
        o("Mantle",a,.43,0,0,4.89,1.8,3.9)
        o("Ventral disc",b,.9,-.36,0,4.2,.97,3.9)
        for _,s in sides do
            local nose,tip,heel,knee=V(2.12,.19,s),V(1.35,1.22,6.2*s),V(-2.36,0,.38*s),V(-1.7,.59,3.3*s)
            fin("Delta",a,nose,knee,heel,.45,-2)
            fin("Point",a,nose,knee,tip,.36,-2)
            fin("Luminous ridge",b,nose,tip,V(1.3,.71,s*3.11),.47,-2)
            fin("Spur",b,knee,V(-.61,.29,1.7*s),V(-3.7,.67,3.39*s),.32,-2)
            horn("Horn",b,V(1.67,0,1.23*s),V(4.96,-.32,2.47*s),V(3.25,1.57,1.09*s),.83)
            eye(V(1.99,.56,1*s),.93,s,true)
            for j=1,3 do bar("Barb",c,V(.51-j*.43,.63,1.76*s),V(1.3-j*.44,1.01,(3.91-.34*j)*s),.126,-2) end
        end
        o("Maw",ink,2.66,-.11,0,.55,.51,1.58)
        for j=-2,2 do o("Barb",bone,2.88,-.12,j*.28,.21,.34,.14) end
        arc("Whip",a,V(-1,0,0),V(-5.12,.07,0),V(-5.46,2.39,0),.6,7,-1)
        fin("Harpoon",b,V(-5.39,1.73,-.42),V(-5.39,1.73,.42),V(-5.55,3.17,0),.27,-1)
    elseif id==4 then
        -- Long toothed rostrum and a sleek double dorsal.
        o("Shark",a,-1.1,.07,0,7.5,2.15,2.44)
        o("White line",b,-.9,-.6,0,6.45,1.02,2.32)
        o("Rostrum",a,3.72,.21,0,5.89,.61,1.27)
        h.tail(-4.39,0,1.42,1.22,.83)
        sail("Dorsal",a,V(.1,.74,0),V(-2.17,.68,0),V(-1.79,3,0),nil,.59)
        sail("Second fin",a,V(-2.56,.54,0),V(-3.98,.4,0),V(-3.9,1.57,0),nil,.37)
        h.bite(.34,-.39,2.21,.91,.89,5,b)
        h.gills(-.4,.06,1.2,.91)
        for _,s in sides do
            eye(V(1.37,.44,.92*s),.88,s)
            sail("Scimitar",a,V(.22,0,s),V(-2.33,-.17,s),V(-2.7,-1.24,s*3.73),-2)
            for j=0,7 do
                local x=2.27+.535*j
                fin("Saw tooth",bone,V(x-.23,.21,.25*s),V(x+.21,.21,.29*s),V(x+.27,.21,(1.39-.086*j)*s),.18)
            end
        end
    elseif id==5 then
        -- A king cobra rises from a looped tail. Sun markings follow the hood ribs.
        local spine={}
        local widths={}
        for j=0,14 do
            local q=j*.392
            table.insert(spine,V(-1.2-2.71*sin(q),-2.65+.61*cos(q),2.2*cos(q)))
            table.insert(widths,.96-.048*j)
        end
        h.spine(spine,widths,a)
        arc("Neck",a,V(-1,-2.26,1.94),V(-1.86,.86,-.49),V(.75,1.84,0),2.07,7,nil,.96)
        for i=0,5 do o("Scute",b,.33-i*.12,.74-i*.45,.48+i*i*.033,1.17,.53,1.64) end
        for _,s in sides do
            local last=V(0,-1,.43*s)
            for i=0,7 do
                local q=(i-3.63)*.426
                local p=V(-1.54-.99*cos(q),1.07+2.95*sin(q),s*(.7+2.81*cos(q)))
                fin("Hood",i%2==1 and b or a,V(-.32,1,0),last,p,.36,-2)
                bar("Sunrim",c,last,p,.19,-2)
                last=p
            end
            orb("False eye",ink,V(-1.92,1.66,s*2.68),.55,1.71,1.19,-2)
            orb("Ember",c,V(-1.7,1.7,s*2.75),.34,1.2,.5,-2)
        end
        o("Crown",a,1,1.96,0,3.73,2.49,3.21)
        h.bite(1.2,1.29,2.43,1.57,1.39,4,b,1.26)
        for _,s in sides do
            eye(V(1.82,2.41,1.3*s),1.02,s)
            horn("Temple horn",b,V(1,2.74,s),V(0,3.13,s*1.32),V(-.81,4.42,s*1.89),.62)
        end
    elseif id==6 then
        -- Stinging jelly. A single frontal eye sits beneath the translucent-looking bell.
        o("Bell",a,-.11,1,0,5.42,4.14,5.44)
        o("Brow band",b,0,.34,0,5.89,1.04,5.89)
        o("Underside",ink,0,.01,0,5.78,.71,5.78)
        for j=0,9 do
            local q=2*pi*j/10
            local function pt(r,y,k) return V(r*cos(q+(k or 0)),y,r*sin(q+(k or 0))) end
            bar("Rib",b,pt(.41,2.96),pt(1.86,2.51),.22)
            bar("Rib",b,pt(1.86,2.51),pt(2.66,.64),.24)
            orb("Nodule",c,pt(2.79,.14),.41,.53,.41,j+1)
            local bend=pt(2.01,-2.27+.49*sin(j*1.6),.46)
            arc("Cord",j%2==1 and b or a,pt(2.44,.18),pt(1.16,-1.24),bend,.52,4,j+1,.57)
            arc("Stinger",c,bend,pt(3,-3.04,.6),pt(2.78,-3.92+sin(q*3),1.1),.22,4,j+1)
        end
        o("Socket",ink,2,1.4,-1.41,1.64,1.97,2.02)
        o("Iris",c,2.31,1.4,-1.62,1.49,1.51,1.64)
        o("Slit",ink,2.93,1.4,-2.05,.39,1.46,.44)
        for _,s in sides do horn("Tusk",bone,V(1.48,.17,s*.84),V(2.2,-1.07,s*.89),V(1.31,-1.54,s*.11),.64,-5) end
    elseif id==7 then
        o("Crocodile",a,-1.1,-.27,0,6.14,2.33,3.07,6)
        o("Head",a,.84,.1,0,3.45,2.66,3.18)
        h.bite(.62,-.53,4.98,1.68,1.25,8,b,.96)
        o("Nose",a,5.02,.3,0,1.42,.92,1.92)
        for _,s in sides do
            eye(V(1.45,.91,1.15*s),.92,s)
            o("Nostril",ink,5.31,.55,s*.54,.49,.32,.35)
            for i=0,5 do
                local x=.34-i*.79
                sail("Back scale",a,V(x-.84,.72,s*.68),V(x+.25,.74,s*.68),V(x-.7,1.87-i*.18,s*.82))
            end
            for _,x in {0,-2.67} do
                local p=V(x-.74,-1.12,s*2.57)
                bar("Thigh",b,V(x,-.48,s*.9),p,.89,-2)
                bar("Foot",a,p,p+V(.56,-.68,.36*s),.57,-2)
                for j=1,3 do
                    horn("Talon",bone,p+V(.29,-.56,.11*s*j),p+V(.93,-.64,.32*s*j),p+V(1.26,-1,.32*s*j),.24,-2)
                end
            end
        end
        arc("Scaly tail",a,V(-2.87,-.43,0),V(-5.69,-.62,.48),V(-6.11,1.19,1.21),1.61,7,-1,.21)
    elseif id==8 then
        -- A mantis shrimp. The tail curls under its shell and the folded arms spring open.
        for i=0,8 do
            local t=i*.38
            local p=V(-.41-2.72*sin(t),.13+1.96*cos(t),0)
            local r=1.23-i*.065
            orb("Abdominal plate",a,p,1.82*r,1.84*r,2.41*r,i+1)
            orb("Enamel",b,p+V(-.29*sin(t),.54*cos(t),0),1.44*r,1.02*r,2.42*r,i+1,18*i)
        end
        o("Helmet",a,.96,1.51,0,2.86,2.51,2.79)
        for _,s in sides do
            bar("Eyestalk",b,V(1.36,1.54,.37*s),V(2.08,2.96,s*1.2),.48)
            eye(V(2.09,2.89,s*1.26),1.04,s)
            arc("Antenna",c,V(1.87,1.76,s),V(3.3,4.37,1.56*s),V(4.36,3.65,1.78*s),.19,6,-8)
            local p=V(2.76,-1.12,s*1.56)
            bar("Forearm",b,V(1,.84,.77*s),p,1,-6)
            orb("Elbow",c,p,1.14,1.28,1.04,-6)
            horn("Reaping hook",b,p,V(5.18,1.68,s*1.69),V(3.16,2.37,s*1.53),.96,-6)
            for i=1,3 do
                fin("Notch",c,V(3.57,.71*i-.63,s*1.62),V(3.63,.7*i-1.13,s*1.62),V(2.91,.71*i-.41,s*1.62),.25,-6)
                sail("Tail fan",a,V(-.64,-1.81,0),V(-.93,-1.66,.7*s),V(.17+i*.41,-2.66+i*.26,s*(1.72-.3*i)),9)
            end
        end
        h.bite(1.18,.9,1.45,1.1,1.15,3,c)
    elseif id==9 then
        -- Lionfish. A ribbed sail and long pectoral fans conceal a wide set of jaws.
        o("Flank",a,-.4,-.26,0,6.08,3.2,2.21)
        o("Gorget",b,1.18,.04,0,3.31,3.54,3.11)
        h.tail(-3.34,-.26,1.24,1.38,1.04)
        h.bite(1.39,-.68,2.11,1.63,1.4,5,a)
        for j=0,6 do
            local x=1-j*.65
            local t=V(x-1.69,3.87-.082*j*j,0)
            fin("Sail",j%2==1 and b or a,V(x+.81,.47,0),V(x-.65,.36,0),t,.19)
            bar("Spine",c,V(x,.72,0),t,.112)
        end
        for _,s in sides do
            eye(V(1.96,.78,s*1.13),1.06,s)
            horn("Frontal plume",a,V(1.63,1.28,s),V(1.81,2.45,s*1.59),V(2.65,2.68,s*1.31),.39)
            for i=1,6 do
                local v=V(-3.56+.107*i*i,1.93-.79*i,s*(2.7+.83*sin(i*.5)))
                local u=V(1.06,-.12,s*1.22)
                fin("Ray fan",i%2==1 and a or b,u,u+V(-1.72,.49-i*.16,-.41*s),v,.19,-2)
                bar("Fin ray",c,u,v,.124,-2)
            end
        end
    elseif id==10 then
        -- Independent necks and three articulated dragon skulls at different heights.
        o("Furnace",a,-1.27,-1.55,0,4.6,2.71,4)
        arc("Tail",a,V(-1.91,-1.63,0),V(-5.51,-2.44,0),V(-5.25,.21,0),1.67,6,-1)
        for j=-1,1 do
            local p=V(1.56-.79*j,2.43-1.9*j*j-.33*j,j*3.37)
            local g=2+3*(j+1)
            local neck=V(-1.19,-1.43,j)
            local bend=V(-2.48,2.72-j*j,j*3.82)
            arc("Neck",a,neck,bend,p,1.29,7,g,.77)
            arc("Throat",b,neck+V(.58,-.11,0),bend+V(.16,-.54,0),p+V(0,-.44,0),.52,6,g,.68)
            orb("Dragon skull",b,p,2.48,1.81,1.95,g)
            orb("Snout",a,p+V(1.11,.08,0),2.41,.77,1.52,g)
            orb("Mouth",ink,p+V(1.07,-.39,0),2.17,.95,1.46,g)
            orb("Jaw",b,p+V(.99,-.82,0),2.19,.34,1.27,g,-11)
            for _,s in sides do
                local z=.72*s
                orb("Socket",ink,p+V(.58,.34,z),1.03,.67,.49,g,-19)
                orb("Iris",c,p+V(.65,.34,z*1.15),.71,.33,.43,g,-19)
                fin("Horn",c,p+V(.26,.51,z),p+V(-.76,0,z),p+V(-1.41,1.57,1.35*z),.4,g)
                for k=1,3 do
                    local u=p+V(.17+k*.52,-.06,z)
                    fin("Fang",bone,u-V(.15,0,0),u+V(.15,0,0),u+V(-.09,k==3 and -.77 or -.49,0),.19,g)
                end
            end
        end
    elseif id==11 then
        -- A single pressure-sensitive eye grows in the whorl of a huge nautilus.
        o("Conch",a,-.47,.28,0,5.44,5.23,3.36)
        for _,s in sides do
            for i=0,18 do
                local t=i*.36
                local r=2.79-i*.091
                local function pt(q,r0) return V(-.48+r0*cos(q),.23+r0*sin(q),s*(.79+.059*i)) end
                bar("Shell whorl",i%3==1 and c or b,pt(t,r),pt(t+.36,r-.091),.52,-7)
            end
            local p=V(-.46,.24,s*1.84)
            orb("Iris",c,p,2.33,2.23,.82,-4)
            orb("Void",ink,p+V(.03,0,.25*s),1.16,2.11,.66,-4)
            orb("Flash",bone,p+V(.41,.46,.58*s),.31,.44,.15,-4)
            for i=1,4 do
                local bend=V(2+.91*i,-3.36+i*.95,s*1.68)
                local tip=V(3+.51*i,-3.26+i*1.31,s*.77)
                arc("Tentacle",i%2==0 and b or a,V(1.12,-.97,.86*s),bend,tip,.62,6,i)
            end
            horn("Beak",bone,V(1.91,-.11,s*.45),V(3.62,-.56,s*.5),V(2.76,-1.83,s*.52),.87,-5)
        end
    elseif id==12 then
        -- The vampire squid's arms form an opening cloak with a serrated silhouette.
        o("Mantle",a,-.31,.69,0,3.43,4.22,3.71,-14)
        for _,s in sides do
            horn("Ear fin",b,V(-.4,2,s),V(-1.16,4,2.11*s),V(-2.76,3.71,s*2.36),1,-2)
            eye(V(1.08,1.3,s*.78),1.25,s,true)
        end
        o("Throat",ink,1.21,.09,0,.97,1.45,1.38)
        for j=0,8 do
            local q=j*pi/4
            local function pt(r,dt) return V(2.37+.8*sin(q),.1+r*sin(q+dt),1.22*r*cos(q+dt)) end
            if j<8 then
                local u=V(.53,.17,0)
                local g=j+1
                local tip=pt(4.04,0)
                local web=pt(2.81,pi/8)
                fin("Velvet web",j%2==0 and a or b,u,tip,web,.23,g)
                fin("Fold",a,u,web,pt(4.04,pi/4),.23,g)
                bar("Vein",c,u,tip,.19,g)
                horn("Hook",bone,tip,tip+V(.78,0,0),pt(3.47,.23)+V(1,0,0),.31,g)
            end
        end
        h.bite(1.16,-.14,1.22,1.04,1.03,4,b)
    elseif id==13 then
        -- Wide hammerhead with a recessed central mouth and eyes at the tips.
        o("Shark",a,-.7,-.03,0,7.85,2.61,2.64)
        o("Belly",b,-.39,-.81,0,6.64,1.38,2.31)
        h.tail(-4.18,-.09,1.49,1.01,.69)
        sail("Sickle dorsal",b,V(.85,.77,0),V(-1.44,.84,0),V(-2.01,3.78,0),nil,.58)
        h.gills(.41,.11,1.31,.91)
        h.bite(1.2,-.69,2.35,1.15,1.34,5,b)
        for _,s in sides do
            bar("Hammer",b,V(1.83,.21,0),V(2.51,.49,s*3.67),1.47)
            o("Wing case",a,2.73,.58,s*3.63,2.44,1.81,1.69,0,s*12)
            eye(V(3.42,.61,s*3.89),1.13,s,true)
            fin("Flipper",b,V(.62,-.23,s),V(-.89,-.36,s),V(-2.53,-1.91,3.39*s),.31,-2)
            for i=1,3 do o("Line",c,2.64,.24,s*(.72*i),.42,.37,.21) end
        end
    elseif id==14 then
        -- Spider crab, all eight stilt legs, ivory death mask and tucked fangs.
        o("Abdomen",a,-1.48,.97,0,4.22,3.57,4.17)
        o("Skull",b,1.13,1,0,2.73,3.06,3.56)
        o("Maxilla",b,1.74,-.12,0,1.63,1.59,2.11)
        o("Nose",ink,2.54,.14,0,.32,.68,.48)
        for _,s in sides do
            o("Eye pit",ink,2.17,1.19,s*.86,.98,1.53,1.24,0,0,24*s)
            o("Iris",c,2.63,1.22,s*.84,.46,.76,.47)
            horn("Fang",bone,V(2.14,-.47,s*.87),V(3.17,-1.04,s*.9),V(2.68,-2.11,s*.21),.67,-5)
            for j=0,3 do
                local g=j+1
                local joint=V(j*1.34-2.14,3.43-.52*j,s*(3.46+.63*j))
                local foot=V(j*1.44-2.23,-3.16-.32*sin(j),s*(6.11-.44*j))
                bar("Femur",a,V(0,.1,1.1*s),joint,.64,g)
                orb("Knee",b,joint,.68,.79,.71,g)
                fin("Stilt",a,joint+V(0,.24,s*.48),joint-V(0,.19,s*.37),foot,.58,g)
                bar("Stripe",c,joint:Lerp(foot,.12),joint:Lerp(foot,.2),.74,g)
            end
        end
    elseif id==15 then
        -- Spectral whale with an open rib cage, exposed spine and a horizontal fluke.
        o("Cranium",a,2.42,.31,0,4.88,4.03,3.74)
        o("Bone mask",b,3.04,.91,0,4.01,2.84,3.72,-9)
        h.bite(1.17,-.51,4.08,1.72,1.69,9,b)
        arc("Spine",a,V(1.52,1.45,0),V(-3.41,1.25,0),V(-5.08,-1.14,0),.79,7,-1,.58)
        for _,s in sides do
            eye(V(2.41,.83,1.76*s),1.29,s)
            for i=0,5 do
                local x=.84-.8*i
                local y=1.38-.054*i*i
                local r=1.78-.139*i
                local start=V(x,y,0)
                local mid=V(x-.21,y-.69*r,s*r)
                arc("Rib",b,start,V(x,y+.31,s*r),mid,.45,3,i+1,.91)
                horn("Rib tip",b,mid,V(x-.46,y-1.91*r,s*r),V(x-.67,y-2*r,s*.1),.41,i+1)
                orb("Spirit",c,V(x,y-r,0),.72,.79,.72,i+1)
            end
            sail("Fluke",a,V(-4.53,-.71,0),V(-5.78,-1.5,0),V(-6.64,.19,3.56*s),-1,.39)
            horn("Long flipper",a,V(1.92,-1.04,s*1.09),V(1.38,-2.73,s*2.79),V(-2.25,-2.87,s*3.79),.93,-2)
            arc("Whale song",c,V(4.48,-1.19,s),V(.71,-4.31,s*2.36),V(-2.73,-2.54,s*2.01),.19,8,-2)
        end
    elseif id==16 then
        -- Isopod with overlapping tergites and a shovel-shaped snout.
        for j=0,6 do
            local x=2.16-.88*j
            local y=1.13-.133*(j-3)^2
            local r=2.21-.123*(j-3)^2
            o("Tergite",a,x,y,0,1.98,r*1.54,r*2.21,13+5*j,0,0,j+1)
            o("Frost rim",b,x-.24,y+.22,0,1.57,r*1.57,r*2.28,24,0,0,j+1)
            for _,s in sides do
                local knee=V(x,-.41,s*(r+.95))
                bar("Leg",a,V(x,-.34,r*.57*s),knee,.52,j+1)
                fin("Foot",b,knee-V(.46,0,0),knee+V(.45,0,0),knee+V(.67,-1.51,s*.59),.43,j+1)
            end
        end
        o("Mask",a,2.53,-.01,0,2.96,2.41,3.78)
        for _,s in sides do
            eye(V(3.31,.05,1.34*s),1.15,s)
            horn("Chelicera",c,V(3.32,-.71,s),V(5.19,-.83,s*1.38),V(4.44,-1.43,.31*s),.71,-5)
            arc("Feelers",b,V(3.37,.61,s*.59),V(5.4,1.6,s*2.7),V(4.87,2.46,3.72*s),.29,7,-8)
            sail("Paddle",a,V(-3.3,0,s*.91),V(-3.01,-.12,0),V(-5.01,.36,s*1.94),-1)
        end
    elseif id==17 then
        -- Predatory narwhal. The helical tusk grows from the forehead.
        o("Orca",a,-1.53,0,0,7.8,3.91,3.35,4)
        o("Chin",b,-.76,-1,0,6.56,2.2,3.16,3)
        o("Melon",a,1.41,.57,0,4.12,2.98,3.41)
        h.bite(.75,-.69,3.03,1.64,1.43,5,b)
        sail("Tower fin",a,V(-1.28,1,0),V(-3.42,.99,0),V(-2.58,4.26,0),nil,.56)
        for _,s in sides do
            o("Saddle",b,.29,.81,s*1.49,1.93,.72,.37,-24)
            eye(V(2.29,.48,1.29*s),1.16,s)
            sail("Flipper",a,V(-.12,.08,1.33*s),V(-1.95,-.14,1.16*s),V(-2.76,-2.64,3.14*s),-2,.52)
            sail("Fluke",a,V(-4.51,.33,0),V(-6.17,-.43,0),V(-6.49,.63,3.77*s),-1,.44)
        end
        local base=V(2.18,1.16,0)
        local tip=V(7.32,3.21,0)
        for i=1,12 do
            local f=i/12
            local p=base:Lerp(tip,f)
            local width=1.23-1.11*f
            orb("Twisted tusk",i%2==0 and b or c,p,.88,width,width,nil,47)
        end
    elseif id==18 then
        -- Vertical hippocampus. Its hooked tail coils into an open spiral.
        o("Chest",a,0,.12,0,3.29,4.14,2.56,23)
        o("Belly",b,.86,-.11,0,1.84,3.21,2.36,24)
        local last=V(.23,-1.16,0)
        for i=0,18 do
            local q=.37*i
            local r=1.86-.089*i
            local p=V(-1.31+r*cos(q),-2.17-r*sin(q),.35*sin(q))
            bar("Curl",a,last,p,1.71-.08*i,i+1)
            orb("Ring",c,p,.43,.49,.42,i+1)
            last=p
        end
        arc("Arch",a,V(-.62,.11,0),V(-2.28,3.62,0),V(.56,3.59,0),2.11,7,nil,.75)
        o("Skull",a,.21,3.12,0,2.87,2.44,2.46)
        o("Snout",b,1.62,2.53,0,3.37,1.2,1.41,-25)
        h.bite(1.88,1.92,1.65,1.12,.73,3,a)
        for _,s in sides do
            eye(V(.88,3.32,.96*s),1.05,s)
            horn("Antler",c,V(.31,3.59,s*.63),V(-.12,5.6,1.51*s),V(-1.42,5.39,1.47*s),.64)
            for i=1,5 do
                local y=3.77-i*.95
                sail("Ghost sail",i%2==0 and c or b,V(-.88,y+.81,.53*s),V(-.87,y-1.39,.31*s),V(-3.12-.83*sin(i*.7),y+.92,1.59*s),-2)
            end
        end
    elseif id==19 then
        -- Deep-sea gulper. Lower jaw and translucent-coloured throat unfold together.
        o("Body",a,-1.4,.99,0,6.13,2.31,2.44,7)
        arc("Tail",a,V(-2.96,1,.1),V(-6.76,.48,-.46),V(-5.82,-2.86,-.31),1.27,8,-1,.12)
        o("Pulse",c,-5.82,-2.86,-.31,.66,.66,.66,0,0,0,-1)
        h.bite(-.23,.07,5.28,3.96,1.78,8,b,.63)
        o("Pouch",b,1.47,-1.82,0,5.94,2.72,3.81,-13,0,0,-5)
        for _,s in sides do
            eye(V(1.34,2.11,1.13*s),.88,s)
            for i=0,3 do
                local x=i*.69
                bar("Baleen",c,V(x,-1.56,s*1.69),V(x+.67,-2.94,s*1.15),.15,-5)
            end
            arc("Whip fin",b,V(-.21,1.45,.78*s),V(-1.24,3.92,2.61*s),V(-4.13,2.77,1.79*s),.54,7,-2)
        end
    elseif id==20 then
        -- A long-necked plesiosaur crowned with forked ice antlers.
        o("Torso",a,-1.07,-1.38,0,6.03,3.01,3.89)
        o("Belly",b,-1.01,-2.16,0,5.83,1.81,3.53)
        local spine={V(1,-1.28,0),V(1.72,-.08,0),V(1.32,1.31,0),V(1.12,2.51,0),V(2.05,3.22,0)}
        h.spine(spine,{1.28,1.16,1,.93,.95},a,"fixed")
        arc("Neck band",b,V(2.07,-1.19,0),V(2.71,1.21,0),V(2.16,3.01,0),.75,7)
        o("Brow",b,2.51,3.37,0,3.02,2.14,2.84)
        h.bite(2.42,2.87,2.31,1.56,1.24,4,a)
        arc("Tail",a,V(-2.92,-1.26,0),V(-5.54,-.48,.45),V(-5.94,1.71,.97),1.74,8,-1,.12)
        for _,s in sides do
            eye(V(2.97,3.73,s*1.22),1.03,s,true,"F13768")
            local start=V(1.93,3.85,.71*s)
            local endpt=V(-.83,5.41,3.01*s)
            horn("Crown",c,start,V(.77,4.48,2.28*s),endpt,.7)
            for j=1,3 do
                local p=start:Lerp(endpt,.239*j)
                horn("Branch",c,p,p+V(.5,.71,0),p+V(.39,1.59,0),.39)
            end
            for j=0,1 do
                local x=.72-j*3.16
                sail("Flipper",a,V(x+.86,-.78,1.22*s),V(x-1.18,-1.51,s),V(x-2.86,-2.83,4.31*s),-2,.61)
            end
            for j=1,3 do
                local x=-.39-j*.91
                fin("Glacier",b,V(x+.71,-.2,.71*s),V(x-.51,-.61,.63*s),V(x-.94,1.81-j*.45,1.12*s),.55,j)
            end
        end
    elseif id==21 then
        -- Black seadevil, enormous underslung jaw and bio-luminescent lure.
        o("Thorax",a,-1.25,.03,0,5.19,4.85,4.14)
        h.bite(-.02,-.57,3.94,3.71,2.01,7,b,.98)
        o("Cowl",a,.49,1.29,0,4.81,2.36,4.02)
        arc("Fishing spine",b,V(-.72,1.66,0),V(1.64,6.73,0),V(4,2.71,0),.36,10,-8,.44)
        o("Lure",c,4,2.71,0,1.12,1.32,1.13,0,0,0,-8)
        for _,s in sides do
            eye(V(1.76,1.86,1.52*s),1.31,s)
            for j=0,2 do
                sail("Filament",b,V(-1,.45,s),V(-2,-1.03,s),V(-4.83,-1.46+j*1.47,s*2.68),-2)
                arc("Barbel",c,V(1.34+j*.67,-2,.66*s),V(1+j*.47,-3.72,s*1.61),V(-.42+j*.61,-3.91,s*1.33),.16,5,-5)
            end
        end
        sail("Caudal",a,V(-3.24,-.17,0),V(-5.43,-1.1,0),V(-5.22,2.16,0),-1,.39)
    elseif id==22 then
        -- Eight curling arms with opposing suction rows. Two trail high, six below.
        o("Mantle",a,-.35,1.27,0,4.1,4.82,4.18,-25)
        o("Mask",b,1.01,.78,0,2.19,2.49,3.7)
        for _,s in sides do
            eye(V(1.92,1.14,s*.94),1.29,s,true)
            horn("Crown",a,V(-.38,2,s),V(-.63,4.62,2.58*s),V(1.1,4.5,2.74*s),.91)
            for j=1,4 do
                local g=j+(s+1)*2
                local base=V(j*.65-1.54,.14,s*1.21)
                local bend=V(j*1.2-2.74,-3.33+.42*j,s*(3.32+.41*sin(j)))
                local reach=V(j*1.73-4.58,j==1 and 1.89 or -3.77+j*.16,s*(5.81-j*.21))
                local tip=reach+V(.51,j==1 and .96 or 1.72,s*(-1.42))
                arc("Arm",a,base,V(base.X,-2.31,s*1.27),bend,1.24,4,g,.72)
                arc("Curl",b,bend,reach*2-(bend+tip)*.5,tip,.87,6,g,.17)
                for k=1,3 do
                    local p=base:Lerp(bend,.22*k)+V(.49,-.38,0)
                    orb("Sucker",c,p,.38,.41,.42,g)
                end
            end
        end
        horn("Beak",ink,V(1.85,.29,0),V(3.59,-.48,0),V(2.17,-1.75,0),1.31,-5)
    elseif id==23 then
        -- Armoured prehistoric fish. The cheek plates shear against two lower tusks.
        o("Body",a,-1.28,.1,0,6.07,3.81,3.24)
        o("Cuirass",b,1.14,.46,0,4.81,4.56,4.55,-8)
        o("Gape",ink,2.98,-.61,0,3.46,2.81,3.89)
        o("Helmet",a,2.4,1.04,0,4.61,2.01,3.97)
        o("Jaw",a,2.81,-1.72,0,3.83,1.16,3.68,-9,0,0,-5)
        h.hinge=V(1.33,-.6,0)
        h.mouth=V(4.54,-.41,0)
        h.tail(-4.12,.14,1.58,1.23,.91)
        for _,s in sides do
            eye(V(2.61,1.03,s*1.83),1.01,s)
            fin("Shear",bone,V(3.2,.48,s*1.78),V(4.5,.32,s*1.33),V(3.87,-1.04,s*1.76),.58)
            fin("Tusk",bone,V(2.37,-1.7,s*1.71),V(3.53,-1.72,1.68*s),V(2.68,-.1,s*2.13),.51,-5)
            for j=0,3 do
                local x=1.45-j*1.19
                o("Lamellar armour",j%2==0 and b or a,x,.56,0,1.5,4.33-.56*j,4.54-.42*j,-13)
                bar("Hot seam",c,V(x-.21,1.51-j*.25,s*(1.84-.13*j)),V(x-.93,.07,s*(2.19-.16*j)),.19)
            end
            sail("Fin",a,V(.91,-.47,1.24*s),V(-1.1,-.91,1.58*s),V(-2.87,-2.5,3.86*s),-2,.55)
        end
    elseif id==24 then
        -- Radial anatomy. Five curved arms grip around a nested circular maw.
        o("Star core",a,0,0,0,2.54,5.4,5.4)
        o("Oesophagus",ink,.91,0,0,1.46,4.47,4.47)
        local function radial(x,r,q) return V(x,r*cos(q),r*sin(q)) end
        for j=0,4 do
            local q=j*pi*.4
            local p=radial(0,1.41,q)
            local endpt=radial(.93,5.87,q+.28)
            local mid=radial(-1.41,4.66,q-.24)
            arc("Arm",b,p,mid,endpt,2.46,7,j+1,.19)
            arc("Ridge",c,p+V(.96,0,0),mid+V(.82,0,0),endpt,.54,6,j+1,.13)
            local pit=radial(.93,2.71,q)
            orb("Socket",ink,pit,.71,1.22,1.22,j+1)
            orb("Iris",c,pit+V(.28,0,0),.48,.74,.74,j+1)
            orb("Pupil",ink,pit+V(.4,0,0),.48,.38,.38,j+1)
        end
        for i=0,17 do
            local q=i*pi/9
            fin("Circular tooth",bone,radial(1.31,2.18,q-.128),radial(1.31,2.18,q+.128),radial(1.86,i%2==0 and 1.1 or .76,q+.16),.24,-7)
            bar("Gum",red,radial(1.29,2.13,q),radial(1.29,2.13,q+.36),.33,-7)
        end
        o("Core",c,1.54,0,0,.53,1.07,1.07,-4)
        o("Pupil",ink,1.77,0,0,.33,.85,.23)
    elseif id==25 then
        -- A looped abyssal dragon, crescent head crest, double jaw and dark eclipse disc.
        local pts,widths={},{}
        for i=0,18 do
            local q=-.28-i*.326
            table.insert(pts,V(-1.83+3.16*cos(q),-.44+2.79*sin(q),.53+1.23*cos(q*.7)))
            table.insert(widths,1.35-.059*i)
        end
        h.spine(pts,widths,a)
        for i,p in pts do
            local q=-.28-(i-1)*.326
            local axis=V(cos(q),sin(q),0)
            local tan=V(sin(q),-cos(q),0)
            local r=widths[i]
            for _,s in sides do
                orb("Luminous scale",b,p+V(0,0,r*s),.52*r,.86*r,.22*r,i,math.deg(q))
            end
            if i%2==0 then
                fin("Dorsal ruff",b,p+tan*.73,p-tan*.74,p+axis*r*1.71+tan*.89,.31,i)
            end
        end
        local center=V(-1.81,-.51,.18)
        orb("Eclipse",ink,center,3.27,3.27,.77)
        for j=0,19 do
            local function edge(i) return center+V(1.7*cos(i*pi/10),1.7*sin(i*pi/10),0) end
            bar("Corona",c,edge(j),edge(j+1),.25)
        end
        o("Nape",a,1.42,.51,1,2.63,4.51,2.64,18)
        o("Helmet",a,2.71,1.82,.16,4.41,3.2,4)
        h.bite(2.37,.87,3.93,2.63,1.81,6,b,.96)
        for _,s in sides do
            eye(V(3.38,2.57,1.78*s),1.42,s)
            horn("Crescent",b,V(2.57,2.67,s),V(-1.33,4.79,s*2.49),V(2.86,5.31,s*1.38),1.09)
            horn("Fang",bone,V(5.64,1.94,1.41*s),V(6.74,.27,s*1.71),V(5.16,-1.58,1.49*s),.73)
            for i=1,3 do
                fin("Temple",i==2 and c or b,V(2.74,2.62,1.37*s),V(2.02,.71,1.62*s),V(-1.56+i*.16,4.12-i*1.33,3.16*s),.38,-2)
            end
            arc("Whisker",c,V(5.66,1.94,s*1.29),V(3.58,.11,s*3.88),V(-.94,-2,s*3.01),.24,7,-8)
        end
    end
    -- Fit in tank space after posing so a broad ray and a tall hippocampus can both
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
        if p.Name=="Iris" or p.Name=="Lure" or p.Name=="Corona" or p.Name=="Pulse" then
            p.Material=T.r.Enum.Material.Neon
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
