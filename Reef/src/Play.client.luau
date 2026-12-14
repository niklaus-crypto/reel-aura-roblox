local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local CS=game:GetService("CollectionService")
local prompts=game:GetService("ProximityPromptService")
local player=Players.LocalPlayer
local wire=RS:WaitForChild("Tide")
local K=require(RS:WaitForChild("Kit"))
local A=require(RS:WaitForChild("Atlas"))
local bind=require(RS:WaitForChild("Motion"))
local port=workspace:WaitForChild("Harbour")
local make,box,txt,btn=K.make,K.box,K.txt,K.btn
local ink,tile,night,mint,frost,coral,gold,white=K.ink,K.tile,K.night,K.mint,K.frost,K.coral,K.gold,K.white
local at,rel=UDim2.fromOffset,UDim2.fromScale
local V,C=Vector3.new,CFrame.new
local state={scores={},public={}}
local function fire(...) wire:FireServer(...) end
local gui=make("ScreenGui",player:WaitForChild("PlayerGui"),{Name="ReelAura",ResetOnSpawn=false,
    ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=5})
local layer=box(gui,0,0,1,1)
layer.Size=rel(1,1)
local function anchored(parent,x,y,w,h,px,py,col,r)
    local v=box(parent,0,0,w,h,col,r)
    v.AnchorPoint=Vector2.new(px,py)
    v.Position=rel(x,y)
    return v,make("UIScale",v,{Scale=1})
end
local note,ns=anchored(gui,.5,.15,334,52,.5,0,night,17)
note.Visible=false
note.ZIndex=20
K.stroke(note,mint)
local label=txt(note,"",9,3,316,46,15)
local clock=0
local function toast(str)
    if not str or str=="" then return end
    label.Text=str
    clock=time()+2.3
    note.Visible=true
end
local phone=require(RS:WaitForChild("Phone"))(gui,state,fire,toast)
local bank,bs=anchored(layer,.5,0,322,48,.5,0,ink,16)
K.wave(bank,13,11,25,mint)
local balance=txt(bank,"Opening harbour…",46,2,270,44,14,mint)
local dock,ds=anchored(layer,0,.43,111,196,0,.5)
for i,v in ipairs({{"Fish","Waters",mint},{"Base","home",gold},{"Sell","market",coral},{"Gear","Gear",white}}) do
    btn(dock,v[1],9,(i-1)*49,94,43,ink,function()
        if i==2 or i==3 then fire("Go",v[2]) else phone.open(v[2]) end
    end,v[3],17)
end
local apps,aps=anchored(layer,1,.38,94,131,1,.5)
local phoneBtn=btn(apps,"",12,0,72,73,night,function() phone.open("Home") end)
K.wave(phoneBtn,22,9,30,mint)
txt(phoneBtn,"Phone",0,43,72,21,14)
btn(apps,"Pods",5,82,80,45,ink,function() phone.open("Pods") end,gold)
local guide,gs=anchored(layer,.5,1,240,100,.5,1)
local function nearest()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for i=1,#A.waters do
        local jetty=port:FindFirstChild("Jetty"..i)
        if jetty and jetty:FindFirstChild("Cast") and (root.Position-jetty.Cast.Position).Magnitude<10.8 then return i end
    end
end
local function cast()
    local i=nearest()
    if i then fire("Cast",i) elseif state.p and state.p.serial==0 then fire("Go",1) else phone.open("Waters") end
