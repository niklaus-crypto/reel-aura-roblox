local T=require("./Tools")
local new,P,V,C,R=T.new,T.part,T.V,T.C,T.rot
local ink,shine="142044","FFFDF1"
return function(parent,d)
    local m=new("Model",parent,d.name)
    local base=P(m,"Pivot",V(.2,.2,.2),C(0,0,0),ink,nil,1,true)
    m.PrimaryPart=base
    local a,b,c=unpack(d.palette)
    local function o(name,col,x,y,z,w,h,l,rz,ry,rx,group)
        local p=P(m,name,V(w,h,l),C(x,y,z)*R(rx or 0,ry or 0,rz or 0),col,nil,nil,true,"Orb")
        if group then p:SetAttribute("Motion",group) end
        return p
    end
    local function face(x,y,z,s,angry)
        for _,side in {-1,1} do
            local function e(n,col,dx,dy,dz,w,h,l,rz)
                o(n,col,x+dx*s,y+dy*s,side*(z+dz*s),w*s,h*s,l*s,rz,-side*28)
            end
            e("Rim",ink,0,0,0,1.01,1.17,.56)
            e("Pearl",shine,.04,.01,.075,.92,1.04,.55)
            e("Iris",c,.14,0,.155,.72,.91,.51)
            e("Gaze",ink,.19,.01,.22,.58,.79,.44)
            e("Glint",shine,.24,.22,.4,.23,.24,.17)
            e("Spark",shine,.01,-.17,.42,.09,.09,.075)
            if angry then e("Brow",ink,.08,.51,.22,1.1,.22,.32,-22) end
            e("Cheek","FF947D",-.24,-.64,-.01,.55,.23,.27,8)
        end
    end
    local function tail(x,y,s)
        for _,k in {-1,1} do
            o("Fluke",c,x-.62*s,y+k*.57*s,0,1.95*s,.76*s,.43*s,-k*48,0,0,-1)
            o("Trim",b,x-.51*s,y+k*.41*s,-.035*s,1.45*s,.34*s,.48*s,-k*48,0,0,-1)
        end
    end
    if d.kind=="puff" then
        o("Mantle",a,0,0,0,5.05,4.55,4.22)
        o("Custard",b,.19,-.81,0,4.69,3.16,4.03)
        tail(-2.12,0,1)
        face(1.46,.4,1.49,1.12)
        o("Smile",ink,2.48,-.37,0,.26,.5,1.26)
        o("Lip",b,2.46,-.23,0,.31,.35,1.36)
        for _,k in {-1,1} do
            o("Paddle",c,-1,-.45,2*k,1.72,.83,.51,26,24*k,0,-2)
            for i=1,3 do
                o("Dapple",b,.38-i*.61,1.18-i*.14,k*(2.01-i*i*.054),.38,.39,.32)
            end
        end
        for i=1,3 do o("Crown",c,1.52-i*.82,2.13,0,.56,1.26-i*.14,.65,23) end
        if d.water==3 then
            for j=0,6 do
                local u=(j-3)*.58
                o("Moon",b,-.22-math.cos(u)*.68,2.06+math.sin(u)*.72,0,.54,.52,.52)
            end
        elseif d.water==5 then
            o("Stalk",a,1.27,2.12,0,2.42,.26,.29,24)
            o("Lure",c,2.45,2.39,0,1.14,1.14,1.14)
            o("Core",shine,2.65,2.54,0,.85,.89,1.06)
        end
    elseif d.kind=="ray" then
        o("Disc",a,.46,0,0,4.61,1.68,4.14)
        o("Apron",b,.63,-.38,0,4.26,1.21,3.92)
        for _,k in {-1,1} do
            o("Wing",a,0,.18,k*2.08,3.51,.65,4.79,1,-k*24,-k*17,-2)
            o("Silk",b,-.1,.06,k*2.09,3.56,.55,4.62,1,-k*24,-k*17,-2)
            o("Wing tip",c,-.83,.85,k*3.56,1.57,.52,2.08,0,-k*30,-k*31,-2)
            o("Horn",a,2.38,.13,k*1.1,1.77,.65,.74,19,k*14)
            if d.water==2 then
                for i=1,3 do
                    o("Petal",i==2 and b or c,-1.43,.18,k*(i*.91),2.85,.49,1.28,-18,k*(35-i*17),0,-2)
                end
            elseif d.water==3 then
                for i=0,7 do
                    o("Orbit",c,.2+math.cos(i*.785)*.66,.84,k*(2.6+math.sin(i*.785)*.68),.4,.25,.4,0,0,0,-2)
                end
            elseif d.water==4 then
                o("Ribbon",b,-1.91,.44,k*1.5,4.6,.29,.47,-13,k*16,0,-1)
            else
                for i=1,3 do
                    o("Stripe",c,1.5-i*.72,.56,k*(1.6+i*.34),.3,.52,2.23,0,k*14,-k*18,-2)
                end
            end
        end
        face(1.54,.62,1.15,.94)
        o("Grin",ink,2.71,-.27,0,.29,.24,1.08)
        o("Whip",a,-2.37,0,0,4.22,.38,.45,1,0,0,-1)
        if d.water==5 then
            for i=0,4 do o("Star",c,-3.71,0,0,1.84,.38,.45,i*36,0,0,-1) end
        end
    elseif d.kind=="shark" then
        o("Torpedo",a,.25,0,0,6.26,2.96,2.95)
        o("Jaw",b,.72,-.62,0,5.18,1.99,2.88)
        o("Smile",ink,2.06,-.49,0,2.64,.79,2.39,-6)
        for _,k in {-1,1} do
            for j=0,3 do
                o("Tooth",shine,2.98-j*.31,-.29,k*(.78+j*.128),.28,.46,.26,12)
            end
            o("Flipper",c,-.74,-.75,k*1.55,2.56,.48,.95,14,-k*43,0,-2)
            for j=1,3 do o("Gill",ink,.86-j*.32,.18,k*1.44,.14,.83,.14,-21) end
        end
        tail(-2.6,0,1.14)
        o("Dorsal",c,-.7,1.62,0,1.47,2.4,.63,30)
        if d.water==3 then
            o("Hammer",a,2.08,.33,0,1.8,1.41,5.97)
            face(2.18,.45,2.71,.92,true)
        else
            face(1.93,.46,1.12,.94,true)
            if d.water==1 then
                o("Sail",c,-2,1.22,0,1.04,1.93,.56,33)
                o("Inset",b,-.7,1.69,0,.78,1.82,.66,31)
            elseif d.water==2 then
                for i=1,5 do o("Seed",ink,.57-i*.46,.72,0,.21,1.21,2.74,-11) end
            elseif d.water==4 then
                o("Horn",c,3.36,.94,0,2.49,.37,.39,27)
            else
                for i=1,4 do o("Plate",i%2==0 and c or b,1.5-i*.78,1.06,0,.92,.99,2.59,26) end
            end
        end
    elseif d.kind=="squid" then
        o("Bell",a,0,.85,0,3.98,4.31,3.63,8)
        o("Mask",b,.48,.15,0,3.64,2.41,3.61)
        o("Frill",c,-.12,-.78,0,4.52,.63,4.21)
        face(1.41,.54,1.37,1.02,d.water==5)
        o("Chirp",ink,2.28,-.12,0,.34,.41,.57)
        for i=1,8 do
            local u=i*math.pi/4
            for j=1,3 do
                local radius=1.23+j*j*.14
                local h=-.75-j*.55+(d.water==5 and j==3 and .57 or 0)
                o("Arm",j==3 and c or a,radius*math.cos(u),h,radius*math.sin(u),
                    1.37-j*.15,1.25-j*.13,1.37-j*.15,0,0,0,i+j)
            end
        end
        for _,k in {-1,1} do
            if d.water==2 then
                for i=1,3 do o("Bubble",c,-1.3+i*.47,1.92,k*1.5,.54,.54,.54) end
            elseif d.water==3 then
                o("Ear",c,-1,1.94,k*1.81,2.87,.69,1.23,-30,k*26,0,-2)
            elseif d.water==4 then
                for i=1,4 do o("Aurora",i%2==0 and b or c,-i*.76,2.25-.16*i,k*.85,1.52,1.24,.64,-25,0,0,i) end
            else
                o("Wisp",c,-.8,2.25,k*1.11,2.7,.7,.72,-37)
                o("Tip",b,-1.94,2.48,k*1.11,.68,1.22,.7,7)
            end
        end
    elseif d.kind=="crab" then
        o("Shell",a,0,0,0,4.84,2.72,4.21)
        o("Belly",b,.22,-.58,0,4.49,1.94,4.16)
        o("Mouth",ink,2.29,-.27,0,.36,.31,.91)
        for _,k in {-1,1} do
            o("Stalk",a,1.23,1.05,k*.92,.8,1.62,.8,-15)
            for j=1,3 do
                o("Leg",a,1.98-j*1.31,-1.14,k*2.15,.64,.63,2.6,0,0,k*28,j)
                o("Boot",c,1.98-j*1.31,-1.94,k*3.14,.71,1.51,.69,0,0,-k*14,j)
            end
            o("Elbow",c,1.62,-.11,k*2.39,2.24,.89,.86,32,-k*33,0,-2)
            o("Pincer",d.water==4 and b or a,2.62,.17,k*2.92,2.14,1.87,1.61,27,0,0,-2)
            for _,j in {-1,1} do
                o("Nip",d.water==4 and b or c,3.4,.58+j*.59,k*2.92,1.66,.73,.79,j*23,0,0,-2)
            end
            if d.water==2 then
                o("Rattle",b,2.49,.08,k*2.97,2.2,.63,1.62,32,0,0,-2)
            elseif d.water==4 then
                o("Cuff",c,1.96,.23,k*2.53,.74,1.89,1.81,36,0,0,-2)
            end
        end
        face(1.47,1.83,1,1.02,d.water==3)
        if d.water==1 then
            for i=-1,1 do o("Leaf",c,-1.08,1.92,i*.63,.62,1.72,.81,15,0,-i*44) end
        elseif d.water==3 then
            for i=-3,3 do o("Fan",i%2==0 and b or c,-1.83,1.19,i*.69,1.15,3.41,1.21,25,0,i*17) end
        end
    elseif d.kind=="leviathan" then
        -- Each vertebra has its own phase delay all the way out to the tail.
        for j=1,9 do
            local x,y=1.23-.59*j,.62-1.48*math.sin(j*.45)
            local w=2.26-.17*j
            o("Coil",a,x,y,0,w,w,w,0,0,0,j)
            o("Band",j%2==0 and c or b,x,y+.09,0,w*.62,w*.99,w*1.03,0,0,0,j)
            if j<7 then o("Crest",c,x-.16,y+w*.5,0,.53,.98,.48,42,0,0,j) end
        end
        o("Head",a,1.74,.96,0,3.72,2.79,3.13)
        o("Muzzle",b,2.69,.4,0,2.83,1.65,2.55)
        o("Roar",ink,3.18,.3,0,1.92,.72,2.49)
        face(2.43,1.34,1.34,.98,true)
        for _,k in {-1,1} do
            o("Fang",shine,3.61,.37,k*1.03,.39,.82,.47,-17)
            o("Barbel",c,2.1,.15,k*1.55,3.75,.21,.23,14,k*11,0,-2)
            o("Flare",c,.44,1.16,k*1.05,2.33,1.04,1.05,-37,k*18)
            if d.water==1 then
                for j=0,7 do
                    o("Sun",b,.3+math.sin(j*.785),1.62+math.cos(j*.785),k*.98,.48,.5,.45)
                end
            elseif d.water==2 then
                for j=1,4 do o("Flame",j%2==0 and c or b,.68-.49*j,.77+j*.4,k*1.09,2,.63,.52,-19) end
            elseif d.water==4 then
                for j=1,3 do o("Crown",j==2 and b or c,.36+j*.55,2.34,k*.78,.41,1.76,.58,40-j*12) end
            else
                o("Horn",c,.3,2.34,k*.95,2.95,.62,.58,-29)
                o("Arc",b,-1.07,2.51,k*.95,.56,1.42,.54,-19)
            end
        end
    end
    -- Give the widest swimmers enough clearance in the narrowest tank.
    local scale=({ray=.84,crab=.92,leviathan=.94,squid=.96})[d.kind] or 1
    for _,p in m:GetChildren() do
        if p~=base then
            p.Size*=scale
            p.CFrame=p.CFrame+(scale-1)*p.CFrame.Position
        end
    end
    return m
end
