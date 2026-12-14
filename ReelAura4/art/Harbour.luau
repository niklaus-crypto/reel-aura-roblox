local T=require("./Tools")
local M=require("./Tiles")
local Coast=require("./Coast")
local new,P,V,C,R,L=T.new,T.part,T.V,T.C,T.rot,T.label
local A=require("../src/Atlas")
local navy,cream,red,gold,wood,teal,mint="142451","F7FAFF","FF6351","FFBF1D","BA7350","1688EE","68EFE6"
local function block(m,n,x,y,z,w,h,l,col,mat,alpha,ghost,cf,shape)
    return P(m,n,V(w,h,l),C(x,y,z)*(cf or C()),col,mat,alpha,ghost,shape)
end
local function plaque(m,n,title,x,y,z,w,h,col,side)
    local p=block(m,n,x,y,z,w,h,.38,col or navy,nil,nil,true)
    L(p,title,side)
    return p
end
local function floor(parent,level)
    local m=new("Model",parent,"Deck"..level)
    local slab=block(m,"Foundation",0,-.45,17,68,.9,34,cream,"Sand")
    m.PrimaryPart=slab
    slab.TopSurface=T.r.Enum.SurfaceType.Studs
    if level>1 then
        slab.Transparency=1
        slab.CanCollide=false
        block(m,"Gallery",-5,-.45,17,58,.9,34,cream,"Sand")
        block(m,"Landing",29,-.45,2,10,.9,4,cream)
        block(m,"Balcony",0,-.45,-1.45,68,.9,2.9,cream)
        block(m,"Balustrade",0,1.45,-2.85,68,2.9,.22,mint,nil,.72)
        block(m,"Handrail",0,3,-2.85,68,.18,.32,teal)
        block(m,"Top landing",29,-.45,27,10,.9,14,cream)
        block(m,"Edge",33,-.45,12,2,.9,16,cream)
    end
    block(m,"Skirt",0,-.6,-.1,68,.32,.2,teal)
    block(m,"Rear",0,6,34,68,12,.5,teal,"Brick")
    for _,x in {-33.6,33.6} do
        for _,z in {1,33} do
            block(m,"Pier",x,6,z,.8,12,.8,navy)
            block(m,"Collar",x,2,z,.91,.55,.91,gold)
        end
        block(m,"Rail",x,1.55,17,.4,3.1,32,mint,"Glass",.75)
        block(m,"Rail trim",x,3.2,17,.58,.22,32,cream)
    end
    for j=1,A.pods do
        local col=(j-1)%4+1
        local x=({-27,-15,5,17})[col]
        local pod=new("Model",m,"Pod"..j)
        for _,y in {1,10.9} do
            block(pod,"Shell",x,y,6.5,11.8,1.86,10.4,navy,"Metal")
            block(pod,"Inlay",x,y+.64,6.5,11.95,.26,10.52,gold,"Metal")
        end
        block(pod,"Lagoon",x,6,11.55,11.6,8.6,.32,"05B9F5")
        M.panel(pod,"Water tile",C(x,6,11.12)*R(0,180,0),11.4,8.4,5,4,"03B9E9","15C7F7")
        for n,color in ipairs({"0873D3","168BE3","09A5ED"}) do
            block(pod,"Depth",x,2.88+(n-1)*1.85,10.93,11.36,1.89,.1,color,nil,.26+n*.105,true)
        end
        for _,k in {-1,1} do
            block(pod,"Trim",x+k*5.39,6,.98,.24,8,.37,cream)
            block(pod,"Accent",x+k*5.82,6,.98,.63,8.2,.73,teal)
            block(pod,"Glass sheen",x+k*4.53,7.4,1.36,.16,1.82,.04,cream,nil,.46,true,R(0,0,-31))
            block(pod,"Glass sheen",x+k*4.01,7.8,1.36,.12,.86,.04,cream,nil,.41,true,R(0,0,-31))
            block(pod,"Fan",x+k*4.35,2.71,8.48,.58,2.15,.61,"FF6B70",nil,nil,true,R(0,0,k*21),"Orb")
            block(pod,"Sprig",x+k*4.64,2.53,8.27,.47,1.75,.55,"FFA15E",nil,nil,true,R(0,0,-k*24),"Orb")
        end
        block(pod,"Cap",x,10.36,.83,11.95,.54,.73,cream)
        block(pod,"Accent",x,11.17,.83,11.98,.99,.72,teal)
        local LED=block(pod,"Port light",x,10.04,1.01,8.15,.13,.42,"D9FFFA","Neon",nil,true)
        new("PointLight",LED,"Aquarium light",{Color=T.r.Color3.fromHex("C3F5FF"),Brightness=1.26,Range=11,Shadows=false})
        block(pod,"Seabed",x,1.94,6,11.5,.21,9.4,"F4CC90","Sand")
        for _,k in {-1,1} do
            block(pod,"Mullion",x+5.74*k,6,6.4,.36,9,10,teal)
            for i=1,3 do
                block(pod,"Kelp",x+k*(3.4+i*.5),2.6,9,.57,1+i*.58,.36,i==2 and mint or "48B998",nil,nil,true,R(0,0,(2-i)*23),"Orb")
                block(pod,"Pearl",x+k*(4+.22*(i%2)),3+i*1.35,10,.15*i,.15*i,.15*i,"9FE8EE",nil,.21,true,nil,"Orb")
            end
        end
        block(pod,"Glass",x,6,1.52,11.32,8.65,.2,"99FFFA","SmoothPlastic",.87)
        block(pod,"Water",x,5.47,1.72,11.3,7.25,.1,"2CD6E6","SmoothPlastic",.83,true)
        block(pod,"Surface",x,9.1,6.4,11.33,.13,9.9,mint,"SmoothPlastic",.48,true)
        block(pod,"Ripple",x,9.14,1.39,11.42,.09,.1,"A9FFFF",nil,nil,true)
        plaque(pod,"Plate","POD  "..j,x,.93,.77,10.9,1.57,navy)
        block(pod,"Anchor",x,5.53,6.35,.2,.2,.2,navy,nil,1,true)
        if j>4 then
            for _,p in pod:GetDescendants() do
                if p:IsA("BasePart") then p.CFrame+=V(0,0,20) end
            end
        end
    end
    Coast.club(m)
    block(m,"Runner",-5,.025,16,6,.045,32,teal,nil,nil,true)
    for _,x in {-7.7,-2.3} do block(m,"Stitch",x,.06,16,.11,.03,32,gold,nil,nil,true) end
    for _,x in {-33.55,-9,-1,23.35,33.55} do
        block(m,"Tower",x,5.91,.22,1.01,11.82,1.38,cream)
        block(m,"Accent",x,5.97,-.53,.59,10,.28,teal)
        for _,y in {1.06,10.88} do block(m,"Cuff",x,y,.08,1.38,1.76,1.91,navy) end
    end
    block(m,"Accent",-5,11.38,-1.35,9.1,1.22,4.2,teal)
    block(m,"Accent",28,11.38,-.41,10,1.22,1.53,teal)
    plaque(m,"Steps","FLOORS",28,11.38,-1.21,9.8,1.31,navy)
    if level==1 then
        for _,x in {-9.1,-.9} do
            block(m,"Gatepost",x,5.25,-3.08,1.13,10.56,1.28,navy)
            block(m,"Trim",x,5,-3.82,.65,8.6,.28,cream)
            block(m,"Brass",x,.94,-3.08,1.76,1.87,1.82,gold)
        end
        block(m,"Sign shadow",-5,10.51,-3.21,31,3.66,.71,navy,nil,nil,true)
        block(m,"Brass",-5,10.59,-3.58,30.55,3.21,.46,gold,nil,nil,true)
        plaque(m,"Owner","OPEN AQUARIUM",-5,10.59,-3.86,29.95,2.77,navy)
        block(m,"Kiosk",24.48,1.93,-2.12,1.21,3.78,1.1,navy)
        block(m,"Keyline",24.48,3.65,-2.23,7.65,2.67,.43,navy,nil,nil,true)
        plaque(m,"Expand","FLOORS +",24.48,3.65,-2.49,7.28,2.32,"0CC568")
        for _,x in {-19.23,9.23} do
            block(m,"Bolt",x,10.54,-4.17,.16,.67,.67,gold,nil,nil,true,R(0,90,0),"Cylinder")
        end
    end
    return m
