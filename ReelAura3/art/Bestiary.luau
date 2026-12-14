local T=require("./Tools")
local sculpt=require("./Sculpt")
local V,C=T.V,T.C
local ink,shine,amber="101632","FFFDF3","FFCA47"
local sin,cos,pi=math.sin,math.cos,math.pi
return function(parent,d)
    local m=T.new("Model",parent,d.name)
    m.PrimaryPart=T.part(m,"Pivot",V(.2,.2,.2),C(),ink,nil,1,true)
    local a,b,c=unpack(d.palette)
    local w,k=d.water,d.kind
    local o,fin,stroke,arc=sculpt(m)
    local sides={-1,1}
    local function eyes(x,y,z,s,angry,iris)
        for _,j in sides do
            local function e(n,col,u,v,r,width,height,depth,angle)
                if k=="crab" then
                    o(n,col,x+r*s,y+v*s,j*(z+u*s),depth*s,height*s,width*s,0,-j*6,angle and -j*angle or 0,-4)
                else
                    o(n,col,x+u*s,y+v*s,j*(z+r*s),width*s,height*s,depth*s,angle,-j*26,0,-4)
                end
            end
            e("Liner",ink,0,0,0,1.18,1.24,.64)
            e("Sclera",shine,.045,.02,.055,1.06,1.12,.63)
            e("Jewel",iris or c,.135,.01,.132,.88,1,.59)
            e("Pupil",ink,.185,.06,.217,angry and .45 or .7,.86,.48)
            e("Catchlight",shine,.2,.25,.427,.235,.232,.163)
            e("Sparkle",shine,.025,-.12,.44,.097,.1,.073)
            if angry then
                e("Brow",ink,.04,.47,.25,1.45,.29,.34,-24)
                e("Brow ridge",a,0,.62,.2,1.55,.34,.39,-24)
            else
                e("Blush","FF8379",-.25,-.64,-.01,.58,.205,.27,7)
            end
        end
    end
    local function blade(n,base,edge,root,heel,point,g,thickness)
        fin(n,base,root,heel,point,thickness or .24,g)
        fin(n.." piping",edge,root,root:Lerp(heel,.2),point, (thickness or .24)+.045,g)
    end
    if k=="puff" then
        o("Mantle",a,0,.04,0,5.03,4.68,4.26)
        o("Cream bib",b,.42,-.86,0,4.58,3.04,4.02)
        eyes(1.55,.32,1.47,1.15,w==5,w==3 and "6DDEFA" or c)
        o("Mouth",ink,2.56,-.52,0,.42,.81,1.31)
        o("Tongue","FA7A81",2.69,-.71,0,.22,.3,.74)
        o("Upper lip",b,2.58,-.21,0,.43,.29,1.17)
        for _,j in sides do
            o("Buck tooth",shine,2.76,-.34,j*.13,.18,.32,.25)
            for i=1,3 do
                local x=-.59-i*.36
                o("Flutter",i==2 and a or c,x,-.45-i*.12,j*2,1.44,.73,.47,46-i*18,j*20,0,-2)
            end
            for i=1,4 do
                local x=.86-i*.59
                o("Star spot",b,x,1.11,j*(1.84-.145*x*x),.35,.37,.36)
                o("Sugar dot",b,x-.24,.67,j*(2.02-.164*(x-.24)^2),.16,.18,.22)
            end
            for i=1,2 do
                local tip=V(-3.78-i*.32,j*(2.28-i*.63),0)
                blade("Fan tail",c,b,V(-2,0,0),V(-3.48,j*(1.55-i*.84),0),tip,-1,.39)
            end
        end
        if w==1 then
            for i=-1,1 do o("Leaf",i==0 and "63C74B" or c,-.42,2.39,i*.57,1.68,.59,.86,-24,26*i,0,-2) end
            o("Petiole","72392F",.04,2.56,0,.27,.85,.25,-12)
        elseif w==3 then
            for i=0,9 do
                local q=-1.97+i*.426
                o("Lunar comb",amber,-.17-.95*cos(q),2.18+.93*sin(q),0,.48+.21*cos(q),.56,.46)
            end
            for j=0,3 do
                local q=j*pi*.5
                fin("Starlight",shine,V(.31,2.54,-.09),V(.31,2.54,.09),V(.31+.64*cos(q),2.54+.64*sin(q),0),.16)
            end
        else
            arc("Angler filament",a,V(-.5,1.95,0),V(1.8,4.34,0),V(3,1.68,0),.32,7,nil,.45)
            o("Lantern",c,3,1.6,0,1.13,1.22,1.13)
            o("Light",shine,3.18,1.63,0,.93,.94,1.15)
            for _,j in sides do
                for i=1,3 do
                    blade("Ear frill",a,c,V(-1,1,j),V(-1,-.2,j*1.5),V(-2.8,2.99-i*.69,j*2.1),-2)
                end
            end
        end
    elseif k=="shark" then
        o("Hull",a,.32,0,0,6.57,2.91,2.97,3)
        o("Tail stock",a,-1.66,0,0,3.87,1.63,1.51,-7)
        o("Belly",b,.71,-.56,0,5.83,2,2.84,3)
        o("Snout",a,2.32,.27,0,3.09,1.53,2.34,1)
        o("Maw",ink,2.55,-.58,0,2.71,1.17,2.71,-3)
        o("Chin",b,2.33,-1.06,0,3.06,.53,2.46,4)
        for _,j in sides do
            for i=0,4 do
                local x=1.36+i*.495
                local z=j*(1.29-(x-2.32)^2*.32)
                fin("Ivory",shine,V(x-.23,-.14,z),V(x+.24,-.17,z),V(x+.08,-.71+(i%2)*.19,z),.17)
                fin("Serration",shine,V(x-.16,-.93,z*.88),V(x+.22,-.95,z*.88),V(x,-.59,z*.93),.12)
            end
            for i=1,3 do o("Gill",ink,1.04-i*.35,.07,j*1.45,.145,.87,.14,-22) end
            blade("Hydrofoil",a,c,V(.55,-.32,j*1.18),V(-1.72,-.6,j*1.1),V(-2.01,-1.66,j*3.34),-2,.32)
            blade("Fork",c,b,V(-2.76,.01,0),V(-3.86,j*.03,0),V(-4.69,j*(j==1 and 2.38 or 1.74),0),-1,.38)
        end
        blade("Sail",c,b,V(.69,1,0),V(-1.82,.87,0),V(-1.68,3.19,0),nil,.48)
        fin("Keel",c,V(-.5,-.96,0),V(-2,-.41,0),V(-1.8,-2,0),.31)
        if w==3 then
            o("Hammer",a,2.59,.48,0,2.06,1.45,6.6)
            eyes(2.68,.48,2.97,.92,true,amber)
        else
            eyes(2.01,.54,1.21,.94,true,amber)
            if w==1 then
                blade("Twin sail",a,c,V(-1.41,.6,0),V(-2.69,.29,0),V(-2.91,2.24,0))
                for _,j in sides do
                    for i=0,2 do fin("Tiger stripe",c,V(-i*.58,1.23,j*.71),V(-.42-i*.58,1.13,j*.72),V(-.45-i*.58,.05,j*1.54),.2) end
                end
            elseif w==2 then
                for i=1,5 do o("Seed",ink,1.04-i*.49,.84,0,.26,.86,2.83,-24) end
                o("Melon rind",a,-1.05,1.88,0,.89,.87,.56,18)
            elseif w==4 then
                blade("Spiral horn",c,b,V(2.45,1,0),V(3.19,.42,0),V(4.91,2.53,0),nil,.43)
                for i=1,3 do o("Binding",b,3+i*.36,1.04+i*.27,0,.13,.54,.56,38) end
            else
                for i=1,4 do
                    o("Plate",i%2==0 and c or b,1.71-i*.82,1,0,1,.94,2.61,26)
                end
                for _,j in sides do blade("Tusks",b,c,V(1,-1,j),V(2,-1.32,j),V(1.31,-2.4,j*1.6)) end
            end
        end
    elseif k=="ray" then
        o("Disc",a,.4,0,0,4.97,1.63,4.29)
        o("Apron",b,.73,-.35,0,4.33,1.16,3.92)
        eyes(1.67,.56,1.12,.94,false,amber)
        o("Grin",ink,2.76,-.25,0,.34,.31,1.17)
        for _,j in sides do
            local rear=V(-2.07,-.1,j*.62)
            local front=V(2.09,.02,j*.78)
            local tip=V(-.96,.81,5.01*j)
            local lift=V(.34,.73,j*2.7)
            fin("Wing",a,front,rear,tip,.34,-2)
            fin("Wing fold",a,rear,lift,tip,.23,-2)
            fin("Mantle",a,rear,front,lift,.38,-2)
            blade("Leading edge",c,b,front,lift,tip,-2,.31)
            arc("Horn",b,V(1.85,0,j*1.24),V(3.6,0,j*2.19),V(3.33,.91,j*1.12),.57,5)
            for i=1,3 do
                o("Mark",b,.89-i*.51,.86,j*(1.84+.35*i),.28,.21,.31,0,0,0,-2)
            end
            if w==1 then
                for i=1,3 do
                    blade("Pennant",c,b,V(-.31,.28,j*(i+.27)),V(-1.6,.3,j*i),V(-2.96,.12,j*(i+.79)),-2,.19)
                end
            elseif w==2 then
                for i=1,4 do o("Petal",i%2==0 and b or c,-1.53,.24,j*(i*.84),3.42,.58,1.34,-20,j*(33-i*17),0,-2) end
            elseif w==3 then
                for i=0,10 do
                    local q=i*2*pi/11
                    o("Orbit",c,-.11+.85*cos(q),.91,j*(2.83+.84*sin(q)),.41,.28,.41,0,0,0,-2)
                end
                blade("Streamer",c,b,V(-.81,.1,j*2),V(-1.12,.12,j*3.31),V(-4.33,.78,j*3.6),-2)
            elseif w==4 then
                arc("Ribbon",b,V(-.94,0,j*1.5),V(-4.7,1,j*3.47),V(-4.54,-1.15,j*2.45),.45,7,-1)
            else
                blade("Velvet edge",c,a,rear,V(-.91,.63,j*4.37),V(-3.04,.8,j*4.46),-2)
            end
        end
        arc("Tail",a,V(-1.25,0,0),V(-3.22,-.72,0),V(-4.6,.61,0),.63,6,-1)
        if w==5 then
            for i=1,5 do
                local q=i*2*pi/5
                fin("Star",c,V(-4.33,.3,-.31),V(-4.33,.3,.31),V(-4.33+cos(q),.5+sin(q),sin(q)),.27,-1)
            end
        end
    elseif k=="squid" then
        for _,j in sides do
            for i=0,2 do
                o("Mask jewel",w==5 and b or c,.16-i*.57,1.97+j*.02,j*(1.73-.09*i),.3,.36,.35)
            end
        end
        o("Hood",a,-.35,1.21,0,3.86,4.19,3.87,19)
        o("Mask",b,.29,.68,0,3.84,2.52,3.61)
        eyes(1.38,1.01,1.34,1.13,w>=4,w==5 and amber or c)
        o("Beak",ink,2.13,.34,0,.49,.63,.67)
        o("Collar",c,-.04,-.26,0,4.59,.66,4.14)
        for i=0,7 do
            local q=i*pi/4
            local j=i%2==0 and 1 or -1
            local function pt(r,h) return V(r*cos(q),h,r*sin(q)) end
            local g=1+i%4
            local start=pt(1.03,-.27)
            local bend=pt(2.19,-2.33+j*.41)
            local endpt=pt(3.58,-1.22+j*.61)
            arc("Arm",a,start,pt(1.14,-2.12),bend,.95,4,g,.72)
            arc("Curl",c,bend,pt(3.26,-2.64+j*.38),endpt,.68,4,g,.24)
            for l=1,2 do
                local h=pt(1.99+l*.45,-2.58+j*.41+.06*l)
                o("Sucker",b,h.X,h.Y,h.Z,.38,.33,.38,0,0,0,g)
            end
        end
        for _,j in sides do
            if w==2 then
                for i=1,4 do o("Bubble",c,-2.63+i*.62,1.98+.24*sin(i),j*1.4,.66,.68,.66) end
                arc("Tendril",a,V(-1,1.72,j),V(-4.5,1.6,j),V(-3.32,2.81,j),.35,5,-2)
            elseif w==3 then
                o("Fin",c,-1.21,2.09,j*1.85,3.17,.89,1.46,-31,j*32,0,-2)
                blade("Ear",a,b,V(-.32,1.94,j*1.67),V(-1.4,1.33,j*1.96),V(-3.31,3.41,j*3.09),-2)
            elseif w==4 then
                for i=1,4 do
                    blade("Aurora",i%2==0 and b or c,a,V(.56,2.61,j*.85),V(-1,1.12,j*1.09),V(-2.35-i*.49,4.44-.83*i,j*1.35),-2,.35)
                end
            else
                arc("Spectral horn",c,V(-.4,2.1,j),V(-3.86,3.92,j*2),V(-3.4,1.44,j*2),.79,7)
                for i=1,2 do blade("Ear",a,b,V(-.39,2,j*1.5),V(-1.04,.36,j),V(-3,.47+i*.69,j*3.28),-2) end
            end
        end
    elseif k=="crab" then
        o("Carapace",a,0,.02,0,4.44,3.04,4.98)
        o("Belly",b,.43,-.46,0,4.22,2.11,4.5)
        o("Smile",ink,2.46,-.16,0,.41,.57,1.47)
        o("Lip",b,2.47,.01,0,.46,.39,1.51)
        for _,j in sides do
            o("Eyestalk",a,1.37,1.01,j*.95,.94,1.53,.91,-14)
            for i=1,3 do
                local x=2.11-1.42*i
                local joint=V(x,-.93,j*(3.65+.38*i))
                stroke("Leg",a,V(x*.72,-.55,j*1.42),joint,.62,i)
                o("Knee",c,x,-.96,joint.Z,.75,.78,.73,0,0,0,i)
                blade("Foot",a,b,joint+V(0,.02,-j*.4),joint+V(0,0,j*.31),V(x-.46,-2.91,j*(3.8+i*.51)),i,.48)
            end
            stroke("Arm",c,V(.88,-.66,j*1.42),V(2.52,-.35,j*3.37),.96,-2)
            local shell=w==4 and b or a
            o("Crusher",shell,2.37,.16,j*3.51,2.25,2.01,2.12,0,0,0,-2)
            o("Ridge",c,2.46,-.39,j*3.6,1.43,1.44,1.2,-26,0,0,-2)
            blade("Outer claw",shell,b,V(2.41,.28,j*4.56),V(2.41,.41,j*3.36),V(2.42,2.53,j*4.03),-2,1.1)
            blade("Thumb",shell,c,V(2.58,.23,j*2.55),V(2.58,.37,j*3.42),V(2.64,2.13,j*2.14),-2,.91)
            for i=0,2 do o("Grip",b,2.79,1.01+i*.31,j*(3.51+.09*i),.41,.32,.49,-10,0,0,-2) end
            if w==2 then
                for i=1,3 do o("Rattle",b,2.22+.45*i,.75-.43*i,j*4.08,.37,.48,.32,0,0,0,-2) end
            elseif w==4 then
                blade("Ice cap",b,a,V(-1.51,1.02,j),V(.56,1,j*.9),V(-.7,3.53,j*1.47))
                for i=1,3 do o("Snow",b,1.04-i*.76,1.3,j*1.42,.94,.88,1) end
            end
        end
        eyes(1.61,1.74,1.01,1.19,w==3,amber)
        if w==1 then
            for i=-1,1 do o("Clover","75CE52",-1.05,2.54,i*.78,1.51,2,1.35,18,0,-i*53) end
        elseif w==3 then
            for i=-3,3 do
                blade("Opera fan",i%2==0 and b or c,amber,V(-1.52,.64,i*.43),V(-1.56,.43,i*.46+1.06),V(-3,3.66-.16*i*i,i*1.17),nil,.51)
                o("Jewel",amber,-3,3.66-.16*i*i,i*1.17,.43,.44,.45)
            end
        elseif w==2 then
            for i=-1,1 do o("Pearl",c,-.81,1.74+.53*cos(i*2),i*.94,1.41,1.43,1.41) end
        end
    elseif k=="leviathan" then
        -- A curved, tapering spine with independent belly, dorsal web and tail.
        local function spine(i)
            return V(1.42-.45*i,-.13-1.66*sin(i*.426),.27*sin(i*.61))
        end
        for i=1,13 do
            local r=1.16-.066*i
            local p=spine(i)
            o("Spine",a,p.X,p.Y,p.Z,r*2.1,r*2,r*2,0,0,0,i)
            o("Belly plate",b,p.X+.06,p.Y-r*.5,p.Z,r*1.92,r*1.15,r*1.82,0,0,0,i)
            if i%2==0 then
                local h=p+V(0,r*.66,0)
                blade("Dorsal web",c,b,h+V(.51,0,0),h-V(.54,.21,0),h+V(-1.11,.95,0),i,.25)
            end
        end
        if w==1 or w==5 then
            -- The sun and the eclipse have a shared orbit, with opposite colours.
            local glow=w==1 and "FFDE5F" or "FF527F"
            for i=0,19 do
                local function spot(j)
                    local q=j*pi/10
                    return V(-1.14+1.93*cos(q),1.34+1.93*sin(q),0)
                end
                stroke("Orbit",glow,spot(i),spot(i+1),.205)
                if i%4==1 then
                    local p=spot(i)
                    o("Astral bead",shine,p.X,p.Y,p.Z,.29,.29,.32)
                end
            end
            if w==5 then
                o("Eclipse",ink,-1.14,1.34,0,3.76,3.76,.53)
                o("Corona",c,-1.14,1.34,0,1.79,1.79,.78)
                o("Shadow",ink,-.92,1.53,0,1.64,1.64,.88)
            end
        end
        local tail=spine(13)
        for _,j in sides do
            blade("Flame tail",c,b,tail+V(.49,0,0),tail+V(-.41,.4*j,0),tail+V(-1.22,j*1.56,0),13,.32)
        end
        o("Head",a,1.99,.78,0,3.92,2.89,3.31,11)
        o("Jaw",b,3.03,-.19,0,3.84,1.22,2.42,8)
        o("Roar",ink,3.4,.23,0,3.33,1.27,2.67,5)
        o("Bridge",a,3.15,1.04,0,3.67,1.28,2.68,5)
        o("Muzzle",b,4.37,.95,0,1.62,1.05,2.45,12)
        eyes(2.84,1.27,1.51,1.02,true,w==4 and c or amber)
        for _,j in sides do
            o("Nostril",ink,4.62,1.23,j*.91,.49,.23,.23,17)
            for i=1,4 do
                local x=2.52+i*.51
                blade("Fang",shine,b,V(x-.22,.62,j*1.23),V(x+.24,.63,j*1.23),V(x-.13,i==4 and -.56 or -.04,j*1.31),nil,.22)
            end
            arc("Whisker",b,V(4.26,.62,j*1.08),V(2,-1.86,j*3.73),V(-.19,-.44,j*2.71),.24,7,-2)
            for i=1,3 do
                local h=3.31-i*1.09
                blade("Mane",i==2 and b or c,a,V(1.93,1.86,j*1.18),V(1.64,.22,j*1.5),V(w==5 and -.67 or -1.41,h,j*2.53),-2,.34)
            end
            if w==1 then
                for i=0,6 do
                    local q=-.81+i*.43
                    blade("Sunray",amber,c,V(.97,1.45,j),V(.23,1.32,j*.91),V(.61-2.46*cos(q),1.29+2.26*sin(q),j*1.08))
                end
            elseif w==2 then
                arc("Ember horn",ink,V(1.87,1.51,j),V(-.21,2.03,j*1.65),V(-1.59,3.65,j*1.31),.83,6)
                for i=1,3 do
                    blade("Fire",c,b,V(.86,1.32,j),V(-.29,.1,j),V(-1.23-i*.68,3.96-i*.77,j*1.2),nil,.39)
                end
            elseif w==4 then
                for i=1,3 do
                    blade("Glacier crown",c,shine,V(i-.63,1.51,j*.83),V(i+.49,1.61,j*.8),V(i-1.46,4.28-.24*i,j*1.18),nil,.47)
                end
            else
                arc("Eclipse horn",c,V(1.56,1.76,j),V(1.21,4.76,j*2),V(2.65,3.71,j*1.43),.79,8)
                arc("Crescent",b,V(2.65,3.71,j*1.43),V(3.43,3.3,j*1.2),V(2.71,2.98,j*1.44),.27,5)
            end
        end
    end
    -- Readable accents and gloss at harbour viewing distance.
    if k=="puff" then
        for _,j in sides do
            for i=1,3 do
                local x=1.1-i*.53
                o("Gleam",shine,x,1.87+.11*sin(i),j*1.04,.4,.15,.28,8)
            end
        end
    elseif k=="shark" then
        for _,j in sides do
            o("Muzzle gleam",shine,3.16,.81,j*.68,.69,.14,.24,-2)
            o("Nose",ink,3.47,.48,j*.79,.34,.12,.11,-19)
            for i=1,4 do
                o("Scute",b,-.25-i*.49,.41,j*(1.49-.13*i),.24,.13,.18,-16)
            end
        end
    elseif k=="crab" then
        for _,j in sides do
            for i=1,3 do o("Shell fleck",b,3.45,.21+i*.16,j*(2.84+i*.26),.22,.17,.21,0,0,0,-2) end
            o("Shell gleam",shine,.65,1.21,j*1.28,.6,.22,.41)
            for i=1,2 do o("Chelicera",shine,2.61,-.2,j*(i*.22),.26,.33,.21,-11) end
        end
    elseif k=="squid" then
        for _,j in sides do
            for i=1,4 do
                local q=(i-.5)*pi/4
                o("Ruff pearl",b,2.23*cos(q),-.26,j*2.04*sin(q),.27,.26,.28)
            end
            o("Gleam",shine,-.5,2.81,j*1.14,.78,.23,.19,9)
        end
    elseif k=="ray" then
        for _,j in sides do
            for i=1,4 do
                local x=-.26*i
                o("Dorsal spot",b,x,.78,j*(1.16-i*.12),.31,.15,.3,0,0,0,-2)
            end
        end
    else
        for _,j in sides do
            o("Temple",b,1.84,1.58,j*1.57,.56,.29,.22,30)
            o("Temple",c,1.54,1.29,j*1.64,.48,.27,.23,31)
            o("Flame brow",c,2.19,2.05,j*1.51,1.48,.31,.34,-16)
            o("Gem",shine,3.07,1.82,j*.31,.44,.23,.39)
        end
    end
    for _,p in m:GetChildren() do
        if p.Name=="Catchlight" or p.Name=="Light" or p.Name=="Astral bead" then
            p.Material=T.r.Enum.Material.Neon
        elseif p.Name=="Jewel" or p.Name=="Mask jewel" then
            p.Reflectance=.12
        end
    end
    local scale=({ray=.755,crab=.742,leviathan=.726,squid=.841,shark=.891,puff=.94})[k]
    for _,p in m:GetChildren() do
        if p~=m.PrimaryPart then
            p.Size*=scale
            p.CFrame=p.CFrame+(scale-1)*p.CFrame.Position
        end
    end
    return m
end