end
local action=btn(guide,"Fish",13,23,214,56,mint,cast,ink,18)
K.stroke(action,ink,3)
local fight=box(gui,0,0,1,1)
fight.Size=rel(1,1)
fight.Visible=false
local title,ts=anchored(fight,.5,0,354,73,.5,0,night,16)
local species=txt(title,"",2,4,350,33,20)
local health=txt(title,"",2,37,350,28,15,frost)
local panel,ps=anchored(fight,.5,1,354,144,.5,1,ink,20)
local status=txt(panel,"",7,5,340,32,17)
local bar=box(panel,17,42,320,14,tile,7)
local good=box(bar,0,0,100,14,mint,7)
local slider=box(bar,0,-4,6,22,white,3)
local dodge=btn(panel,"Dodge  Q",12,69,160,58,tile,function() fire("Dodge") end,white,18)
local strike=btn(panel,"Strike  E",181,69,160,58,tile,function() fire("Strike") end,white,18)
local reel=btn(panel,"Reel  E",12,69,330,58,mint,function() fire("Reel") end,ink,20)
local exit,xs=anchored(fight,1,.32,74,45,1,.5)
btn(exit,"Leave",0,0,68,45,ink,function() fire("Leave") end,coral,14)
local swims={}
local function register(m)
    if not m.PrimaryPart then return end
    local d=A.list[m:GetAttribute("Species")]
    if d then swims[m]={bind(m,d),m.PrimaryPart.CFrame,math.random()*7} end
end
CS:GetInstanceAddedSignal("Swimmer"):Connect(register)
CS:GetInstanceRemovedSignal("Swimmer"):Connect(function(m) swims[m]=nil end)
for _,m in CS:GetTagged("Swimmer") do register(m) end
local rod
local ripples={}
local scene,pose,bobber,line,pet,center,oldCamera,controls
task.spawn(function()
    controls=require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
    if state.battle then controls:Disable() end
end)
local function prop(color,size,ball)
    return make("Part",scene,{Color=K.hex(color),Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,
        Shape=ball and Enum.PartType.Ball or Enum.PartType.Block,Size=size,Material=Enum.Material.SmoothPlastic})
end
local function refreshScene()
    local b=state.battle
    local cam=workspace.CurrentCamera
    fight.Visible=not not b
    if not b then
        if scene then
            scene:Destroy()
            scene,pet,pose=nil,nil,nil
            cam.CameraType=Enum.CameraType.Custom
            cam.FieldOfView=oldCamera.fov
            cam.CFrame=oldCamera.cf
            if controls then controls:Enable() end
        end
        return
    end
    phone.close()
    local d=A.list[b.id]
    if not scene then
        oldCamera={cf=cam.CFrame,fov=cam.FieldOfView}
        cam.CameraType=Enum.CameraType.Scriptable
        if controls then controls:Disable() end
        scene=make("Folder",workspace,{Name="LocalCatch"})
        local ring=port["Jetty"..d.water].Cast.Position
        center=V(ring.X,1.48,ring.Z-24)
        rod=RS.Rods[A.rods[state.p.rod][1]]:Clone()
        rod.Parent=scene
        bobber=prop(coral,V(.82,.82,.82),true)
        line=prop(white,V(.05,.05,1))
        for i=1,4 do
            local foam=prop(white,V(.9,.06,.26))
            ripples[i]=foam
            foam.CFrame=C(center.X+2.5*math.sin(i*1.57),-2,center.Z+2.5*math.cos(i*1.57))
        end
    end
    if b.start and not pet then
        pet=RS.Creatures[d.name]:Clone()
        pet.Parent=scene
        pose=bind(pet,d)
        rod:Destroy()
        bobber.Transparency=1
        line.Transparency=1
    end
    reel.Visible=not b.start
    strike.Visible=b.start~=nil
    dodge.Visible=strike.Visible
    slider.Visible=reel.Visible
    species.Text=b.start and d.name.."   /   "..A.tiers[d.tier] or A.waters[d.water][1]
    species.TextColor3=K.hex(b.start and A.colors[d.tier] or mint)
    health.Text=b.start and ("You  "..b.hp.." HP     •     Foe  "..b.life.." HP     •     "..d.aura.." Aura") or "Tap Reel when the marker is in mint"
