-- A private camera track for one cast. The server supplies both timestamps and the catch.
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local function unit(x) return math.clamp(x,0,1) end
local function ease(x) x=unit(x) return x*x*(3-2*x) end
local function segment(p,a,b,r)
    local delta=b-a
    p.Size=V(r,r,math.max(.02,delta.Magnitude))
    if delta.Magnitude<.005 then p.CFrame=C(a) return end
    local z=delta.Unit
    local x=(math.abs(z.Y)>.99 and V(0,0,1) or V(0,1,0)):Cross(z).Unit
    p.CFrame=CFrame.fromMatrix((a+b)*.5,x,z:Cross(x),z)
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
return function(A,b,char,center,rod,prop,pose,sets,scene,outline)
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
        local base=C(pos)*R(.14,angle*.53,angle)
        bait.Size=V(.72,.72,.72)*scale
        band.Size=V(.55,.55,.55)*scale
        local function localPt(x,y) return (base*C(x*scale,y*scale,0)).Position end
        segment(line,pos,top,.043)
        bait.CFrame=C(pos)
        band.CFrame=C(localPt(0,-.22))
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
    -- The Sunshaft bridges the splash to the first set. Every additional set
    -- spans exactly 24 studs, including the last set's removable garden.
    local function floorY(i) return -18-i*24 end
    local trench=Instance.new("Folder")
    trench.Name="Reef canyon"
    local function borrow(name,i)
        local m=sets:WaitForChild(name):Clone()
        m:PivotTo(C(center.X,floorY(i),center.Z))
        m.Parent=trench
    end
    borrow("Sunshaft",0)
    for i=1,d.water do borrow("Level"..i,i) end
    borrow("Garden"..d.water,d.water)
    trench.Parent=scene
    local lens=Instance.new("DepthOfFieldEffect")
    lens.Name="Reel focus"
    lens.InFocusRadius=6
    lens.NearIntensity=.08
    local function shot(cam,eye,aim,fov,roll,blur)
        if lens.Parent~=cam then lens.Parent=cam end
        lens.FocusDistance=(eye-aim).Magnitude
        lens.FarIntensity=blur or .1
        cam.FieldOfView=fov
        cam.CFrame=CFrame.lookAt(eye,aim)*R(0,0,roll or 0)
        cam.Focus=C(aim)
    end
    local spray,bubbles,shoal,rays,sparks={},{},{},{},{}
    local crest={}
    for i=1,24 do
        local seg=prop(i%2==0 and "FFFFFF" or "B4FFFA",V(1,.1,.26))
        seg.Name="Foam ring"
        seg.Transparency=1
        crest[i]=seg
    end
    local function wave(age,size)
        local u=unit(age/.84)
        local radius=1.33+size*(1-(1-u)^2)
        for i,p in ipairs(crest) do
            p.Transparency=(u==0 or u>=1) and 1 or .085+.915*u*u
            if u>0 and u<1 then
                p.CFrame=C(surface+V(0,.17+.22*(1-u)*sin(i*9),0))*R(0,pi*i/12+u*.23,0)*C(0,0,radius)
                p.Size=V(radius*(.165+.024*(i%4)),.15+.19*(1-u),.17+.39*(1-u))
            end
        end
    end
    for i=1,28 do
        local p=prop(i%3==0 and "42D6FF" or "F3FFFF",V(.15,.15,.15))
        local mesh=Instance.new("SpecialMesh")
        mesh.MeshType=Enum.MeshType.Sphere
        mesh.Parent=p
        p.Transparency=1
        spray[i]=p
    end
    for i=1,44 do
        local r=.058+.046*(i%6)
        local p=prop("D5FFFF",V(r,r,r),true)
        p.Transparency=.38+.085*(i%4)
        p.Parent=trench
        bubbles[i]=p
    end
    for i=1,4 do
        local beam=prop("BBFEFF",V(i%2==0 and 1.47 or 3.54,57,.07))
        beam.Transparency=.925
        beam.Parent=trench
        rays[i]=beam
    end
    for i=1,9 do
        local fish=prop(i%2==0 and "034679" or "124D8B",V(.87,.34,.23))
        local mesh=Instance.new("SpecialMesh")
        mesh.MeshType=Enum.MeshType.Sphere
        mesh.Parent=fish
        local fin=prop("4BEBEB",V(.1,.48,.33))
        fin.Shape=Enum.PartType.Wedge
        local dot=prop("D9FFFF",V(.088,.088,.088),true)
        for _,p in {fish,fin,dot} do p.Parent=trench end
        table.insert(shoal,{fish,fin,dot})
    end
    -- Run once per splash with the real time since contact, including missed frames.
    local function splash(time,size)
        for i,p in ipairs(spray) do
            local u=unit((time-.017*(i%5))/(.47+.064*(i%7)))
            local r=size*(.32+u*(.92+i%5*.43))
            local rise=4*u*(1-u)*size*(.72+i%6*.27)
            local a=i*2.399
            local width=size*(.105+i%4*.037)
            p.Size=V(width,width,width*(1.8+2*(1-u)))
            local pos=surface+V(cos(a)*r,rise,sin(a)*r)
            p.CFrame=CFrame.lookAt(pos,pos+V(cos(a),2.76-5*u,sin(a)))
            p.Transparency=u==0 and 1 or u*u
        end
    end
    local jaw=outline.Adornee:GetAttribute("Bite")
    local mouth=R(math.rad(-d.tilt),math.rad(-d.turn),0)*jaw
    local yaw=0
    local cachedTip
    local freed,hidden=false,false
    local function releaseRod()
        if freed then return end
        freed=true
        arm()
        rod:Destroy()
    end
    local function hide()
        if hidden then return end
        hidden=true
        releaseRod()
        trench:Destroy()
        outline.FillTransparency=1
        light.Enabled=false
        for _,p in hook do p.Transparency=1 end
        for _,p in {line,bait,band} do p.Transparency=1 end
    end
    local function release()
        hide()
        lens:Destroy()
    end
    local function frame(cam,t,size)
        local elapsed=t-b.begin
        local ratio=math.max(1,size.Y/size.X)
        if elapsed<A.throw then
            local wind=ease(elapsed/.55)
            local snap=ease((elapsed-.55)/.32)
            local flight=unit((elapsed-.84)/(A.throw-.84))
            local hand=arm(.21+2.65*wind-1.45*snap) or from+V(1.25,.3,-1.35)
            local grip=C(hand)*R(-.75+1.28*wind-1.82*snap,0,0)
            rod:PivotTo(grip*R(0,0,pi/2))
            local tip=(grip*C(0,4.36,0)).Position
            if not cachedTip or flight==0 then cachedTip=tip-V(0,1.1,0) end
            local pos=cachedTip:Lerp(surface,flight)+V(0,24*flight*(1-flight),0)
            lure(pos,tip,.15*sin(elapsed*8),.76)
            if flight<.11 then
                -- Start on the casting arm. Move towards the shoulder as the rod flexes.
                local arc=ease(elapsed/.95)
                local eye=from+V((7.7-2.6*arc)*ratio,2.15+1.5*arc,(3.4+4.8*arc)*ratio)
                shot(cam,eye,from+V(.62,1.62,-.3-1.4*arc),55+5*snap,-.04*wind,.2)
            else
                -- Cut on the snap to the lure's path. Ease down to skim the surface.
                local q=ease((flight-.11)/.89)
                local eye=pos+V(2.73-2.12*q,1.14+2.38*q,4.7-1.57*q)
                shot(cam,eye,pos+V(0,-.34,-.53),62+12*q,.072*sin(q*pi),.12)
            end
            splash((flight-.946)*1.8,1.32)
            wave((flight-.946)*1.8,4)
            return "cast",0,flight
        end
        releaseRod()
        local progress=math.clamp((elapsed-A.throw)/A.sink,0,d.water)
        local index=math.clamp(math.floor(progress+.48),1,d.water)
        local reveal=unit((t-b.cast+A.reveal)/A.reveal)
        local brake=ease((progress-d.water+.58)/.58)
        local entry=ease(progress*4.5)
        local anchor=V(center.X,floorY(progress)+10.5*(1-entry),center.Z)
        for j,beam in ipairs(rays) do
            beam.CFrame=C(anchor+V((j-2.5)*5.1+sin(t*.42+j),0,-8-.41*j))*R(0,0,.31)
        end
        for i,school in ipairs(shoal) do
            local sign=i<=5 and 1 or -1
            local swim=(elapsed*1.85+i*1.2)%18-9
            local pos=anchor+V(sign*swim,(i<=5 and 3.12 or -3.85)+.57*sin(2.22*t+i*2),-5-i%3)
            school[1].CFrame=C(pos)*R(0,.23*sin(t*6+i),.08)
            school[2].CFrame=C(pos-V(.45*sign,0,0))*R(0,-sign*pi/2,0)
            school[3].CFrame=C(pos+V(.22*sign,.04,.118))
        end
        for i,p in ipairs(bubbles) do
            local x=sin(i*78)*9+.18*sin(t+i)
            local y=((i*3.71+elapsed*1.56-anchor.Y)%19)-9
            p.CFrame=C(anchor+V(x,y,i%10-6))
        end
        local bite=ease(reveal/.58)
        local show=ease((reveal-.36)/.33)
        local pos=anchor+V(.37*sin(elapsed*3),.75+.13*sin(t*2),0):Lerp(
            mouth+V(0,.62+.12*sin(t*2),.29),bite)
        lure(pos,pos+V(.43*sin(t*3),32,0),.16*sin(t*3),1.7-.86*bite)
        local chase=1-brake
        local zoom=(6.5+5.55*bite+1.32*show)*ratio
        zoom=math.max(zoom,12.6*show*math.min(1.67,622/size.Y))
        local eye=anchor+V(1.53*sin(3*progress)*chase+(.67+1.87*show)*bite,
            .71+chase*(1.9+4.5*entry)+.88*show,zoom+.97*chase)
        local aim=anchor+V(0,-.24-.85*chase-.25*show,0)
        shot(cam,eye,aim,62+10*chase-16*show-5*sin(pi*show),.058*sin(progress*4)*chase,.075+.17*show)
        outline.FillColor=Color3.fromHex("081538")
        outline.FillTransparency=show
        local shift=V(-16*(1-bite),.1-1.4*(1-bite),-3.43*(1-bite))
        if reveal>0 then
            pose(C(anchor+shift)*R(0,yaw-.42*(1-bite),0),t,"reveal")
        end
        return progress<d.water and "sink" or t<b.cast and "show" or "reel",index,progress
    end
    local function breach(cam,t,size,fight,phase,offset)
        local age=t-fight.start+2.25
        local rise=unit(age/.83)
        local splashAge=age-.12
        local y=-5.8*(1-rise)^2+2.11*sin(pi*rise)
        local cost=math.max(1,size.Y/size.X,math.min(1.7,610/size.Y))
        local impact=math.exp(-(phase*6)^2)
        local rot=.26*sin(t*.88)+.48*(1-rise)
        local distance=14.5*cost+1.2*impact
        local eye=center+V(sin(rot)*distance,2.49*rise+.51,cos(rot)*distance)
        local target=center+V(0,-.53+.53*y+.48*impact,0)
        local shake=.023*sin(45*phase)*impact
        shot(cam,eye,target,49-4*rise+3*impact,shake,.22)
        local impactAge=age<1.36 and splashAge or phase<=0 and -phase or 1
        wave(impactAge,age<1.36 and 7.6 or 5.3)
        splash(impactAge,age<1.36 and 2.36 or 1.72)
        pose(C(center+V(offset,y,0))*R(0,yaw,.38*(1-rise)),t,"fight",phase)
    end
    local function victory(cam,t,size,age,kept)
        local u=unit(age/A.encore)
        local push=ease(u*2.65)
        local turn=ease(u*1.25)
        local ratio=math.max(1,size.Y/size.X,math.min(1.52,540/size.Y))
        local distance=(16-4*push+.72*u)*ratio
        local angle=-.34+.96*turn
        local target=center+V(0,1.1+1.45*push,0)
        local eye=target+V(sin(angle)*distance,1.7-1.98*turn,cos(angle)*distance)
        shot(cam,eye,target,48-4*push,.042*sin(u*2*pi),.37)
        local pos=center+V(0,1.87*push+1.32*sin(pi*unit(u*2.6)),0)
        pose(C(pos)*R(0,yaw+angle*.56,.15*sin(pi*u)),t,"reveal")
        splash(age,2.45)
        wave(age,8)
        outline.OutlineColor=Color3.fromHex(A.colors[d.tier])
        if not kept then return end
        if #sparks==0 then
            for i=1,34 do
                local p=prop(({A.colors[d.tier],"FFCE39","FFFFFF","5AF9DD"})[i%4+1],V(.18,.45,.088))
                p.Name="Celebration"
                table.insert(sparks,p)
            end
        end
        for i,p in ipairs(sparks) do
            local a=i*2.4
            local k=unit(u*1.14-i%4*.037)
            local radius=2.6+6.4*k
            local y=-1+(6+i%5)*4*k*(1-k)-2*k
            p.CFrame=C(center+V(cos(a)*radius,y,sin(a)*radius))*R(i+8*k,15*k,a+10*k)
            p.Transparency=k==0 and 1 or ease((k-.62)/.3)
        end
    end
    return {frame=frame,hide=hide,release=release,breach=breach,victory=victory}
end
