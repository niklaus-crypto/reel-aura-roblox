-- Native convex surfaces, split along the altitude of the longest edge.
-- Local +X is nose, Y is up. Both halves of a vane share a motion group.
local T=require("./Tools")
local V,C,R=T.V,T.C,T.rot
local cf=T.r.CFrame
return function(m)
    local function add(name,color,size,frame,g,shape)
        local p=T.part(m,name,size,frame,color,nil,nil,true,shape)
        if g then p:SetAttribute("Motion",g) end
    end
    local function orb(name,c,x,y,z,w,h,l,rz,ry,rx,g)
        add(name,c,V(w,h,l),C(x,y,z)*R(rx or 0,ry or 0,rz or 0),g,"Orb")
    end
    local function fin(n,c,a,b,d,t,g)
        local ab,ad,bd=(a-b).Magnitude,(a-d).Magnitude,(b-d).Magnitude
        if ab>bd and ab>=ad then a,d=d,a elseif ad>bd then a,b=b,a end
        local edge=(d-b).Unit
        local foot=b+edge*(a-b):Dot(edge)
        local height=(a-foot).Magnitude
        if height<.015 then return end
        local up=(a-foot).Unit
        for _,endPoint in {b,d} do
            local length=(endPoint-foot).Magnitude
            if length>.015 then
                local back=(foot-endPoint).Unit
                add(n,c,V(t,height,length),cf.fromMatrix((a+endPoint)*.5,up:Cross(back),up,back),g,"Wedge")
            end
        end
    end
    local function stroke(n,c,a,b,r,g)
        local dist=(b-a).Magnitude
        if dist<.001 then return end
        add(n,c,V(r,r,dist+r*.64),cf.lookAt((a+b)*.5,b),g,"Orb")
    end
    local function arc(n,c,a,b,d,width,count,g,tip)
        local prev=a
        for i=1,count do
            local t=i/count
            local pt=(1-t)^2*a+2*t*(1-t)*b+t*t*d
            stroke(n,c,prev,pt,width*(1-(1-(tip or .22))*(i-1)/count),g)
            prev=pt
        end
    end
    return orb,fin,stroke,arc
end
