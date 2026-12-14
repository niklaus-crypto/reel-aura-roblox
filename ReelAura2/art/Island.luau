local T=require("./Tools")
local H=require("./Harbour")
local A=require("../src/Atlas")
local new,P,V,C,R,L=T.new,T.part,T.V,T.C,T.rot,T.label
local B,S=H.block,H.plaque
local navy,cream,red,gold,wood,teal,mint="153853","FFF0CD","FF6351","FFBB3E","BA7350","127D86","68EFE6"
local function shift(m,x,y,z)
    for _,p in m:GetDescendants() do
        if p:IsA("BasePart") then p.CFrame+=V(x,y,z) end
    end
end
local function prompt(parent,name,action,object)
    new("ProximityPrompt",parent,name,{ActionText=action,ObjectText=object,RequiresLineOfSight=false,MaxActivationDistance=12})
end
local function tree(parent,x,z,seed)
    local m=new("Model",parent,"Fan palm")
    B(m,"Trunk",x,4,z,1.28,10,1.28,"AC6843","Wood",nil,false,R(0,0,9))
    for i=1,8 do
        local cf=C(x-1,9,z)*R(0,i*45+seed*23,0)*R(0,0,i%2==0 and 24 or -17)
        P(m,"Frond",V(7.6,.78,2.4),cf*C(2.8,0,0),i%2==0 and "68C950" or "30A36B",nil,nil,true,"Orb")
    end
    for i=-1,1 do B(m,"Fruit",x-1+i*.76,8.3,z-.56,1,1.22,1,gold,nil,nil,true,nil,"Orb") end
end
local function kiosk(port)
    local m=new("Model",port,"Exchange")
    for _,x in {-10,10} do
        B(m,"Piling",x,4,4,.7,8,.7,wood)
    end
    B(m,"Wall",0,4,12,21,8,1,teal)
    B(m,"Roof",0,8.2,8,22,.8,11,navy)
    for i=-5,5 do
        B(m,"Awning",i*2,7.47,2.65,2,.46,4.7,i%2==1 and red or cream,nil,nil,true,R(-24,0,0))
        B(m,"Hem",i*2,6.52,.5,2,1,.51,i%2==1 and red or cream,nil,nil,true,nil,"Orb")
    end
    B(m,"Border",0,9.5,2,21,3.1,.53,gold)
    S(m,"Sign","FISH EXCHANGE",0,9.5,1.66,20.55,2.7)
    local p=B(m,"Counter",0,1.6,3.6,19,3.2,2.4,teal)
    prompt(p,"Market","Sell a catch","Fish Exchange")
    B(m,"Top",0,3.25,3.6,20,.32,3.1,cream)
    S(m,"Price","CASH   /   TRADE",0,1.6,2.2,13,1.75,navy)
    for _,k in {-1,1} do
        for j=0,2 do
            B(m,"Crate",k*(5+j*1.7),3.84,4,1.62,.86,2,wood,"Wood")
            for l=-1,1 do B(m,"Buoy",k*(5+j*1.7),4.34,4+l*.58,.9,.85,.8,({mint,gold,red})[j+1],nil,nil,true,nil,"Orb") end
        end
    end
    B(m,"Keeper",0,4.25,5,3.6,2.8,2.8,"A9CEF0",nil,nil,true,nil,"Orb")
    for _,i in {-1,1} do B(m,"Button",i*.62,4.64,3.79,.38,.54,.4,navy,nil,nil,true,nil,"Orb") end
    B(m,"Beak",0,4.22,3.54,1.05,.5,.68,gold,nil,nil,true,nil,"Orb")
    B(m,"Visor",0,5.46,4.5,3.1,.29,2.8,navy,nil,nil,true,nil,"Orb")
    B(m,"Cap",0,5.6,5,2.86,1.15,2.25,cream,nil,nil,true,nil,"Orb")
end
local function roof(parent)
    local m=new("Model",parent,"Crown")
    local root=B(m,"Keystone",0,0,0,.1,.1,.1,navy,nil,1,true)
    m.PrimaryPart=root
    B(m,"Eaves",0,.29,17,69.5,.86,36.2,cream)
    B(m,"Valance",0,.42,-1.44,69.5,.6,.24,red)
    for _,k in {-1,1} do
        B(m,"Tiles",0,1.86,17+k*9.05,69.7,.77,18.6,"268B96",nil,nil,false,R(k*8,0,0))
        for i=-10,10 do
            B(m,"Seam",i*3.41,2.29,17+k*9.05,.16,.14,18.63,"57C7C4",nil,nil,true,R(k*8,0,0))
        end
        B(m,"Finial",k*33.4,3.1,17,1.81,2.32,1.81,gold,nil,nil,true,nil,"Orb")
    end
    B(m,"Ridge",0,3.34,17,70,1.25,1.25,navy,nil,nil,false,nil,"Cylinder")
    B(m,"Roundel",-3,1.52,-1.76,.68,5.15,5.15,gold,nil,nil,true,R(0,90,0),"Cylinder")
    B(m,"Badge",-3,1.52,-2.16,.28,4.6,4.6,navy,nil,nil,true,R(0,90,0),"Cylinder")
    for j=-2,2 do
        B(m,"Tide",-3+j*.64,1.52,-2.4,.36,3.25-math.abs(j)*1.05,.25,mint,nil,nil,true,R(0,0,-16))
    end
    return m
