local T=require("./Tools")
local H=require("./Harbour")
local Kit=require("./StudioKit")
local new,P,V,C,R,L=T.new,T.part,T.V,T.C,T.rot,T.label
local B,S=H.block,H.plaque
local navy,white,red,gold,wood,sea,mint="142653","FFFAE8","FA4548","FFB925","BA6338","117CD8","43F8DC"
local W={}
local function studs(p)
    p.TopSurface=T.r.Enum.SurfaceType.Studs
    return p
end
function W.ring(m,x,y,z,r,s)
    for i=0,11 do
        local q=i*math.pi/6
        B(m,"Buoy",x+math.cos(q)*r,y+math.sin(q)*r,z,s,r*.57,s,i%3==0 and white or red,nil,nil,true,R(0,0,i*30))
    end
end
function W.sign(m,n,text,x,y,z,w,h,col,back)
    local face=back and 1 or -1
    B(m,"Sign shadow",x,y-.13,z,w+.65,h+.74,.67,navy,nil,nil,true)
    B(m,"Sign trim",x,y,z+.21*face,w+.34,h+.42,.53,white,nil,nil,true)
    local p=S(m,n,text,x,y,z+.38*face,w,h,col,back and "Back" or "Front")
    return p
end
function W.palm(m,x,z,seed,scale)
    local group=new("Model",m,"Coconut palm")
    local foot=C(x,0,z)*R(0,seed*73,0)
    local function part(n,cf,w,h,l,c,style)
        local q=cf+cf.Position*(scale-1)
        return P(group,n,V(w,h,l)*scale,foot*q,c,nil,nil,true,style)
    end
    for i=0,4 do
        local u=i*.24
        part("Bark",C(i*u*.38,1.26+i*2.22,0)*R(0,0,-i*4.15)*R(0,0,90),2.65,2.05-i*.17,2.05-i*.17,i%2==0 and "98512F" or "B16736","Cylinder")
    end
    local head=C(1.72,11,0)
    for i=0,8 do
        local a=head*R(0,i*40+seed,0)*R(0,0,i%2==0 and 22 or 4)
        local col=({"24AF53","80E325","15A66C"})[i%3+1]
        part("Leaf",a*C(1.99,0,0),4.61,.65,2.67,col)
        part("Bend",a*C(4,0,0)*R(0,0,-31)*C(1.29,0,0),3.14,.55,2.19,col)
        part("Tip",a*C(6.18,-1.38,0)*R(0,0,-65)*C(.9,0,0),2,.44,1.3,col)
        part("Vein",a*C(1.96,.34,0),4.06,.08,.2,"BCF145")
    end
    for i=1,3 do part("Fruit",head*R(0,120*i,0)*C(1,-.88,0),1.56,1.78,1.6,"B9602B","Orb") end
end
function W.boat(m,x,z,angle,color)
    local boat=new("Model",m,"Catboat")
    local pose=C(x,-1.94,z)*R(0,angle,0)
    local function add(n,cf,w,h,l,c,k) return P(boat,n,V(w,h,l),pose*cf,c,nil,nil,true,k) end
    add("Keel",C(0,.53,0),13,1.86,6.34,navy)
    add("Hull",C(0,1.56,0),14.3,1.42,7.1,color)
    add("Gunwale",C(0,2.32,0),14.6,.36,7.44,white)
    add("Deck",C(0,2.53,0),13,.14,6.3,"EFA756")
    for _,k in {-1,1} do
        local bow=T.r.CFrame.fromMatrix(V(8.54,1.24,1.76*k),V(0,-k,0),V(0,0,k),V(-1,0,0))
        add("Prow",bow,2.22,3.53,3.18,color,"Wedge")
        add("Rim",bow+V(0,1.13,0),.33,3.58,3.24,white,"Wedge")
        for i=-1,1 do
            add("Porthole",C(i*4,1.55,k*3.6)*R(0,90,0),.19,.94,.94,navy,"Cylinder")
            add("Window",C(i*4,1.55,k*3.74)*R(0,90,0),.12,.66,.66,mint,"Cylinder")
        end
    end
    add("Mast",C(.81,10,0),.38,16,.38,wood)
    add("Boom",C(-2.8,4.24,0),8,.31,.31,wood)
    add("Main",C(-3,10.51,0)*R(0,90,0),.25,12.5,7.41,white,"Wedge")
    add("Jib",C(3.57,9.3,0)*R(0,-90,0),.25,9.4,4.98,color,"Wedge")
    add("Emblem",C(-1.76,8.88,0)*R(0,90,0),.36,3.44,3.44,color,"Cylinder")
    add("Pennant",C(-.55,17.95,0),2.95,1.54,.24,gold)
    for i=1,4 do
        add("Wake",C(-4-i*2.8,-.03,(-1)^i*3.6),5,.13,.36,white,"Orb")
    end
end
function W.extras(port)
    local scene=new("Model",port,"Seafront")
    for i=-2,2 do
        local x=i*95
        W.boat(scene,x+26,-56,21+i*9,({red,sea,"FA493D","894AFF","14BF84"})[i+3])
        local m=new("Model",scene,"Tackle stand")
        W.palm(m,x-21,-39,i,.9)
        B(m,"Crate",x-12,1.25,-36,4,2.5,4,"CC8243","Wood")
        for _,k in {-1,1} do B(m,"Strap",x-12,1.25,-36+k*1.36,4.14,2.57,.38,navy) end
        W.ring(m,x-12,2.34,-33.79,1.42,.76)
        B(m,"Post",x+12,2.5,-36,.65,5,.7,wood)
        W.sign(m,"Gear","RODS",x+12,4.77,-35.58,6.63,1.98,"FE9518",true)
        local chest=Kit.place(m,"Chest",C(x+12,.12,-32.42)*R(0,175,0),.84)
        new("ProximityPrompt",chest:GetChildren()[1],"Equipment",{ActionText="Upgrade rods",ObjectText="Tackle stand",RequiresLineOfSight=false,MaxActivationDistance=10})
        for _,k in {-1,1} do
            local u=x+28*k
            for a=1,3 do
                local shrub=Kit.place(scene,"Tree",C(u+a*2,0,-42+a)*R(0,15*a,0),.55+a*.06)
                shrub.Name="Hedge"
            end
        end
    end
    for i=1,27 do
        local x=i*18-252
        local h=17+math.sin(i*13.4)*10
        local col= i%2==0 and "54C744" or "37B858"
        B(scene,"Cliff",x,h/2-4,61,23,h+3,26,"B77B4A",nil,nil,false,R(0,i*23,0))
        studs(B(scene,"Turf",x,h-1,61,24,3,27,col,nil,nil,false,R(0,i*23,0)))
        Kit.place(scene,"Tree",C(x,h,58)*R(0,i*23,0),1.55+(i%3)*.58)
    end
end
W.studs=studs
return W
