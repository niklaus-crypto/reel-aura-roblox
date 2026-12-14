local T=require("./Tools")
local A=require("../src/Atlas")
local V,C,R=T.V,T.C,T.rot
local ink,pearl="15253E","FFF7DE"
return function(parent)
    local folder=T.new("Folder",parent,"Rods")
    for i,rod in A.rods do
        local m=T.new("Model",folder,rod[1])
        local color=({"E69B42","5EDDB3","45BEFF","B193FF","FF6B83"})[i]
        local function cylinder(name,x,y,z,l,r,col,angle)
            return T.part(m,name,V(l,r,r),C(x,y,z)*R(0,0,angle or 90),col,"SmoothPlastic",nil,true,"Cylinder")
        end
        local root=cylinder("Grip",0,.54,0,1.08,.235,ink)
        m.PrimaryPart=root
        for j=0,3 do cylinder("Binding",0,.16+.23*j,0,.055,.25,color) end
        cylinder("Seat",0,1.28,0,.41,.205,pearl)
        cylinder("Reel",0,1.22,.23,.42,.49,ink,0)
        cylinder("Spool",0,1.22,.23,.27,.56,color,0)
        cylinder("Blank",0,2.39,0,1.93,.127,color)
        cylinder("Tip",0,4.12,0,1.61,.087,pearl)
        for j=1,4 do
            cylinder("Guide",0,1.58+j*.83,.054,.074,.19,j==4 and color or ink,0)
        end
        for j=1,i do cylinder("Rank",0,1.56+j*.136,0,.061,.15,ink) end
    end
end