end
return function(work,ss,count)
    local port=new("Model",work,"Harbour")
    local foam=new("Folder",port,"Whitecaps")
    for i=1,150 do
        local x,z=math.sin(i*79)*255,-26-(i*39.25)%122
        B(foam,"Foam",x,-2.03,z,1.8+i%6,.09,.25,i%2==1 and "87E4EC" or cream,nil,.29,true,nil,"Orb")
        if i%4==0 then B(foam,"Foam",x-2,-2.03,z+1,2.5,.08,.21,"99FFF7",nil,.3,true,nil,"Orb") end
    end
    local plots=new("Folder",port,"Plots")
    local plaza=new("Model",port,"Promenade")
    B(plaza,"Sea",0,-3.4,-100,1400,2,1200,"138EAE","SmoothPlastic")
    B(plaza,"Island",0,-2.6,11,540,5,68,"FFE6AA","Sand")
    B(plaza,"Quay",0,-.4,-11,526,.8,22,"FFD79C","Sand")
    B(plaza,"Walkway",0,-.12,-11,523,.32,13,cream,"Concrete")
    for _,z in {-18,-4} do B(plaza,"Tile border",0,-.06,z,523,.25,.65,"52C0BD") end
    for i=-25,25 do
        B(plaza,"Tile",10*i,.05,-11,.11,.035,13,"EAC897",nil,nil,true)
        if i%2==0 then B(plaza,"Compass",10*i,.07,-11,1.55,.04,1.55,teal,nil,nil,true,R(0,45,0)) end
    end
    local crown=roof(ss)
    local deck=H.floor(ss,1)
    prompt(deck.Expand,"Upgrade","View floors","Aquarium")
    H.floor(ss,2)
    H.steps(ss)
    for i=1,count do
        local x=(i%2==0 and -1 or 1)*(51+math.floor((i-1)/2)*72)
        local plot=new("Model",plots,"Plot"..i)
        B(plot,"Marker",x,0,1,.2,.2,.2,navy,nil,1,true)
        local f=deck:Clone()
        shift(f,x,0,1)
        f.Parent=plot
        local top=crown:Clone()
        shift(top,x,12,1)
        top.Parent=plot
        tree(plaza,x+36,2,i)
        tree(plaza,x-18,39,i+1)
    end
    kiosk(port)
    tree(plaza,14,3,3)
    tree(plaza,-14,3,2)
    for i=1,#A.waters do
        local x=({0,95,-95,190,-190})[i]
        H.dock(port,i,x)
    end
    for i=-8,8 do
        local x=i*41
        local y=18+(i*i)%20
        B(plaza,"Cay",x,0,-172,55,y,48,"387D93","Slate",nil,true,nil,"Orb")
        B(plaza,"Moss",x,y*.33,-172,46,y*.6,44,"49B89A","Grass",nil,true,nil,"Orb")
        for j=1,3 do B(plaza,"Cloud",x+6*j,40+4*(i%4),-194,25,6+j,14,"FFFFFF",nil,nil,true,nil,"Orb") end
    end
    for _,x in {-51,51} do
        local tower=new("Model",port,"Beacon")
        for j=1,6 do
            B(tower,"Stripe",x,j*4-4,-101,4,13-j*.81,13-j*.81,j%2==0 and cream or red,nil,nil,false,R(0,0,90),"Cylinder")
        end
        for _,j in {23,29} do B(tower,"Gallery",x,j,-101,1.2,12,12,navy,nil,nil,false,R(0,0,90),"Cylinder") end
        B(tower,"Lamp",x,26,-101,5.6,6.8,6.8,"FFE895","Neon",nil,true,R(0,0,90),"Cylinder")
        B(tower,"Roof",x,30,-101,10,4,10,red,nil,nil,true,nil,"Orb")
    end
    new("SpawnLocation",port,"Start",{CFrame=C(0,.25,-15),Size=V(7,.25,5),Neutral=true,
        Anchored=true,CanCollide=false,Transparency=1,Duration=0})
    return port
end
