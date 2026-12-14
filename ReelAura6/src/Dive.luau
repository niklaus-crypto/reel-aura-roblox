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
    local d=A.look(b)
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
    -- A finite pool shared by the title sequence, strike arcs and contact spray.
    local fx={}
    for i=1,(d.tier>=6 and 72 or 42) do
        local p=prop(d.palette[3],V(.1,.1,.1))
        p.Material=Enum.Material.Neon
        p.Name="Undertow"
        p.Transparency=1
        fx[i]=p
    end
    local function clear()
        for _,p in fx do p.Transparency=1 end
    end
    local function beam(i,u,v,r,col,alpha)
        local p=fx[i]
        p.Color=Color3.fromHex(col)
        p.Transparency=unit(alpha or 0)
        segment(p,u,v,r)
    end
    local function polar(a,r,z) return V(cos(a)*r,sin(a)*r,z or 0) end
    local accent=d.palette[3]
    local mutation=d.mutation
    local tone=mutation and mutation.tone or A.colors[d.tier]
    local epic=d.tier==7
    -- Three cuts with an authored opening pose, a detail shot, then a recoil.
    local function signature(cam,anchor,t,ratio,age,span,show,grow,morph)
        local id=d.id
        local u=unit(age/span)
        local h=1-ease((u-.12)/.43)
        local pop=math.exp(-((u-.56)*13)^2)
        local fade=ease((u-.78)/.22)
        local first=u<.3
        local angle=0
        local off=V(0,0,0)
        local focus=mouth*.62
        local tilt=0
        local spin=0
        if id==26 then
            off=V(-1.3*h,-3*h,2*h) angle=-.84*h tilt=-.32*h
        elseif id==27 then
            off=V(2*h,2*sin(u*12)*h,-1) angle=3.8*h spin=h*3.45
        elseif id==28 then
            off=V(0,4.8*h,0) angle=-2.6*h focus=V(0,-1.24,0) tilt=.4*h
        elseif id==29 then
            off=V(2.7*h,1.69*h,0) angle=.83*h tilt=.34*sin(u*19)*h
        elseif id==30 then
            off=V(0,5*h,-3*h) angle=1.59*h focus=V(.55,1.26,0) spin=-.72*h
        elseif id==31 then
            off=V(0,-.8*h,-5*h) angle=-1.13*h spin=pi*h tilt=.21*sin(27*u)*h
        elseif id==32 then
            off=V(3.4*h,-4.5*h,0) angle=1.21*h tilt=.47*h focus=V(-.65,1.23,0)
        elseif id==33 then
            off=V(-5*h,.52,-7*h) angle=-1.42*h focus=V(1.43,.5,.42) tilt=-.23*h
        elseif id==34 then
            off=V(-1.87*h,-2.66*h,0) angle=.85*h focus=mouth+V(0,1.65,0) spin=.37*h
        elseif id==35 then
            off=V(0,0,-1.68*h) angle=sin(u*11)*.36*h focus=V(.04,.43,0) tilt=-.55*sin(u*9.4)*h
        end
        local s=1+grow*(d.scale-1)
        local pivot=C(anchor+off)*R(0,angle*.54,spin)
        local target=pivot.Position
        local track=ease((u-.43)/.19)
        local r=(first and 13.4-19*u or 6.6+8.5*track)*(1+.75*(s-1))*ratio
        local a=angle+.31*sin(6.28*u)*(1-fade)+.18
        local focal=target+R(0,angle*.54,spin)*focus*((first and .31 or .85)*(1-track))
        local eye=focal+V(sin(a)*r,1.02+1.47*math.sin(u*pi*3),cos(a)*r)
        shot(cam,eye,focal,47+pop*24+(first and 8 or 0),tilt+.04*pop*cos(u*134),.26)
        pose(pivot,t,"reveal",2.4*(.56-u),grow,morph)
        local speed=epic and 1.45 or 1
        local dr=age*speed
        local cut=anchor+V(0,0,-2.1)
        for i=1,48 do
            local n=(i-1)%24
            local theta=pi*n/12
            local z=i>24 and 1 or -1
            local f=(i*.618+dr*.53)%1
            local w=V(0,1,0)
            local p,q
            local thick=.09
            local color=i%3==0 and "FFF6DA" or accent
            if id==26 then
                local v=V(z*5.49,6.2,-1)+V((n%3)*.51,0,0)
                p=v+V(-z*7,-12,0)*f q=p+V(-z*1,-1.65,0)
            elseif id==27 then
                local v=theta+dr*z
                p=polar(v,3.6+f*2,-1+2*z) q=polar(v+.22*z,3.4+f*2,2*z)
            elseif id==28 then
                p=V(cos(theta)*6.6,15*f-7,sin(theta)*3-1)
                q=p+V(.08*sin(dr*2+i),.21+1.31*f,0)
            elseif id==29 then
                p=polar(theta+sin(dr+i)*.34,2+f*6,2*z)
                q=p+polar(theta,.46+f*.92,.32) thick=.11+.16*(1-f)
            elseif id==30 then
                local v=(n-12)*.48
                p=V(z*(4+sin(dr+v*.42)),v+dr%1,0)
                q=p+V(.33*cos(n*pi),.49,.19) thick=.19 color=n%2==0 and "E9B769" or "AC6942"
            elseif id==31 then
                local k=theta+dr*z
                p=polar(k,4.1,.7*z)
                q=polar(k+z*.22,4.61,z) thick=.056+.29*(n%6)/6
            elseif id==32 then
                p=V((n-12)*.56,-5,2*z)
                q=p+V(.82,1+f*4,0) thick=.17+.37*f color=i%2==0 and "71986A" or accent
            elseif id==33 then
                local a=theta*.47
                p=V(cos(a)*5.5*z,5.5*sin(a)-2.3,0)
                q=p+V(.023,-.28-f*1.4,1.4*f) thick=.19
            elseif id==34 then
                local v=theta+.18*dr
                p=polar(v,4.36+.23*z,-1)
                q=polar(v+.27,4.36+.23*z,-1) thick=i>24 and .08 or .31
            else
                local a=theta+z*dr*.74
                local rad=4+.9*sin(theta*3+dr)+.51*z+2*pop
                p=polar(a,rad,1.37*z)
                q=polar(a+.29,rad+.24*sin(3*theta+dr),1.37*z)
                color=z==1 and "BC9AFF" or accent
                thick=.1+.086*sin(theta*6+dr)
            end
            beam(i,cut+p,cut+q,thick,color,.21+.14*sin(dr+i)+fade)
        end
        for i=49,72 do
            local k=i*pi/12+dr*.18
            local z=(i%4)-2
            local r=2.7+track*(2+i%4)
            beam(i,cut+polar(k,r,z),cut+polar(k+.044,r+.2+pop*5,z),.061+.18*pop,tone,.52-pop*.32+fade)
        end
    end
    -- Render-only copy. Copy appearance geometry, never scripts, joints or controllers.
    local avatar={}
    local platform
    local function surfer(poseCF,stagger)
        if not platform then
            platform=prop("127D96",V(4.41,.36,3.96))
            platform.Name="Breaker board"
            local root=char and char:FindFirstChild("HumanoidRootPart")
            if root then
                for _,src in char:GetDescendants() do
                    if src:IsA("BasePart") and src~=root and src.Transparency<1 and src.Archivable then
                        local piece=src:Clone()
                        if not piece then continue end
                        for _,v in piece:GetDescendants() do
                            if not (v:IsA("DataModelMesh") or v:IsA("Decal") or v:IsA("SurfaceAppearance")) then v:Destroy() end
                        end
                        piece.CanCollide=false piece.CanQuery=false piece.CanTouch=false piece.Anchored=true
                        piece.Parent=scene
                        local cf=root.CFrame:ToObjectSpace(src.CFrame)
                        table.insert(avatar,{piece,cf,src.Size})
                    end
                end
            end
        end
        platform.CFrame=poseCF*C(0,-1.94,0)
        for _,a in avatar do
            local v,cf=a[1],a[2]
            v.Size=a[3]*.61
            v.CFrame=poseCF*R(stagger,0,0)*(cf+cf.Position*(-.39))
        end
    end
    -- Path type, lateral sweep, rotation count, crest, ray count. One stroke score per plate.
    local paths={
        {1,1,2,0,1},{2,2,1,3,3},{3,-2,2,.6,2},{4,2,3,4,4},{1,2,1,1,5},
        {2,1,2,4,2},{5,2,2,1,4},{3,1,4,0,5},{2,-2,1,.4,3},{4,-1,1,3,1},
        {6,4,1,1,3},{5,1,4,0,5},{6,-2,2,0,2},{6,-4,1,2,4},{4,1,1,4,2},
        {3,-1,3,.4,3},{1,2,4,3,5},{6,2,1,1,2},{2,3,2,2,4},{3,2,2,0,1},
        {5,-2,3,1,2},{4,2,1,-4,1},{1,1,3,2,4},{2,-3,1,-1,1},{5,2,4,2,5},
        {6,2,2,-1,3},{5,2,5,3,3},{4,-2,3,3,5},{1,2,5,.8,5},{4,1,2,5,3},
        {6,-3,3,3,4},{2,3,1,-3,5},{3,4,1,2,2},{1,2,2,2,3},{5,2.6,3,1,5}
    }
    local function contact(source,target,phase,counter)
        local style,width,turns,height,count=unpack(paths[d.id])
        if counter then style,width,turns,height,count=6,-1.2,1,1.6,3 end
        local step=math.floor(40/count)
        local hit=unit(1-phase/.79)
        local col=counter and "8FFFF1" or accent
        if phase>.96 or phase<-.53 then return end
        for j=1,count do
            local side=j-(count+1)*.5
            local function point(k)
                local u=unit(k)
                local f=math.sin(u*pi)
                local v=source:Lerp(target,u)
                local theta=j*2*pi/count+u*pi*turns+phase*3
                local x,y=side*.79,height
                if style==1 then x+=width*sin(theta) y+=.85*cos(theta)
                elseif style==2 then x+=width*(u-.5)
                elseif style==3 then x+=width*.27*sin(k*29) y+=.23*cos(k*47)
                elseif style==4 then x+=width*side*.44 y*=1.4*u
                elseif style==5 then x=width*cos(theta) y+=width*sin(theta)
                elseif style==6 then x=width*(j%2==0 and -1 or 1) y+=side*1.34 end
                return v+V(x*f,y*f,0)
            end
            for k=1,step do
                local i=(j-1)*step+k
                local start=math.max(0,hit-(style==3 and 1 or .51))
                local f=start+(hit-start)*k/step
                beam(i,point(f-(hit-start)/step),point(f),.052+.174*k/step,k==step and "FFFAD2" or col,.13+unit(-phase*2.4))
            end
        end
        if phase<=0 then
            local r=-phase*6
            for i=1,18 do
                local a=i*pi/9
                beam(i,target+polar(a,r),target+polar(a,r+.7,1),.11,i%2==0 and col or "FFFFFF",unit(-phase*2.5))
            end
        end
    end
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
        clear()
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
        local age=t-b.cast+b.reveal
        local span=b.reveal-(mutation and 1.34 or 0)-(d.scale>1 and .76 or 0)
        local reveal=unit(age/span)
        local grow=d.scale>1 and ease((age-span)/.7) or 0
        local morph=mutation and ease((t-b.cast+1.34)/.88) or 0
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
            mouth*(1+(d.scale-1)*grow)+V(0,.62+.12*sin(t*2),.29),bite)
        lure(pos,pos+V(.43*sin(t*3),32,0),.16*sin(t*3),1.7-.86*bite)
        local chase=1-brake
        local zoom=(6.5+5.55*bite+1.32*show)*ratio*(1+.84*(d.scale-1)*grow)
        zoom=math.max(zoom,12.6*show*math.min(1.67,622/size.Y))
        local eye=anchor+V(1.53*sin(3*progress)*chase+(.67+1.87*show)*bite,
            .71+chase*(1.9+4.5*entry)+.88*show,zoom+.97*chase)
        local aim=anchor+V(0,-.24-.85*chase-.25*show,0)
        shot(cam,eye,aim,62+10*chase-16*show-5*sin(pi*show),.058*sin(progress*4)*chase,.075+.17*show)
        outline.FillColor=Color3.fromHex("081538")
        outline.FillTransparency=show
        local shift=V(-16*(1-bite),.1-1.4*(1-bite),-3.43*(1-bite))
        if reveal>0 then
            clear()
            if d.tier>=6 and age<span then
                signature(cam,anchor,t,math.max(1,ratio*.89),age,span,show,grow,morph)
                outline.FillTransparency=ease((reveal-.38)/.22)
            else
                pose(C(anchor+shift)*R(0,yaw-.42*(1-bite),0),t,"reveal",nil,grow,morph)
                if age>=span and t<b.cast then
                    local f=mutation and t>=b.cast-1.34 and morph or grow
                    local col=morph>0 and tone or "FFF689"
                    for j=1,40 do
                        local a=pi*j/20+6*f
                        local z=sin(3*a)*.87
                        local v=polar(a,1.6+f*5,z)
                        beam(j,anchor+v,anchor+v+polar(a+1.14,.49+f,0),.17,col,1-.87*sin(pi*f))
                    end
                    outline.OutlineColor=Color3.fromHex(col)
                end
            end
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
        local rot=.25+.19*sin(t*.88)+.48*(1-rise)
        local distance=(18.4+4*(d.scale-1))*cost-1.4*impact
        local eye=center+V(sin(rot)*distance,5.32*rise+1.24,cos(rot)*distance)
        local target=center+V(0,.32+.53*y+.48*impact,2.71)
        local shake=.023*sin(45*phase)*impact
        shot(cam,eye,target,49-4*rise+3*impact,shake,.22)
        local impactAge=age<1.36 and splashAge or phase<=0 and -phase or 1
        wave(impactAge,age<1.36 and 7.6 or 5.3)
        splash(impactAge,age<1.36 and 2.36 or 1.72)
        clear()
        local delta=t-(fight.dodgedAt or -100)
        local slide=ease(delta/.18)*(1-ease((delta-fight.window-.16)/.34))
        local elapsed=t-(fight.struckAt or -100)
        local rebound=math.exp(-((elapsed-.24)*9)^2)
        local hero=center+V(-1.18,-1.35+.11*sin(t*4),8.7)
        local landing=hero+V(-3.07*slide,.5*slide,0)
        local avoid=(fight.dodge==fight.nextHit or phase<0 and fight.dodge==fight.nextHit-1)
        local knock=avoid and 0 or impact
        surfer(C(landing+V(0,.32*knock,.71*knock))*R(0,-.21,.2*slide),.4*knock-.18*rebound)
        local source=pose(C(center+V(offset,y,impact*1.67-rebound*.96))*R(0,yaw,.38*(1-rise)-.23*rebound),t,"fight",phase)
        if elapsed<.62 then
            contact(landing,source,.79-3.36*elapsed,true)
        else
            contact(source,hero,phase,false)
        end
    end
    local function victory(cam,t,size,age,kept)
        if platform then
            platform:Destroy() platform=nil
            for _,e in avatar do e[1]:Destroy() end
        end
        clear()
        local u=unit(age/A.encore)
        local push=ease(u*2.65)
        local turn=ease(u*1.25)
        local ratio=math.max(1,size.Y/size.X,math.min(1.52,540/size.Y))
        local distance=(16-4*push+.72*u)*ratio*d.scale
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
            for i=1,(epic and 76 or 34) do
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
