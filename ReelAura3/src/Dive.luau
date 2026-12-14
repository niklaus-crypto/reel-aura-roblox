-- A private camera track for one cast. The server supplies both timestamps and the catch.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local function unit(x) return math.clamp(x,0,1) end
local function ease(x) x=unit(x) return x*x*(3-2*x) end
local function point(cam,eye,aim)
    cam.CFrame=CFrame.lookAt(eye,aim)
end
local function segment(p,a,b,r)
    p.Size=V(r,r,math.max(.02,(b-a).Magnitude))
    p.CFrame=CFrame.lookAt((a+b)*.5,b)
end
local function armRig(char)
    local shoulder=char and (char:FindFirstChild("RightShoulder",true) or char:FindFirstChild("Right Shoulder",true))
    local hand=char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
    if not shoulder or not shoulder:IsA("Motor6D") or not hand then return function() end end
    local rest=shoulder.C0
    return function(angle)
        if not shoulder.Parent then return end
        if not angle then shoulder.C0=rest return end
        shoulder.C0=C(rest.Position)*R(angle,0,0)*rest.Rotation
        return (hand.CFrame*C(0,hand.Name=="Right Arm" and -.83 or 0,0)).Position
    end
end
local colors={"126E8B","17577E","384887","1E496E","1D214D"}
return function(A,b,char,center,rod,prop,pose)
    local d=A.list[b.id]
    local arm=armRig(char)
    local surface=V(center.X,-2.04,center.Z)
    local from=center+V(0,1.96,24)
    local line=prop("E9FBFF",V(.04,.04,1))
    line.Name="Fishing line"
    local bait=prop("FF6543",V(.54,.54,.54),true)
    local light=Instance.new("PointLight")
    light.Brightness=1.38
    light.Color=Color3.fromHex("FFF2C7")
    light.Range=13
    light.Parent=bait
    local band=prop("FFF1AC",V(.4,.4,.4),true)
    local hook={}
    for i=1,11 do
        hook[i]=prop("FFD780",V(.11,.11,.2))
        hook[i].Name="Golden hook"
        hook[i].Material=Enum.Material.Neon
    end
    local function lure(pos,top,angle,scale)
        local base=C(pos)*R(0,0,angle)
        local function localPt(x,y) return (base*C(x*scale,y*scale,0)).Position end
        segment(line,pos,top,.043)
        bait.CFrame=C(pos)
        band.CFrame=C(localPt(0,-.17))
        local prev=pos
        for i,p in ipairs(hook) do
            local theta=(i-2)*pi/8
            local nextPt
            if i==1 then nextPt=localPt(0,-.89)
            elseif i==11 then nextPt=localPt(-.57,-.68)
            else nextPt=localPt(-.39+.39*cos(theta),-.89-.39*sin(theta)) end
            segment(p,prev,nextPt,.094*scale)
            prev=nextPt
        end
    end
    local background=prop(colors[1],V(185,165,.25))
    background.Name="Water column"
    background.CFrame=C(center.X,-86,center.Z-21)
    local bubbles={}
    for i=1,34 do
        local r=.06+(i%5)*.03
        local p=prop("C0FFFD",V(r,r,r),true)
        p.Transparency=.36+.09*(i%4)
        bubbles[i]=p
    end
    local shoal={}
    local rays={}
    for i=1,5 do
        local beam=prop("93F7FF",V(i%2==0 and 1.35 or 3.2,84,.14))
        beam.Transparency=.937
        rays[i]=beam
    end
    for level=1,d.water do
        local origin=V(center.X,-26-18*level,center.Z)
        local tint=A.waters[level][5]
        for _,side in {-1,1} do
            for i=1,4 do
                local size=3+i
                local rock=prop(i%2==0 and "163358" or "102544",V(size,size,size),true)
                local pt=origin+V(side*(8+1.6*i),-7+1.24*sin(level+i),-4-i)
                rock.CFrame=C(pt)
                for j=1,2 do
                    local kelp=prop(j==1 and tint or "3FABB8",V(.34,1.4+((j+i+level)%4),.31))
                    local leaf=Instance.new("SpecialMesh")
                    leaf.MeshType=Enum.MeshType.Sphere
                    leaf.Parent=kelp
                    kelp.CFrame=C(pt+V(j*.53,1.08+size*.37,0))*R(0,0,j==1 and .28 or -.31)
                end
            end
        end
        for i=1,5 do
            local fish=prop("143356",V(.74,.31,.18))
            fish.CFrame=C(origin+V((-1)^level*(1.2*i+.1),3.6+sin(i*2),-8))*R(0,0,.28)
            local mesh=Instance.new("SpecialMesh")
            mesh.MeshType=Enum.MeshType.Sphere
            mesh.Parent=fish
            local fin=prop("173858",V(.09,.38,.35))
            fin.Shape=Enum.PartType.Wedge
            local dot=prop("7FC6DA",V(.073,.073,.073),true)
            table.insert(shoal,{fish,fin,dot,fish.CFrame.Position,(-1)^level})
        end
    end
    local mouth=({leviathan=3.6,crab=2.05,shark=3.16,puff=2.4,ray=1.94,squid=1.81})[d.kind]
    local cachedTip
    local freed=false
    local function release()
        if freed then return end
        freed=true
        arm()
        rod:Destroy()
    end
    local function hide()
        release()
        light.Enabled=false
        for _,p in hook do p.Transparency=1 end
        for _,p in {line,bait,band} do p.Transparency=1 end
    end
    local function frame(cam,t,size)
        local elapsed=t-b.begin
        local ratio=math.max(1,size.Y/size.X)
        if elapsed<A.throw then
            local wind=ease(elapsed/.47)
            local snap=ease((elapsed-.47)/.32)
            local flight=unit((elapsed-.76)/(A.throw-.76))
            local hand=arm(.21+2.65*wind-1.45*snap) or from+V(1.25,.3,-1.35)
            local grip=C(hand)*R(-.75+1.28*wind-1.82*snap,0,0)
            rod:PivotTo(grip)
            local tip=(grip*C(0,4.36,0)).Position
            if not cachedTip or flight==0 then cachedTip=tip-V(0,1.1,0) end
            local pos=cachedTip:Lerp(surface,flight)+V(0,4.88*sin(pi*flight),0)
            lure(pos,tip,.15*sin(elapsed*8),.58)
            local track=ease((flight-.05)/.84)
            local eye=from+V(10*ratio,3.26,5.45)
            local aim=from+V(.75,1.7,-1.3)
            point(cam,eye:Lerp(pos+V(3.1,3.4,6.4),track),aim:Lerp(pos,track))
            return "cast",0,flight
        end
        release()
        local progress=math.clamp((elapsed-A.throw)/A.sink,0,d.water)
        local index=math.clamp(math.floor(progress+.48),1,d.water)
        local reveal=ease((t-b.cast+A.reveal)/A.reveal)
        local anchor=V(center.X,-26-18*progress,center.Z)
        local tint=Color3.fromHex(colors[index])
        if index<d.water then
            tint=tint:Lerp(Color3.fromHex(colors[index+1]),ease((progress-index)*2))
        end
        background.Color=tint
        for j,beam in ipairs(rays) do
            beam.CFrame=C(anchor+V((j-3)*7+math.sin(t*.42+j),0,-13-j))*R(0,0,.34)
        end
        for i,school in ipairs(shoal) do
            if math.abs(school[4].Y-anchor.Y)<21 then
                local sign=school[5]
                local pos=school[4]+V(sign*((elapsed*1.45)%23-9),.26*sin(elapsed*2.2+i),0)
                school[1].CFrame=C(pos)*R(0,.27*sin(t*6+i),.08)
                school[2].CFrame=C(pos-V(.44*sign,0,0))*R(0,-sign*math.pi/2,0)
                school[3].CFrame=C(pos+V(.19*sign,.04,.076))
            end
        end
        local pos=anchor+V(.34*sin(t*3)*(1-reveal)+mouth*reveal,.73+.17*sin(t*2),0)
        local zoom=(6.8+(6.6-.35*(d.tier-1))*reveal)*ratio
        zoom=math.max(zoom,12*reveal*math.min(1.62,600/size.Y))
        point(cam,anchor+V(1.35*reveal,.48,zoom),anchor+V(0,-.24,0))
        lure(pos,pos+V(.43*sin(t*3),32,0),.15*sin(t*3),1)
        for i,p in ipairs(bubbles) do
            local z=-1-(i%7)
            local x=sin(i*78)*9+.18*sin(t+i)
            p.CFrame=C(anchor+V(x,((i*3.71+t*1.41+progress*18)%19)-9,z))
        end
        pose(C(anchor+V(-34*(1-reveal)^2,-.17,0))*R(0,d.kind=="crab" and -1.31 or -.32,0),t,"reveal")
        return progress<d.water and "sink" or t<b.cast and "show" or "reel",index,progress
    end
    return {frame=frame,hide=hide,release=release}
end
