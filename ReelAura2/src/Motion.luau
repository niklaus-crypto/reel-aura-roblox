-- Pose individual native parts relative to a stable root. All motion is client-side.
local sin,cos,pi=math.sin,math.cos,math.pi
local C,R=CFrame.new,CFrame.Angles
local function bind(model,d)
    local root=model.PrimaryPart
    local parts={}
    for _,p in model:GetChildren() do
        if p:IsA("BasePart") and p~=root then
            local cf=root.CFrame:ToObjectSpace(p.CFrame)
            table.insert(parts,{p,cf,p.Size,p:GetAttribute("Motion") or 0,math.sign(cf.Z)})
        end
    end
    local last=1
    local lastBlink=1
    return function(origin,time,mode,phase)
        local f=time*2.65
        local kind=d.kind
        local swell,attack,wind=1,0,0
        local shift=C(0,.22*sin(f),0)*R(.05*cos(f),.17*sin(f*.61),.045*sin(f))
        if mode=="tank" then
            local glide=(kind=="ray" or kind=="squid" or kind=="crab") and .16 or .43
            shift=C(.54*sin(f*.35),0,glide*cos(f*.35))*R(0,glide*.52*cos(f*.35),0)*shift
            if kind=="crab" then shift*=R(0,1.49,0) end
        else
            -- Phase is seconds before the next impact. Negative during recovery.
            local q=phase or 10
            wind=math.clamp(1-q,0,1)*math.clamp(1+q*3,0,1)
            attack=math.exp(-((q+.04)*4)^2)
            if kind=="puff" then
                swell+=.30*wind
                shift=C(-wind*.65+attack*2,0,-attack*1.45)*shift
            elseif kind=="ray" then
                shift=C(-2.6*wind+4.6*attack,.45*wind,0)*R(.6*wind-1.1*attack,0,.25*wind)*shift
            elseif kind=="leviathan" then
                shift=C(0,-1.5*wind+3.1*attack,0)*R(0,0,.5*attack)*shift
            elseif kind=="squid" then
                shift=C(0,1.1*wind-2*attack,-attack)*R(0,wind*.8,0)*shift
            elseif kind=="crab" then
                shift=C(1.6*math.sin(f*6)*wind*.35,attack,0)*R(0,0,.25*wind)*shift
            else
                shift=C(-1.1*wind+3*attack,attack,0)*R(0,.5*wind,.19*attack)*shift
            end
        end
        if kind=="ray" then
            local bank=(mode=="tank" or mode=="clip") and -.39 or .39
            shift*=R(bank+.09*sin(f),0,0)
        elseif kind=="crab" and mode=="clip" then shift*=R(0,1.2,0) end
        local blink=1-.89*math.max(0,1-math.abs((time%4.45)-3.5)*8)
        local bank=.14*sin(f*2.2)+.22*wind
        local flapLeft,flapRight=R(-bank,0,0),R(bank,0,0)
        local tail=C(0,0,.28*sin(f*2))*R(0,.082*sin(f*2),0)
        local pose=origin*shift
        for _,v in parts do
            local p,cf,size,g,side=unpack(v)
            if g==-4 and (swell~=last or blink~=lastBlink) then
                p.Size=Vector3.new(size.X,size.Y*blink,size.Z)*swell
            elseif swell~=last then p.Size=size*swell end
            local localCF=cf+(swell-1)*cf.Position
            if g==-1 then
                localCF=tail*localCF
            elseif g==-2 then
                localCF=(side==1 and flapRight or flapLeft)*localCF
            elseif g>0 then
                local lag=g*.055
                local lift=kind=="leviathan" and 2.3*math.exp(-(((phase or 10)+lag)*5)^2) or 0
                if kind=="squid" then
                    localCF=R(0,.12*sin(f+g),.09*sin(f-g))*localCF
                else
                    localCF=C(0,lift+.18*sin(f*1.7-g*.56),.19*cos(f*1.3-g*.53))*localCF
                end
            end
            p.CFrame=pose*localCF
        end
        last=swell
        lastBlink=blink
    end
end
return bind
