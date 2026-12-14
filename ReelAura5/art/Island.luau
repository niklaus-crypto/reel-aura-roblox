local T=require("./Tools")
local H=require("./Harbour")
local A=require("../src/Atlas")
local Kit=require("./StudioKit")
local W=require("./Boardwalk")
local M=require("./Tiles")
local Coast=require("./Coast")
local new,P,V,C,R,L=T.new,T.part,T.V,T.C,T.rot,T.label
local B,S=H.block,H.plaque
local navy,cream,red,gold,wood,teal,mint="122353","FFFCE9","FF454D","FFB619","C97635","1483D6","45F9D9"
local function shift(m,x,y,z)
    for _,p in m:GetDescendants() do
        if p:IsA("BasePart") then p.CFrame+=V(x,y,z) end
    end
end
local function prompt(parent,name,action,object)
    new("ProximityPrompt",parent,name,{ActionText=action,ObjectText=object,RequiresLineOfSight=false,MaxActivationDistance=12})
end
local function kiosk(port)
    local m=new("Model",port,"Exchange")
    W.studs(B(m,"Shop floor",0,-.18,7,27,.53,16,teal))
    B(m,"Back wall",0,5.4,13,26,11,.63,"164F94","Brick")
    for _,k in {-1,1} do
        B(m,"Piling",k*11.6,5.1,4,1.44,10.2,1.44,wood,"Wood")
        B(m,"Trim",k*11.6,4,4,1.63,1.12,1.67,gold)
        W.ring(m,k*11.6,6,3.16,1.42,.74)
        for i=1,3 do
            local x=k*(4.33+i*1.79)
            local col=({gold,red,mint})[i]
            B(m,"Surfboard",x,4.5,10.3,.57,8+i*.5,1.83,col,nil,nil,true,R(0,90,k*12),"Orb")
            B(m,"Rack",x,4.5,10,.24,1.5,1.61,cream,nil,nil,true)
        end
    end
    W.studs(B(m,"Roof",0,10.13,7,27.7,1.12,14,red))
    B(m,"White edge",0,9.83,7,28,.49,14.5,cream)
    for i=-7,7 do
        local col=i%2==0 and red or cream
        B(m,"Stripe",i*1.83,9.1,1.45,1.83,.65,6.32,col,"Fabric",nil,true,R(-17,0,0))
        B(m,"Valance",i*1.83,7.96,-1.45,1.83,.94,.73,col,nil,nil,true)
        B(m,"Scallop",i*1.83,7.56,-1.45,1.84,.93,.75,col,nil,nil,true,nil,"Orb")
    end
    W.sign(m,"Sign","FISH EXCHANGE",0,12,-.92,25.6,3.65,"1678DD")
    local p=B(m,"Counter",0,1.54,3.6,20,3.08,2.4,teal,"WoodPlanks")
    prompt(p,"Market","Sell a catch","Fish Exchange")
    B(m,"Top",0,3.21,3.6,21,.44,3.43,cream)
    B(m,"Desk trim",0,.54,2.24,20,.32,.28,navy)
    W.sign(m,"Price","SELL HERE",0,1.72,2.05,11.24,1.57,"0AB879")
    local light=B(m,"Stall lamp",0,7.31,2,6,.18,.55,cream,"Neon",nil,true)
    new("PointLight",light,"Counter light",{Color=T.r.Color3.fromHex("FFF3CE"),Brightness=1.7,Range=12})
    Coast.market(m)
    Kit.keeper(m)
    for _,k in {-1,1} do
        Kit.place(m,"Lamp",C(8.23*k,3.44,3.44)*R(0,k*25,0),1.23)
        Kit.place(m,"Chest",C(k*10.73,.21,-1.19)*R(0,-k*14,0),.93)
        for i=0,3 do
            B(m,"Doubloon",k*(5.28+.34*(i%2)),3.59+.278*i,3.43,.27,1.68,1.68,gold,nil,nil,true,R(0,0,90),"Cylinder")
        end
    end
    -- A physical mascot visible from the water, built from the same template as a live catch.
    local fish=require("./Bestiary")(m,A.list[1])
    fish.Name="Skipper"
    for _,p in fish:GetChildren() do
        p.Size*=1.96
        p.CFrame=C(0,18.22,1.96)*R(0,39,12)*(p.CFrame+p.CFrame.Position*.96)
    end
    for _,k in {-1,1} do
        for j=1,3 do
            B(m,"Spray",k*(4.13+j*1.36),14.61+.75*(3-j),3,1,5.77-j,1.18,j==2 and cream or mint,nil,nil,true,R(0,0,-k*(12+j*17)),"Orb")
        end
    end
    for j=-2,2 do
        local x=j*5
        W.studs(B(m,"Circle step",x,.1,-3.6,4.98,.41,2.45,gold))
    end
    W.studs(B(m,"Doormat",0,.078,-7.16,17,.16,5.08,"26D66A"))
    for _,k in {-1,1} do
        B(m,"Arrow",k*1.09,.18,-7.12,3.1,.035,.65,cream,nil,nil,true,R(0,k*36,0))
    end