end
local cues={ray="Side sweep",leviathan="Breach",puff="Lunge",squid="Dive",crab="Snap",shark="Rush"}
local function frameFight(b,t,size)
    local cam=workspace.CurrentCamera
    cam.FieldOfView=48
    local distance=math.max(14,14*size.Y/size.X,14*math.min(1.65,600/size.Y))
    local target=center-V(0,b.start and 0 or 3,0)
    cam.CFrame=CFrame.lookAt(target+V(2,b.start and 2.7 or 6,distance),target)
    for i,foam in ipairs(ripples) do
        local f=((t-b.cast)*.91+i*.25)%1
        local radius=.4+f*(b.start and 5.8 or 2.1)
        foam.Size=V(.7+f*1.2,.055,.14)
        foam.Transparency=math.min(1,f+.12)
        foam.CFrame=C(center.X,-2,center.Z)*CFrame.Angles(0,1.57*i+t*.6,0)*C(0,0,radius)
    end
    local tag=UIS.TouchEnabled
    if not b.start then
        local f=math.clamp((t-b.cast+.45)/.55,0,1)
        local start=center+V(2,2,math.min(11,distance-2))
        local endPt=center+V(0,-3.54+.15*math.sin(6*t),0)
        local pos=start:Lerp(endPt,f)+V(0,4*math.sin(f*math.pi),0)
        bobber.Position=pos
        local edge=math.min(2.74,2.34*size.X/size.Y)
        local tilt=math.rad(18-34*(1-f))
        local grip=cam.CFrame*C(edge,-2.56,-4.3)*CFrame.Angles(math.rad(-56-19*f),0,tilt)
        rod:PivotTo(grip)
        local tip=grip:PointToWorldSpace(V(0,4.36,.06))
        line.Size=V(.035,.035,(pos-tip).Magnitude)
        line.CFrame=CFrame.lookAt((pos+tip)/2,pos)
        good.Size=rel(b.width,1)
        good.Position=rel(.5-b.width/2,0)
        good.BackgroundColor3=K.hex(mint)
        slider.Position=UDim2.new(A.cursor(b,math.max(t,b.cast)), -3,0,-4)
        status.Text=t<b.cast and "Casting…" or "Reel in the mint band"
        reel.Text=tag and "REEL" or "REEL   [ E ]"
        return
    end
    local d=A.list[b.id]
    local n=b.nextHit
    local q=A.wave(b,n)-t
    local previous=b.period-q
    local animPhase=n>1 and previous<.75 and -previous or q
    local rise=math.clamp((t-b.start+2.25)/.65,0,1)
    local shift=b.dodge==n and -1.3 or 0
    local offset=shift
    if b.last and b.last==n-1 and previous<.95 then
        offset+=.28*math.sin(previous*29)
    end
    pose(C(center+V(offset,-6*(1-rise)^2,0))*CFrame.Angles(0,-.39,0),t,"fight",animPhase)
    local canDodge=q<=b.window and b.dodge~=n
    local canHit=n>1 and b.dodge==n-1 and b.last~=n-1 and previous<b.period-b.window-.16 and previous>.03
    local text=canDodge and "DODGE  /  "..cues[d.kind] or canHit and "STRIKE NOW" or b.dodge==n and "Dodged!" or "Watch the windup"
    status.Text=text
    dodge.Text=tag and "DODGE" or "DODGE   [ Q ]"
    strike.Text=tag and "STRIKE" or "STRIKE   [ E ]"
    dodge.BackgroundColor3=K.hex(canDodge and coral or tile)
    strike.BackgroundColor3=K.hex(canHit and mint or tile)
    dodge.TextColor3=K.hex(canDodge and ink or frost)
    strike.TextColor3=K.hex(canHit and ink or frost)
    good.Position=rel(0,0)
    good.Size=rel(math.clamp(q/b.period,0,1),1)
    good.BackgroundColor3=K.hex(canDodge and coral or mint)
