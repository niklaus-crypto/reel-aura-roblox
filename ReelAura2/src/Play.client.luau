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
    if i then note.Visible=false clock=0 fire("Cast",i) elseif state.p and state.p.serial==0 then fire("Go",1) else phone.open("Waters") end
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
local gauge,gsDepth=anchored(fight,.034,.53,52,234,0,.5,ink,18)
gauge.Visible=false
local track=box(gauge,24,18,4,190,tile,3)
local fill=box(track,0,0,4,0,mint,3)
local levels={}
for i=1,5 do
    local node=box(gauge,11,18+38*i-15,30,30,tile,15)
    levels[i]=txt(node,tostring(i),0,0,30,30,15,white)
end
local swims={}
local function register(m)
    local d=A.list[m:GetAttribute("Species")]
    if d then swims[m]={data=d,offset=math.random()*7,nextFrame=0} end
end
CS:GetInstanceAddedSignal("Swimmer"):Connect(register)
CS:GetInstanceRemovedSignal("Swimmer"):Connect(function(m)
    local v=swims[m]
    if v and v.model then v.model:Destroy() end
    swims[m]=nil
end)
for _,m in CS:GetTagged("Swimmer") do register(m) end
local dive
local createDive=require(RS:WaitForChild("Dive"))
local ripples={}
local scene,pose,pet,center,oldCamera,controls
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
    gauge.Visible=false
    local cam=workspace.CurrentCamera
    fight.Visible=not not b
    if not b then
        if scene then
            dive.release()
            dive=nil
            panel.Visible=true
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
        local ring=port["Jetty"..b.dock].Cast.Position
        center=V(ring.X,1.48,ring.Z-24)
        local rod=RS.Rods[A.rods[state.p.rod][1]]:Clone()
        rod.Parent=scene
        pet=RS.Creatures[d.name]:Clone()
        pose=bind(pet,d)
        pose(C(center+V(0,-220,0)),0,"reveal")
        pet.Parent=scene
        dive=createDive(A,b,player.Character,center,rod,prop,pose)
        panel.Visible=false
        for i=1,4 do
            local foam=prop(white,V(.9,.06,.26))
            ripples[i]=foam
            foam.CFrame=C(center.X+2.5*math.sin(i*1.57),-2,center.Z+2.5*math.cos(i*1.57))
        end
    end
    if b.start then
        gauge.Visible=false
        dive.hide()
        panel.Visible=true
        health.TextColor3=K.hex(frost)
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
    cam.FieldOfView=b.start and (50-2*A.list[b.id].tier) or 48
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
        local stage,level,progress=dive.frame(cam,t,size)
        local d=A.list[b.id]
        panel.Visible=stage=="reel"
        gauge.Visible=stage=="sink"
        if gauge.Visible then
            fill.Size=at(4,38*progress)
            for i,n in levels do
                n.Parent.BackgroundColor3=K.hex(i==level and gold or i<level and mint or tile)
                n.TextColor3=K.hex(i<=level and ink or i<=d.water and white or "748CAA")
            end
        end
        if stage=="cast" or stage=="sink" then
            species.Text=stage=="cast" and "Casting off" or "Level "..level.."   /   "..A.waters[level][1]
            health.Text=stage=="cast" and ("Target depth   /   Level "..d.water) or
                string.format("%d m    •    Diving to level %d",math.floor(progress*25),d.water)
            health.TextColor3=K.hex(frost)
            return
        end
        species.Text=d.name.."   /   "..A.tiers[d.tier]
        species.TextColor3=K.hex(A.colors[d.tier])
        local enough=d.aura==0 or state.p.aura>=d.aura
        health.Text="Need "..d.aura.." Aura    /    You have "..state.p.aura
        health.TextColor3=K.hex(enough and mint or coral)
        good.Size=rel(b.width,1)
        good.Position=rel(.5-b.width/2,0)
        good.BackgroundColor3=K.hex(mint)
        slider.Position=UDim2.new(A.cursor(b,math.max(t,b.cast)), -3,0,-4)
        status.Text=enough and "Reel in the mint band" or ("Need "..(d.aura-state.p.aura).." more  /  Draft only")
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
    pose(C(center+V(offset,-6*(1-rise)^2,0))*CFrame.Angles(0,d.kind=="crab" and -1.31 or -.39,0),t,"fight",animPhase)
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
        state.target=typeof(key)=="number" and key<A.depth(p) and key or nil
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
    gsDepth.Scale=zoom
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
        action.Text=i and "CAST   /   "..A.waters[state.target==i and i or math.max(i,A.depth(p))][1] or p.serial==0 and "First catch   ›" or "Choose water"
    end
    if t-lastSwim>.04 then
        lastSwim=t
        local cam=workspace.CurrentCamera
        local budget=3
        for m,v in pairs(swims) do
            if not m.Parent or t<v.nextFrame then continue end
            local delta=m.CFrame.Position-cam.CFrame.Position
            local dist=delta.Magnitude
            if dist>124 then
                if v.model then v.model:Destroy() v.model=nil v.move=nil end
                v.nextFrame=t+.4
            elseif delta:Dot(cam.CFrame.LookVector)>-5 and not state.battle then
                if not v.model and dist<111 and budget>0 then
                    local pet=RS.Creatures[v.data.name]:Clone()
                    v.move=bind(pet,v.data)
                    v.model=pet
                    pet:PivotTo(m.CFrame)
                    pet.Parent=m
                    budget-=1
                end
                if v.move then
                    v.move(m.CFrame,t+v.offset,"tank")
                    v.nextFrame=t+(dist<36 and .033 or dist<65 and .09 or .21)
                end
            end
        end
    end
end)
repeat fire("Sync") task.wait(2) until state.p