end
local function roof(parent)
    local m=new("Model",parent,"Crown")
    local root=B(m,"Keystone",0,0,0,.1,.1,.1,navy,nil,1,true)
    m.PrimaryPart=root
    B(m,"Lintel",0,.18,17,69,1,35.8,navy,"WoodPlanks")
    B(m,"Fascia",0,.92,17,69.6,.66,36.1,cream)
    W.studs(B(m,"Accent",0,1.78,17,68.8,1.16,35.5,teal))
    W.studs(B(m,"Coping",0,2.65,17,67,.61,33.6,cream))
    for _,k in {-1,1} do
        for _,z in {.2,33.6} do
            B(m,"Cap",k*33.35,2.24,z,1.69,2.42,1.62,gold)
            B(m,"Button",k*33.35,3.63,z,.44,1.3,1.3,cream,nil,nil,true,R(0,0,90),"Cylinder")
        end
    end
    for _,x in {-26,16,28} do
        M.star(m,C(x,1.87,-1.11)*R(0,180,0),.91,gold,cream)
    end
    W.ring(m,-5,2,-2,2.06,1.04)
    B(m,"Seal",-5,2,-2.07,.79,3.52,3.52,navy,nil,nil,true,R(0,90,0),"Cylinder")
    for j=-2,2 do
        B(m,"Sound wave",-5+j*.51,2,-2.56,.3,2.64-math.abs(j)*.89,.27,mint,nil,nil,true,R(0,0,-16))
    end
    return m
end
local function plaza(port)
    local m=new("Model",port,"Promenade")
    B(m,"Sea",0,-3.4,-100,1400,2,1200,"0497DC")
    B(m,"Sand",0,-3.02,1,524,4.98,91,"FFC561","Sand")
    W.studs(B(m,"Lawn",0,-.33,1,520,.55,88,"72D534"))
    B(m,"Quay",0,-.3,-37,519,.63,13,"FFCB72","Sand")
    B(m,"Deck edge",0,-.77,-43.4,520,1.81,.67,wood,"WoodPlanks")
    B(m,"Walkway",0,-.16,-20.4,516,.41,15.8,"D52B4B","Fabric")
    M.path(m,"Coral carpet",C(0,.095,-20.4),516,15.8,130,4,"F33152","FF4556")
    for _,z in {-34.78,-5.11} do
        M.path(m,"Meadow",C(0,-.019,z),512,10,128,2,"7EDA31","69CC2B")
    end
    for _,k in {-1,1} do
        local z=-20.4+k*8.27
        B(m,"Sun stripe",0,-.081,z,516,.29,.77,gold)
        B(m,"Piping",0,.002,z+.51*k,516,.16,.24,cream)
        for i=-21,21 do
            local x=12*i
            B(m,"Curb",x,.046,z+k*1.54,11.96,.39,1.72,i%2==1 and "DDEBFF" or "F9FBFF")
        end
    end
    for i=-13,13 do
        if i~=0 then
            local x=19*i
            for _,k in {-1,1} do B(m,"Chevron",x,.19,-20.4+k*1.14,.53,.066,3.13,"FF7F78",nil,nil,true,R(0,k*44,0)) end
        end
    end
    for i=-2,2 do
        W.studs(B(m,"Dock link",i*95,.07,-37,18,.24,13,"ECD7AB"))
    end
    W.extras(port)
end
local function leaderboard(port)
    local m=new("Model",port,"Hall of Fame")
    W.studs(B(m,"Stage",-199,.52,13,62,1.17,25,teal))
    for i,n in ipairs({"Followers","Likes"}) do
        local x=-199+(i-1.5)*28.5
        local board=W.sign(m,n,n,x,10,9,24,16,navy)
        board.Lettering.Title.Text="   "..string.upper(n).."   "
        board.Lettering.Title.TextColor3=T.r.Color3.fromHex(i==1 and "FFD442" or "66FFDD")
        local seat=B(m,"Stand",x,2,9,6,2.23,2,cream)
        prompt(seat,n,"See ranks","Harbour records")
    end
    W.sign(m,"Title","HARBOUR RECORDS",-199,21,9,48,4,"8253EB")
