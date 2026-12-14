-- Poses are in the local model frame. Tank visitors and phone viewers see the -Z
-- side. The cast camera is on +Z. Clock values are absolute, including late packets.
local C,R=CFrame.new,CFrame.Angles
local V=Vector3.new
local sin,cos,rad,exp=math.sin,math.cos,math.rad,math.exp
local rates={2.4,2.05,2.36,1.43,1.94,3.55,2,2.93,2.65,1.61,2.81,1.72,3.64,1.47,1.63,3.22,2.1,1.82,2.24,1.72,2.52,2.13,2.66,2.76,1.85}
local function bind(model,d)
    local root=model.PrimaryPart
    local hinge=model:GetAttribute("Hinge")
    local bite=model:GetAttribute("Bite")
    local id=d.id
    local groups={}
    for _,part in model:GetChildren() do
        if part:IsA("BasePart") and part~=root then
            local cf=root.CFrame:ToObjectSpace(part.CFrame)
            local g=part:GetAttribute("Motion") or 0
            if (g==-2 or g==-6) and cf.Z<0 then g-=10 end
            if not groups[g] then groups[g]={} end
            table.insert(groups[g],{part,cf,part.Size})
        end
    end
    local lastSize,lastBlink=1,1
    return function(origin,time,mode,phase)
        local f=time*rates[id]
        local tank=mode=="tank"
        local face=(tank or mode=="clip") and 1 or -1
        local q=phase or 12
        local wind=math.clamp(1-q,0,1)*math.clamp(1+q*3,0,1)
        local hit=exp(-((q+.045)*4.7)^2)
        local toward=face*(90-d.turn)*.57*hit
        local yaw=face*rad(d.turn)+.112*sin(f*.61)+rad(toward)
        local bank=.037*cos(f*.91)
        local pitch=rad(d.tilt*face)
        local swell=1
        local y=.185*sin(f)
        local x,z=0,0
        if tank then
            x=.46*sin(f*.31)
            z=.2*cos(f*.28)
        elseif d.kind=="puff" then
            swell+=wind*(id==23 and .22 or .29)
            x=-.49*wind
            z=-face*hit*1.68
        elseif d.kind=="leviathan" then
            y+=-1.13*wind+2.41*hit
            bank+=.33*hit
            z-=face*hit
        elseif d.kind=="ray" then
            x=-2.64*wind+4.78*hit
            pitch+=face*(.45*wind-.81*hit)
        elseif d.kind=="squid" then
            y+=1.14*wind-1.97*hit
            z-=face*1.58*hit
        elseif d.kind=="crab" then
            x=.49*sin(f*5)*wind
            z-=face*hit*1.63
            y+=.72*hit
        else
            x=-1.04*wind+1.71*hit
            z-=face*1.58*hit
            bank+=.23*hit
        end
        if id==4 then y+=.23*cos(f*2) pitch+=.08*sin(f)
        elseif id==6 then x+=.13*sin(f*2.6) pitch+=.21*hit
        elseif id==7 then yaw+=.19*cos(f)+.44*wind
        elseif id==9 then pitch+=.47*wind
        elseif id==10 then bank+=.089*sin(f*.83)
        elseif id==11 then bank-=.52*wind
        elseif id==12 then pitch+=.11*cos(f)+wind
        elseif id==13 then y+=.055*sin(f*5)
        elseif id==14 then x+=.14*cos(f) y+=.16*cos(f*.69)
        elseif id==15 then bank+=.049*sin(f)-.26*wind
        elseif id==16 then yaw+=.42*wind
        elseif id==17 then yaw+=.14*cos(f)+.89*wind
        elseif id==18 then bank=-.167*hit
        elseif id==19 then y-=.88*wind
        elseif id==20 then pitch+=.15*sin(f)+1.02*wind
        elseif id==21 then bank+=.13*cos(f)
        elseif id==22 then yaw+=.15*sin(f)+.44*hit
        elseif id==23 then y+=.088*sin(f*3)
        elseif id==24 then yaw+=.069*sin(f)+.56*wind
        elseif id==25 then y+=.14*sin(f*.61) yaw+=.42*wind end
        local pose=origin*C(x,y,z)*R(pitch,yaw,bank)
        local wink=1-.87*math.max(0,1-math.abs((time%5.1)-3.77)*8)
        local jaw=.039+.065*sin(f*1.04)+.235*wind-.42*hit
        local wing=.125*sin(f*1.79)+.29*wind-.39*hit
        for g,parts in groups do
            local t=pose
            if g==-1 then
                t*=C(0,0,.13*sin(f*1.42))*R(0,.079*sin(f*1.9),0)
            elseif g==-2 or g==-12 then
                t*=R((g==-2 and -1 or 1)*wing,0,0)
            elseif g==-5 then
                t*=C(hinge*swell)*R(0,0,-jaw)*C(-hinge*swell)
            elseif g==-6 or g==-16 then
                local side=g==-6 and 1 or -1
                t*=C(hit,.21*wind,0)*R(0,side*(.055*sin(f)+.49*hit),-.14*wind)
            elseif g==-7 then
                local pulse=.051*sin(f*1.72)
                if id==12 or id==19 or id==22 then t*=C(bite)*R(.15*sin(f)+hit,0,0)*C(-bite)
                else t*=C(0,pulse*1.3,0) end
            elseif g==-8 then
                t*=R(.12*sin(f*1.3),.052*sin(f*.84),.08*cos(f*1.5))
            elseif g>0 then
                local lag=g*.055
                if id==6 or id==13 then
                    local stride=f*1.7+g*2.69
                    t*=C(.19*sin(stride),.19*math.max(0,cos(stride)),.13*cos(stride))*R(0,.036*cos(stride),0)
                elseif id==2 or id==9 or id==21 or id==22 then
                    local lift=id~=9 and math.min(1,(g-1)/5)*1.38*exp(-((q+lag)*3.95)^2) or 0
                    t*=C(0,lift+.14*sin(f*1.24-.53*g),.22*sin(f*1.62-.53*g))
                elseif id==23 then
                    t*=C(.09*sin(f+g),.15*cos(1.28*f+.7*g),.08*sin(f*1.7+g))
                elseif id==4 or id==7 or id==10 or id==12 or id==14 or id==17 or id==20 or id==25 then
                    local swirl=.073*sin(f*1.2+.73*g)
                    local reach=.074*cos(f*1.21+.81*g)+.19*wind-.28*hit
                    t*=R(swirl,reach,.052*cos(f+g))
                end
            end
            local resize=swell~=lastSize or (g==-4 and wink~=lastBlink)
            for _,entry in parts do
                local p,cf,size=entry[1],entry[2],entry[3]
                if resize then
                    p.Size= (g==-4 and V(size.X,size.Y*wink,size.Z) or size)*swell
                end
                p.CFrame=t*(swell==1 and cf or cf+cf.Position*(swell-1))
            end
        end
        lastSize,lastBlink=swell,wink
    end
end
return bind