end
local function steps(parent)
    local m=new("Model",parent,"Upstage")
    local root=block(m,"Origin",0,0,0,.1,.1,.1,navy,nil,1,true)
    m.PrimaryPart=root
    local dir=1
    for i=1,20 do
        local z=12+dir*(i-10.5)*.8
        block(m,"Step",28,i*.6-.3,z,7,.6,.82,wood,"Wood")
        if i%3==0 then block(m,"Spindle",31.3,i*.6+1.45,z,.2,2.9,.2,navy) end
    end
    block(m,"Rail",31.3,9.1,12,.36,.36,20,gold,nil,nil,true,R(-dir*36.87,0,0))
    return m
end
local function dock(parent,i,x)
    local m=new("Model",parent,"Jetty"..i)
    local d=A.waters[i]
    for j=0,22 do
        block(m,"Plank",x,-.15,-22-j*1.65,18,.54,1.61,j%2==0 and "D9844C" or "F3A661","Wood")
        if j%2==0 then
            for _,s in {-1,1} do
                block(m,"Rivet",x+s*7.31,.136,-22-j*1.65,.1,.29,.29,navy,"Metal",nil,true,R(0,0,90),"Cylinder")
            end
        end
        if j%5==1 then
            for _,k in {-1,1} do
                local u,z=x+k*8.35,-22-j*1.65
                block(m,"Bollard",u,-.5,z,5.8,1.05,1.05,wood,"Wood",nil,false,R(0,0,90),"Cylinder")
                block(m,"Cord",u,1.75,z,.52,1.22,1.22,cream,nil,nil,true,R(0,0,90),"Cylinder")
                block(m,"Cap",u,2.48,z,.23,1.17,1.17,navy,nil,nil,true,R(0,0,90),"Cylinder")
            end
        end
    end
    for _,k in {-1,1} do
        block(m,"Arch",x+7*k,5,-29,1,10,1,navy)
        block(m,"Sash",x+7*k,4.22,-28.39,.66,6.3,.3,d[5])
        block(m,"Pennant",x+7*k,11,-29,1.6,2,.18,d[5],nil,nil,true)
    end
    local fascia=block(m,"Outline",x,9.25,-29,18,4.12,.97,navy,nil,nil,true)
    L(fascia,"REEL  AURA","Front","FFF677")
    block(m,"Edge",x,9.25,-28.48,17.56,3.75,.21,cream,nil,nil,true)
    plaque(m,"Destination",string.upper(d[1]),x,9.25,-28.23,17.15,3.34,d[5],"Back")
    local gate=plaque(m,"Gate",i==1 and "START HERE" or d[2].." AURA",x,11.99,-28.93,11,1.94,navy,"Back")
    L(gate,"HARBOUR","Front","F7FFFF")
    for _,z in {-34,-40,-46} do
        for _,k in {-1,1} do
            block(m,"Guide",x+1.09*k,.164,z,3,.054,.64,cream,nil,nil,true,R(0,-k*38,0))
        end
    end
    local palette=M.palette[i]
    M.path(m,"Cast mat",C(x,.193,-53),13,10,6,5,palette[3],palette[4])
    for _,s in {-1,1} do
        block(m,"Stripe",x+6.63*s,.182,-53,.3,.13,10,gold,nil,nil,true)
        for j=1,6 do
            M.stud(block(m,"Jetty trim",x+8.77*s,.21,-24.18-j*5.27,1,.45,5.26,j%2==0 and cream or palette[4]),"Top","Right","Left")
        end
    end
    local spot=block(m,"Cast",x,.24,-53, .18,7,7,d[5],nil,nil,true,R(0,0,90),"Cylinder")
    block(m,"Coin",x,.35,-53,.12,5.9,5.9,navy,nil,nil,true,R(0,0,90),"Cylinder")
    for j=1,14 do
        local k=j%2==0 and 1 or -1
        local u,z=x+k*(19+j%4*5),-64-j*4
        block(m,"Reef",u,-4,z,7,6+j%5,9,"426589","Slate",nil,true,R(0,0,k*23),"Orb")
        block(m,"Bloom",u,-.5,z,3,2+j%6,4,j%3==0 and cream or d[5],nil,nil,true,R(0,0,-k*23),"Orb")
    end
    block(m,"Shoal",x,-2.21,-91,84,.16,123,d[5],nil,.42,false,nil,"Orb")
    return spot
end
return {floor=floor,steps=steps,dock=dock,block=block,plaque=plaque}
