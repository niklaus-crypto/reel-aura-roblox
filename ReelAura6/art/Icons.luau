-- Fixed geometry for miniature ViewportFrames. Also editable in ReplicatedStorage.
local T=require("./Tools")
local Kit=require("./StudioKit")
local new,V,C,R,P=T.new,T.V,T.C,T.rot,T.part
local blue,cream,yellow,ink,red="248AFF","FFFDF5","FFD02D","14244B","F34645"
return function(rs,monsters)
    local icons=new("Folder",rs,"Icons")
    local function model(n) return new("Model",icons,n) end
    local function block(m,pos,size,color,typeName)
        return P(m,"Detail",size,pos,color,nil,nil,true,typeName)
    end
    local fish=monsters["The Gulping Void"]:Clone()
    fish.Name="Fish"
    fish.Parent=icons
    local home=model("Base")
    block(home,C(0,-.5,0),V(4,3.68,3.9),cream)
    for _,j in {-1,1} do
        block(home,C(j*1.1,1.83,0)*R(0,0,-j*32),V(3.12,.73,4.87),red)
        block(home,C(j,1.45,0)*R(0,-90*j,0),V(3.9,1.36,2.08),yellow,"Wedge")
    end
    block(home,C(0,-1.1,-2),V(1.64,2.4,.25),blue)
    block(home,C(.5,-1,-2.21),V(.39,.39,.39),yellow,"Orb")
    local money=model("Sell")
    for i=1,3 do
        local x=(i-2)*1.71
        for j=1,i+1 do
            block(money,C(x,-2.27+j*.72,0)*R(0,0,90),V(.66,2.63,2.63),j%2==1 and yellow or "FF9917","Cylinder")
        end
    end
    block(money,C(.35,0,-1.73)*R(0,90,0),V(.62,3.72,3.72),"FF971C","Cylinder")
    block(money,C(.35,0,-2.09)*R(0,90,0),V(.21,3.3,3.3),yellow,"Cylinder")
    block(money,C(.35,0,-2.3)*R(0,0,45),V(1.68,1.68,.28),cream)
    local gear=Kit.place(icons,"Chest",C(0,-1.62,0),1.12)
    gear.Name="Gear"
    local phone=model("Phone")
    block(phone,C(),V(3.84,5.81,.85),ink)
    block(phone,C(0,.02,-.51),V(3.34,5.24,.22),"28C5FF")
    block(phone,C(0,2.36,-.64),V(1.28,.38,.28),ink)
    for j=-2,2 do block(phone,C(j*.59,0,-.75)*R(0,0,-16),V(.39,2.8-.78*math.abs(j),.32),cream) end
    local pod=model("Pods")
    for i=-1,1,2 do block(pod,C(0,i*2.05,0),V(5.9,.68,4.32),ink) end
    local glass=block(pod,C(),V(5.5,3.48,4),"21E4FB")
    glass.Transparency=.68
    block(pod,C(0,0,1.86),V(5.42,3.48,.32),blue)
    for _,p in fish:GetChildren() do
        local copy=p:Clone()
        copy.Size*=.6
        copy.CFrame=R(0,24,0)*(p.CFrame-p.CFrame.Position*.4)
        copy.Parent=pod
    end
    return icons
end
