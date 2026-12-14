-- Poses are in the local model frame. Tank visitors and phone viewers see the -Z
-- side. The cast camera is on +Z. Clock values are absolute, including late packets.
local C,R=CFrame.new,CFrame.Angles
local V=Vector3.new
local sin,cos,rad,exp=math.sin,math.cos,math.rad,math.exp
local rates={2.4,2.05,2.36,1.43,1.94,3.55,2,2.93,2.65,1.61,2.81,1.72,3.64,1.47,1.63,3.22,2.1,1.82,2.24,1.72,2.52,2.13,2.66,2.76,1.85,3.17,2.31,1.44,2.97,1.86,3.63,1.67,2.47,2.21,1.84}
local function bind(model,d)
    local root=model.PrimaryPart
    local hinge=model:GetAttribute("Hinge")
    local bite=model:GetAttribute("Bite")
    local id=d.id
    local groups={}
    local mut=d.mutation
    -- Add local animated details to a private clone so no materials leak to other catches.
    if mut then
        local count=({9,12,10,7,16})[d.mut]
        for i=1,count do
            local shard=Instance.new("Part")
            shard.Name=mut.name.." · "..i
            shard.Anchored=true
            shard.CanCollide=false
            shard.CanQuery=false
            shard.CanTouch=false
            shard.Material=Enum.Material.Neon
            shard.Color=Color3.fromHex(i%3==0 and mut.base or mut.tone)
            shard.Shape=(d.mut==3 or d.mut==4) and Enum.PartType.Ball or Enum.PartType.Wedge
            local theta=i*math.pi*2/count
            if d.mut==1 then
                shard.Size=V(.27,.76+.53*sin(i*5),.45)
                shard.CFrame=root.CFrame*R(0,-rad(d.turn),0)*C((i-5)*.55,1.99-.038*(i-5)^2,.39*sin(i*4))*R(.13,.1,.32)
            elseif d.mut==2 then
                shard.Size=V(.16,.83+.21*cos(i),.22)
                shard.CFrame=root.CFrame*C((i%6-2.5)*.76,.72*sin(i*4),(i>6 and 1 or -1)*1.27)*R(.2,.15,.73)
            elseif d.mut==3 then
                local r=.314+.17*cos(i)
                shard.Size=V(r,r,r)
                shard.CFrame=root.CFrame*C(cos(theta)*2.72,.52+sin(i*3.9),sin(theta)*1.63)
            elseif d.mut==4 then
                shard.Size=V(.27,.27,.27)
                shard.CFrame=root.CFrame*C(3.02*cos(theta),.47*sin(3*theta),3.02*sin(theta))
            else
                shard.Size=V(.19,.89,.27)
                shard.CFrame=root.CFrame*C(-.86,0,0)*R(theta,0,0)*C(0,2.32,0)
            end
            shard:SetAttribute("Motion",-20-i)
            shard.Parent=model
        end
    end
    for _,part in model:GetChildren() do
        if part:IsA("BasePart") and part~=root then
            local cf=root.CFrame:ToObjectSpace(part.CFrame)
            local g=part:GetAttribute("Motion") or 0
            if (g==-2 or g==-6) and cf.Z<0 then g-=10 end
            if not groups[g] then groups[g]={} end
            table.insert(groups[g],{part,cf,part.Size,part.Color,part.Transparency})
        end
    end
    local lastSize,lastBlink=1,1
    local lastMorph=-1
    return function(origin,time,mode,phase,growth,morph)
        growth=growth or 1
        morph=morph or 1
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
            x=1.13*sin(f*.46)
            z=.34*cos(f*.46)
            yaw+=.13*cos(f*.46)
            y+=.15*sin(f*.65)
            bank+=.051*cos(f)
            swell=.86+.026*((d.size or 1)-1)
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
        elseif id==25 then y+=.14*sin(f*.61) yaw+=.42*wind
        elseif id==26 then pitch+=.45*wind y+=.12*sin(f*2)-.41*wind
        elseif id==27 then bank+=.13*sin(f)-.42*wind
        elseif id==28 then y+=.19*cos(f*2)+.98*wind
        elseif id==29 then yaw+=.62*wind pitch+=.074*sin(f)
        elseif id==30 then pitch+=.48*hit bank+=.12*sin(f)
        elseif id==31 then bank+=.15*sin(f)+.45*hit
        elseif id==32 then y-=1.19*wind
        elseif id==33 then yaw+=.63*wind y+=.16*sin(f)
        elseif id==34 then pitch+=.52*wind-.71*hit
        elseif id==35 then yaw+=.16*sin(f)+.65*wind y+=1.14*hit end
        if not tank and mode~="clip" then swell*=1+((d.scale or 1)-1)*growth end
        local pose=origin*C(x,y,z)*R(pitch,yaw,bank)
        local wink=1-.87*math.max(0,1-math.abs((time%5.1)-3.77)*8)
        local jaw=.039+.065*sin(f*1.04)+.235*wind-.42*hit
        local wing=.125*sin(f*1.79)+.29*wind-.39*hit
        for g,parts in groups do
            local t=pose
            if g<-20 then
                if d.mut==4 then t*=R(.31*sin(f*.45),f*.71,.16)
                elseif d.mut==5 then t*=R(f*.72,0,0)
                else t*=C(0,(d.mut==3 and .51 or .092)*sin(f*2+g),0) end
            elseif g==-1 then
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
                if id==6 or id==13 or id==26 or id==31 or id==32 then
                    local stride=f*1.7+g*2.69
                    t*=C(.19*sin(stride),.19*math.max(0,cos(stride)),.13*cos(stride))*R(0,.036*cos(stride),0)
                elseif id==2 or id==9 or id==21 or id==22 or id==27 then
                    local lift=id~=9 and math.min(1,(g-1)/5)*1.38*exp(-((q+lag)*3.95)^2) or 0
                    t*=C(0,lift+.14*sin(f*1.24-.53*g),.22*sin(f*1.62-.53*g))
                elseif id==23 then
                    t*=C(.09*sin(f+g),.15*cos(1.28*f+.7*g),.08*sin(f*1.7+g))
                elseif id==4 or id==7 or id==10 or id==12 or id==14 or id==17 or id==20 or id==25 or id>=28 then
                    local swirl=.073*sin(f*1.2+.73*g)
                    local reach=.074*cos(f*1.21+.81*g)+.19*wind-.28*hit
                    t*=R(swirl,reach,.052*cos(f+g))
                end
            end
            local resize=swell~=lastSize or (g==-4 and wink~=lastBlink)
            for _,entry in parts do
                local p,cf,size=entry[1],entry[2],entry[3]
                if mut and morph~=lastMorph then
                    if g<-20 then p.Transparency=1-morph
                    elseif g~=-4 and p.Name~="Fang" and p.Name~="Needle" then
                        p.Color=entry[4]:Lerp(Color3.fromHex(p.Name=="Scale" and mut.tone or mut.base),morph*(p.Name=="Scale" and .94 or .49))
                    end
                end
                if resize then
                    p.Size= (g==-4 and V(size.X,size.Y*wink,size.Z) or size)*swell
                end
                p.CFrame=t*(swell==1 and cf or cf+cf.Position*(swell-1))
            end
        end
        lastMorph=morph
        lastSize,lastBlink=swell,wink
        return pose*(bite*swell)
    end
end
return bind