end
return function(work,ss,count)
    local port=new("Model",work,"Harbour")
    local plots=new("Folder",port,"Plots")
    plaza(port)
    leaderboard(port)
    local crown=roof(ss)
    local deck=H.floor(ss,1)
    prompt(deck.Expand,"Upgrade","View floors","Aquarium")
    H.floor(ss,2)
    H.steps(ss)
    for i=1,count do
        local x=(i%2==0 and -1 or 1)*(52+math.floor((i-1)/2)*74)
        local plot=new("Model",plots,"Plot"..i)
        local accent=({"148AF5","FD7054","8159FD","03BC88","ED51A6"})[i]
        plot:SetAttribute("Accent",accent)
        B(plot,"Marker",x,0,1,.2,.2,.2,navy,nil,1,true)
        for _,asset in {deck,crown} do
            local clone=asset:Clone()
            shift(clone,x,asset==deck and 0 or 12,1)
            for _,p in clone:GetDescendants() do
                if p.Name=="Accent" then p.Color=T.r.Color3.fromHex(accent) end
            end
            clone.Parent=plot
        end
        W.palm(port,x+36.5,-3,i,1.12)
        for j=-1,1 do W.studs(B(plot,"Paver",x-5,.017,-5.36+j*3.3,10,.191,3.22,cream)) end
        for _,k in {-1,1} do
            for j=1,4 do
                B(plot,"Flower",x-5+k*(5.74+j*.6),.77,-6+math.sin(j*2.7),.9,1.5,.96,j%2==1 and gold or red,nil,nil,true,R(0,0,j*14),"Orb")
            end
        end
    end
    kiosk(port)
    W.palm(port,15,1,13,1.26)
    W.palm(port,-15,1,21,1.13)
    for i=1,#A.waters do
        local x=({0,95,-95,190,-190})[i]
        H.dock(port,i,x)
        shift(port["Jetty"..i],0,0,-21)
        local jetty=port["Jetty"..i]
        Coast.inlet(jetty,x,i)
        for _,k in {-1,1} do
            W.palm(jetty["Reef pass"]["Lagoon falls"],x+k*10,-157,i*2+k,k==1 and 1.1 or .82)
        end
        for _,part in jetty["Reef pass"]["Lagoon falls"]:GetChildren() do
            if part.Name=="Coconut palm" then shift(part,0,20.88,0) end
        end
        -- A sculpted local catch marks every dock, including before a player has filled a tank.
        local id=({3,7,12,20,25})[i]
        local specimen=require("./Bestiary")(jetty,A.list[id])
        local dir=i%2==0 and -1 or 1
        local heading=C(x,16.76,-50)*R(-A.list[id].tilt,-dir*A.list[id].turn,-7)
        for _,p in specimen:GetChildren() do
            p.Size*=1.31
            p.CFrame=heading*(p.CFrame+p.CFrame.Position*.31)
        end
        specimen.Name="Dock mascot"
        for _,k in {-1,1} do
            B(jetty,"Foam",x+4.35*k,13.53,-50,1.13,3.84,1.24,cream,nil,nil,true,R(0,0,-k*44),"Orb")
            B(jetty,"Foam",x+5.47*k,14.87,-50,.71,.72,.71,mint,nil,nil,true,nil,"Orb")
        end
    end
    for i=-8,8 do
        local x=i*41
        local y=18+(i*i)%20
        B(port,"Cay",x,0,-172,55,y,48,"387D93","Slate",nil,true,nil,"Orb")
        B(port,"Moss",x,y*.33,-172,46,y*.6,44,"49B89A","Grass",nil,true,nil,"Orb")
        for j=1,3 do B(port,"Cloud",x+6*j,40+4*(i%4),-194,25,6+j,14,"FFFFFF",nil,nil,true,nil,"Orb") end
    end
    for i=1,23 do
        local x=i*22-260
        for j=1,3 do
            B(port,"Cumulus",x+j*6,24+math.sin(i*11)*8+j,86,18,4+j*1.6,10,cream,nil,nil,true,nil,"Orb")
        end
    end
    for _,x in {-51,51} do
        local tower=new("Model",port,"Beacon")
        for j=1,6 do
            B(tower,"Stripe",x,j*4-4,-120,4,13-j*.81,13-j*.81,j%2==0 and cream or red,"Brick",nil,false,R(0,0,90),"Cylinder")
        end
        for _,j in {23,29} do B(tower,"Gallery",x,j,-120,1.2,12,12,navy,nil,nil,false,R(0,0,90),"Cylinder") end
        B(tower,"Lamp",x,26,-120,5.6,6.8,6.8,"FFE895","Neon",nil,true,R(0,0,90),"Cylinder")
        B(tower,"Roof",x,30,-120,10,4,10,red,nil,nil,true,nil,"Orb")
    end
    new("SpawnLocation",port,"Start",{CFrame=C(0,.25,-26)*R(0,180,0),Size=V(7,.25,5),Neutral=true,
        Anchored=true,CanCollide=false,Transparency=1,Duration=0})
    return port
end