end
UIS.InputBegan:Connect(function(input,busy)
    if busy then return end
    local k=input.KeyCode
    if state.battle then
        if k==Enum.KeyCode.Q then fire("Dodge") elseif k==Enum.KeyCode.E then fire(state.battle.start and "Strike" or "Reel") end
    elseif k==Enum.KeyCode.P then
        if phone.current() then phone.close() else phone.open("Home") end
    elseif k==Enum.KeyCode.F and not phone.current() then cast() end
end)
prompts.PromptTriggered:Connect(function(prompt)
    if prompt.Name=="Market" then phone.open("Exchange")
    elseif prompt.Name=="Upgrade" then
        if prompt.Parent.Parent.Parent:GetAttribute("Owner")==player.UserId then phone.open("Base")
        else toast("Only the owner can upgrade here") end
    end
end)
wire.OnClientEvent:Connect(function(kind,p,b,msg,event,key,plot)
    if kind=="Fight" then
        state.battle=p
        refreshScene()
        toast(b)
        return
    elseif kind=="Public" then
        state.public=p
        return
    elseif kind=="Cash" then
        if state.p then state.p.cash=p end
        return
    elseif kind=="Scores" then
        state.scores=p
        if phone.current()=="Ranks" or phone.current()=="Likes" then phone.refresh() end
        return
    end
    state.p,state.battle,state.plot=p,b,plot
    refreshScene()
    if event=="win" then
        if p.clips[1].tamed then phone.open("Manage",p.serial) else phone.open("Drafts",p.serial) end
    elseif event=="arrival" then
        local camera=workspace.CurrentCamera
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local dest
            if key=="market" then dest=port.Exchange.Counter.Position
            elseif key=="home" then dest=port.Plots[plot].Marker.Position
            else dest=port["Jetty"..key].Cast.Position end
            local face=typeof(key)=="number" and -1 or 1
            camera.CFrame=CFrame.lookAt(dest+V(0,7,face==1 and -21 or 12),dest+V(0,3,face*3))
        end
        if key=="market" then phone.open("Exchange")
        elseif key=="home" then phone.open("Base")
        else phone.close() toast("Tap Cast to fish") end
    elseif event=="posted" then phone.open("TideFeed",key)
    elseif event=="quote" or event=="final" then phone.open(event,key)
    elseif event=="sold" then phone.open("Exchange")
    elseif event=="base" then
        if phone.current()=="Manage" then
            local draft=false
            for _,c in state.p.clips do if c.key==key and not c.posted then draft=true break end end
            phone.open(draft and "Drafts" or "Pods",key)
        else phone.refresh() end
    elseif event=="refresh" then phone.refresh() end
    toast(msg)
end)
player.CharacterRemoving:Connect(function() if state.battle then fire("Leave") end end)
local lastSwim,lastHud=0,0
Run.RenderStepped:Connect(function()
    local t=time()
    local size=gui.AbsoluteSize
    if size.Y<1 then return end
    local zoom=math.min(1.06,size.X/375,size.Y/500)
    bs.Scale=zoom
    ds.Scale=zoom
    aps.Scale=zoom
    gs.Scale=zoom
    ts.Scale=zoom
    ps.Scale=zoom
    ns.Scale=zoom
    xs.Scale=zoom
    bank.Position=UDim2.new(.5,0,0,size.X<820 and 47 or 12)
    title.Position=bank.Position
    layer.Visible=not state.battle and not phone.current()
    prompts.Enabled=layer.Visible
    if t>clock then note.Visible=false end
    phone.frame(t,size)
    if state.battle then frameFight(state.battle,workspace:GetServerTimeNow(),size) end
    if state.p and t-lastHud>.18 then
        lastHud=t
        local p=state.p
        balance.Text="$"..p.cash.."   /   +"..A.income(p).."/min    •    "..p.aura.." Aura"
        local i=nearest()
        action.Text=i and "CAST   /   "..A.waters[i][1] or p.serial==0 and "First catch   ›" or "Choose water"
    end
    if t-lastSwim>.04 then
        lastSwim=t
        for m,v in pairs(swims) do
            if m.Parent and (workspace.CurrentCamera.CFrame.Position-v[2].Position).Magnitude<105 then v[1](v[2],t+v[3],"tank") end
        end
    end
end)
repeat fire("Sync") task.wait(2) until state.p
