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
K.stroke(note,mint,2)
local label=txt(note,"",9,3,316,46,15)
local clock=0
local function toast(str)
    if not str or str=="" then return end
    label.Text=str
    clock=time()+2.3
    note.Visible=true
end
local phone=require(RS:WaitForChild("Phone"))(gui,state,fire,toast)
local function caption(parent,value,x,y,w,h,size,color,left)
    local text=txt(parent,value,x,y,w,h,size,color,left,Enum.Font.FredokaOne)
    K.make("UIStroke",text,{Color=K.hex("0C1428"),Thickness=math.max(2,size*.11),LineJoinMode=Enum.LineJoinMode.Round})
    return text
end
local function icon(parent,name,x,y,w,h)
    local view=make("ViewportFrame",parent,{BackgroundTransparency=1,Size=at(w,h),Position=at(x,y),
        LightDirection=V(-.58,-.84,.72),Ambient=K.hex("D0E3FF"),LightColor=K.hex("FFF6E0")})
    local cam=make("Camera",view,{FieldOfView=35})
    view.CurrentCamera=cam
    local dir=name=="Fish" and V(6,1.4,-10.5) or name=="Phone" and V(4,3,-11) or V(-5,4,-11.3)
    cam.CFrame=CFrame.lookAt(dir,V(0,0,0))
    view.Rotation=name=="Phone" and 11 or -6
    local prop=RS:WaitForChild("Icons"):WaitForChild(name):Clone()
    prop.Parent=view
end
local function shortcut(parent,key,x,y,w,h,top,bottom,fn)
    local b=btn(parent,"",x,y,w,h,white,fn)
    b.Name=key
    K.gradient(b,top,bottom)
    K.stroke(b,"0A1226",3)
    local inset=box(b,3,3,w-6,h-7,nil,10)
    K.make("UIStroke",inset,{Color=K.hex("FFFFFF"),Thickness=2,Transparency=.56})
    icon(b,key,(w-62)/2,-8,62,62)
    caption(b,key,0,h-25,w,27,20,white)
end
local bank,bs=anchored(layer,0,1,228,98,0,1)
local money=caption(bank,"$0",16,22,209,41,34,"79FF43",true)
local rate=caption(bank,"+$0/min",18,63,200,23,17,"F8FFF0",true)
local aura=caption(bank,"0 Aura",17,-6,201,32,24,"42EDFF",true)
local dock,ds=anchored(layer,0,.44,177,162,0,.5)
shortcut(dock,"Fish",13,0,73,71,"83FBFF","0099EF",function() phone.open("Waters") end)
shortcut(dock,"Base",96,0,73,71,"FFF54F","FF9315",function() fire("Go","home") end)
shortcut(dock,"Sell",13,84,73,71,"ADFF44","20CE32",function() fire("Go","market") end)
shortcut(dock,"Gear",96,84,73,71,"FF93CB","EB4067",function() phone.open("Gear") end)
local apps,aps=anchored(layer,1,.44,87,162,1,.5)
shortcut(apps,"Phone",0,0,73,71,"D792FF","7D3CFD",function() phone.open("Home") end)
shortcut(apps,"Pods",0,84,73,71,"53FFE2","00A8A3",function() phone.open("Pods") end)
local updateMusic
if game:GetService("SoundService") then
    local toggle
    updateMusic,toggle=require(RS:WaitForChild("Score"))(gui,A)
    local music
    music=btn(apps,"♫  ON",2,171,69,35,ink,function() music.Text=toggle() and "♫  ON" or "♫  OFF" end,white,13)
    K.stroke(music,"89BEE6",1)
end
local guide,gs=anchored(layer,.5,1,240,100,.5,1)
local function nearest()
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    for i=1,#A.waters do
        local jetty=port:FindFirstChild("Jetty"..i)
        if jetty and jetty:FindFirstChild("Cast") and (root.Position-jetty.Cast.Position).Magnitude<10.8 then return i end
    end
end
local charging
local powerFrame,powerScale=anchored(layer,.74,.48,64,248,.5,.5,ink,24)
powerFrame.Visible=false
K.stroke(powerFrame,"FFE4AC",3)
local meter=box(powerFrame,10,10,44,228,white,18)
K.gradient(meter,"A1FF32","FF342D")
for k=1,11 do box(meter,0,k*19-2,44,3,ink).BackgroundTransparency=.57 end
local pin=box(meter,-7,218,58,9,white,5)
K.stroke(pin,ink,2)
local percent=caption(powerFrame,"0%",-18,-41,100,38,25,gold)
local function cast()
    local i=nearest()
    if i then
        note.Visible=false clock=0
        if (charging and charging.dock==i) or state.p.serial==0 then
            charging=nil
            fire("Cast",i)
        else
            charging={dock=i,t=workspace:GetServerTimeNow()}
            fire("Charge",i)
        end
    elseif state.p and state.p.serial==0 then fire("Go",1) else phone.open("Waters") end
end
local action=btn(guide,"Fish",13,23,214,56,mint,cast,ink,18)
K.stroke(action,ink,3)
action.BackgroundColor3=K.hex(white)
action.Font=Enum.Font.FredokaOne
action.TextSize=19
action.TextColor3=K.hex("132449")
K.gradient(action,"D8FF63","4DFF68")
K.stroke(box(action,4,3,206,48,nil,11),"CEFF96",2)
local badge=caption(guide,"",0,-10,240,30,18,"FFEE62")
local me

local fight=box(gui,0,0,1,1)
fight.Size=rel(1,1)
fight.Visible=false
local title,ts=anchored(fight,.5,0,366,84,.5,0)
title.Name="Reef caption"
local species=caption(title,"",0,0,366,44,29)
local health=caption(title,"",0,42,366,31,19,frost)
for _,heading in {species,health} do
    make("UITextSizeConstraint",heading,{MinTextSize=11,MaxTextSize=heading.TextSize})
    heading.TextScaled=true
    heading.TextWrapped=false
end
local flash=box(gui,0,0,1,1,"CAFFFF")
flash.Name="Spray wipe"
flash.Size=rel(1,1)
flash.ZIndex=11
flash.Visible=false
local finish,fs=anchored(fight,.5,1,350,103,.5,1)
finish.Name="Catch result"
finish.Visible=false
local receipt=caption(finish,"",0,0,350,35,19,"FFF6B1")
local encore,advance
local nextButton=btn(finish,"Continue",83,39,184,48,mint,function() advance() end,ink,19)
nextButton.Font=Enum.Font.FredokaOne
K.stroke(nextButton,ink,3)
K.gradient(nextButton,"FFFFFF","79ECBB")
local panel,ps=anchored(fight,.5,1,354,144,.5,1,ink,20)
local status=txt(panel,"",7,5,340,32,17)
status.Name="Combat cue"
K.stroke(panel,"090F21",3)
local liner=box(panel,4,4,346,136,nil,17)
K.stroke(liner,"304366",2)
K.gradient(panel,"FFFFFF","7388BC",65)
local bar=box(panel,17,42,320,14,tile,7)
local good=box(bar,0,0,100,14,mint,7)
K.stroke(bar,"050F1E",2)
local slider=box(bar,0,-6,8,26,white,3)
K.stroke(slider,"0E1A37",2)
local left,ls=anchored(fight,.035,.9,140,84,0,1)
local right,rs=anchored(fight,.965,.9,140,84,1,1)
local dodge=btn(left,"Dodge  Q",0,0,140,84,tile,function() fire("Dodge") end,white,18)
local strike=btn(right,"Strike  E",0,0,140,84,tile,function() fire("Strike") end,white,18)
local reel=btn(panel,"Reel  E",12,69,330,58,mint,function() fire("Reel") end,ink,20)
for _,actionButton in {reel,dodge,strike} do
    actionButton.Font=Enum.Font.FredokaOne
    K.stroke(actionButton,"081024",2)
    K.gradient(actionButton,"FFFFFF","B3D9FA")
end
for i,b in {dodge,strike} do
    b.UICorner.CornerRadius=UDim.new(0,28)
    K.stroke(box(b,5,5,130,73,nil,24),i==1 and coral or mint,2)
    for k=1,3 do
        local slash=box(b,47+13*k,12,5,11,i==1 and coral or mint,3)
        slash.Rotation=i==1 and 35 or -35
    end
end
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
    local id=m:GetAttribute("Species")
    if not A.list[id] then return end
    local d=A.look({id=id,size=m:GetAttribute("Growth"),mut=m:GetAttribute("Mutation")})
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
    if state.battle or encore then controls:Disable() end
end)
local function prop(color,size,ball)
    return make("Part",scene,{Color=K.hex(color),Anchored=true,CanCollide=false,CanTouch=false,CanQuery=false,
        Shape=ball and Enum.PartType.Ball or Enum.PartType.Block,Size=size,Material=Enum.Material.SmoothPlastic})
end
local function refreshScene()
    local b=state.battle
    gauge.Visible=false
    local cam=workspace.CurrentCamera
    finish.Visible=false
    flash.Visible=false
    exit.Visible=true
    fight.Visible=not not b
    if not b then
        if scene then
            dive.release()
            dive=nil
            panel.Visible=true
            scene:Destroy()
            scene,pet,pose=nil,nil,nil
            cam.CameraType=oldCamera.kind
            cam.Focus=oldCamera.focus
            cam.FieldOfView=oldCamera.fov
            cam.CFrame=oldCamera.cf
            if controls then controls:Enable() end
        end
        return
    end
    phone.close()
    local d=A.look(b)
    if not scene then
        oldCamera={cf=cam.CFrame,fov=cam.FieldOfView,focus=cam.Focus,kind=cam.CameraType==Enum.CameraType.Scriptable and Enum.CameraType.Custom or cam.CameraType}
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
        -- One depth-tested outline on the active encounter. Pods and replays remain lightweight.
        local outline=make("Highlight",pet,{Name="Contour",Adornee=pet,DepthMode=Enum.HighlightDepthMode.Occluded,
            FillTransparency=1,OutlineColor=K.hex(d.tier>=4 and A.colors[d.tier] or ink),OutlineTransparency=.08})
        dive=createDive(A,b,player.Character,center,rod,prop,pose,RS:WaitForChild("Trench"),scene,outline)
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
    panel.Size=at(354,b.start and 74 or 144)
    liner.Size=at(346,b.start and 66 or 136)
    strike.Visible=b.start~=nil
    dodge.Visible=strike.Visible
    slider.Visible=reel.Visible
    species.Text=b.start and d.title.."   /   "..A.tiers[d.tier] or A.waters[d.water][1]
    species.TextColor3=K.hex(b.start and A.colors[d.tier] or mint)
    health.Text=b.start and ("You  "..b.hp.." HP     •     Foe  "..b.life.." HP     •     "..d.aura.." Aura") or "Tap Reel when the marker is in mint"
end
advance=function(cancel)
    if not encore then return end
    local result=encore
    encore=nil
    refreshScene()
    if not cancel then phone.open(result.kept and "Manage" or "Drafts",result.key) end
end
local function celebrate(profile)
    local clip=profile.clips[1]
    local d=A.look(clip)
    encore={time=workspace:GetServerTimeNow(),key=clip.key,kept=clip.tamed}
    dive.hide()
    note.Visible=false
    clock=0
    exit.Visible=false
    panel.Visible=false
    gauge.Visible=false
    finish.Visible=true
    dodge.Visible=false strike.Visible=false
    species.Text=d.title
    species.TextColor3=K.hex(A.colors[d.tier])
    health.Text=A.tiers[d.tier]..(clip.tamed and "   •   TAMED!" or "   •   RELEASED")
    health.TextColor3=K.hex(clip.tamed and mint or gold)
    receipt.Text=clip.tamed and ("+$"..d.rate.." / min in a pod    •    Draft saved") or ("Needs "..d.aura.." Aura    •    Draft saved")
end
local function glint(strength)
    flash.Visible=strength>.012
    flash.BackgroundTransparency=math.clamp(1-strength,0,1)
end
local function frameFight(b,t,size)
    local cam=workspace.CurrentCamera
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
        local d=A.look(b)
        local hit=t-b.begin-A.throw
        local span=b.reveal-(d.mutation and 1.34 or 0)-(d.scale>1 and .76 or 0)
        local age=t-b.cast+b.reveal
        local pop=age-.56*span
        glint(.7*math.exp(-(hit*13)^2)+(d.tier>=6 and .86 or .36)*math.exp(-(pop*11)^2)
            +(d.mutation and .53*math.exp(-((t-b.cast+.8)*8)^2) or 0))
        panel.Visible=stage=="reel"
        gauge.Visible=stage=="sink"
        if gauge.Visible then
            fill.Size=at(4,38*progress)
            for i,n in levels do
                n.Parent.BackgroundColor3=K.hex(i==level and gold or i<level and mint or tile)
                n.TextColor3=K.hex(i<=level and ink or i<=d.water and white or "748CAA")
            end
        end
        if stage=="show" and age<.53*span then
            species.Text=d.tier>=6 and (A.omens[d.id] or "Something’s on the line!") or "Something’s on the line!"
            species.TextColor3=K.hex(gold)
            health.Text=A.waters[d.water][1]
            health.TextColor3=K.hex(white)
            return
        end
        if stage=="cast" or stage=="sink" then
            species.TextColor3=K.hex(stage=="cast" and gold or white)
            species.Text=stage=="cast" and "Casting off" or "Level "..level.."   /   "..A.waters[level][1]
            health.Text=stage=="cast" and (b.power.."% POWER") or
                string.format("%d m    •    %d%% power",math.floor(progress*25),b.power)
            health.TextColor3=K.hex("83FFEE")
            return
        end
        species.Text=(stage=="show" and d.name or d.title).."   /   "..A.tiers[d.tier]
        species.TextColor3=K.hex(A.colors[d.tier])
        local enough=d.aura==0 or state.p.aura>=d.aura
        health.Text="Need "..d.aura.." Aura    /    You have "..state.p.aura
        health.TextColor3=K.hex(enough and mint or coral)
        if stage=="show" and age>=span then
            if d.mutation and t>=b.cast-1.34 then
                health.Text=string.upper(d.variant).." MUTATION    •    "..d.aura.." Aura"
                health.TextColor3=K.hex(d.mutation.tone)
            else
                health.Text=string.upper(A.sizes[d.size][1]).."    •    ×"..d.scale.." size"
                health.TextColor3=K.hex(gold)
            end
        end
        good.Size=rel(b.width,1)
        good.Position=rel(.5-b.width/2,0)
        good.BackgroundColor3=K.hex(mint)
        slider.Position=UDim2.new(A.cursor(b,math.max(t,b.cast)), -4,0,-6)
        status.Text=enough and "Reel in the mint band" or ("Need "..(d.aura-state.p.aura).." more  /  Draft only")
        reel.Text=tag and "REEL" or "REEL   [ E ]"
        return
    end
    local d=A.look(b)
    local n=b.nextHit
    local q=A.wave(b,n)-t
    local previous=b.period-q
    local animPhase=n>1 and previous<.75 and -previous or q
    glint(.5*math.exp(-((t-b.start+2.25)*10)^2))
    local shift=0
    local offset=shift
    if b.last and b.last==n-1 and previous<.95 then
        offset+=.28*math.sin(previous*29)
    end
    dive.breach(cam,t,size,b,animPhase,offset)
    local canDodge=q<=b.window and b.dodge~=n
    local canHit=n>1 and b.dodge==n-1 and b.last~=n-1 and previous<b.period-b.window-.16 and previous>.03
    local text=canDodge and "DODGE  /  "..d.attack or canHit and "STRIKE NOW" or b.dodge==n and "Dodged!" or "Watch the windup"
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
    if encore then
        if k==Enum.KeyCode.E or k==Enum.KeyCode.Space then advance() end
    elseif state.battle then
        if k==Enum.KeyCode.Q then fire("Dodge") elseif k==Enum.KeyCode.E then fire(state.battle.start and "Strike" or "Reel") end
    elseif k==Enum.KeyCode.P then
        if phone.current() then phone.close() else phone.open("Home") end
    elseif k==Enum.KeyCode.F and not phone.current() then cast() end
end)
prompts.PromptTriggered:Connect(function(prompt)
    if encore or state.battle then return end
    if prompt.Name=="Equipment" then phone.open("Gear")
    elseif prompt.Name=="Followers" then phone.open("Ranks")
    elseif prompt.Name=="Likes" then phone.open("Likes")
    elseif prompt.Name=="Market" then phone.open("Exchange")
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
    if event=="win" and dive then
        celebrate(p)
        return
    end
    encore=nil
    refreshScene()
    if event=="win" then
        if p.clips[1].tamed then phone.open("Manage",p.serial) else phone.open("Drafts",p.serial) end
    elseif event=="arrival" then
        local camera=workspace.CurrentCamera
        local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local dest
            if key=="market" then dest=port.Exchange.Counter.Position
            elseif key=="home" then dest=port.Plots[plot].Marker.Position+V(-5,0,-4)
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
player.CharacterRemoving:Connect(function()
    if encore then advance(true) elseif state.battle then fire("Leave") end
end)
local lastSwim,lastHud=0,0
local mascotPoses={}
local waterfalls={}
for i=1,#A.waters do
    local pier=port:WaitForChild("Jetty"..i)
    local m=pier:WaitForChild("Dock mascot")
    if m.PrimaryPart then table.insert(mascotPoses,{m,m.PrimaryPart.CFrame}) end
    local falls=pier:WaitForChild("Reef pass"):WaitForChild("Lagoon falls")
    local flow={}
    for _,part in falls:GetChildren() do
        if part.Name=="Glint" or part.Name=="Foam" then
            local cf=part.CFrame
            if part.Name=="Glint" then
                -- Ride the face of the sloped sheet. Reset while transparent at its lip.
                cf=C(cf.X,9.3,cf.Z-1.23)*CFrame.Angles(math.rad(-5),0,0)*C(0,0,1.01)
            end
            table.insert(flow,{part,cf,part.Name=="Glint"})
        end
    end
    for j=1,19 do
        local z=falls.Chute.CFrame.Z-.22+.25*math.cos(j*4)
        local part=make("Part",falls,{Name="Torrent",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,
            Size=V(.19+.16*(j%3),1.1+.74*(j%5),.21),Color=K.hex(j%2==1 and "D2FFFF" or "49E9FF"),
            Transparency=1})
        local cf=C(falls.Chute.CFrame.X+falls.Chute.Size.X*.47*math.sin(j*3.71),9.3,z)
        table.insert(flow,{part,cf,true,true})
    end
    table.insert(waterfalls,{origin=falls.Chute.CFrame.Position,flow=flow})
end
Run.RenderStepped:Connect(function()
    local t=time()
    if updateMusic then updateMusic(workspace:GetServerTimeNow(),state.battle,encore) end
    local size=gui.AbsoluteSize
    if size.Y<1 then return end
    local zoom=math.min(1.06,size.X/375,size.Y/500)
    ts.Scale=zoom
    fs.Scale=zoom
    ps.Scale=zoom
    ls.Scale=math.min(zoom,size.X/495)
    rs.Scale=ls.Scale
    local small=size.X<650 and size.Y>size.X
    left.Position=rel(.035,small and .86 or .9)
    right.Position=rel(.965,small and .86 or .9)
    if state.battle and state.battle.start then ps.Scale=math.min(zoom,small and 1 or size.X/720) end
    powerScale.Scale=math.min(1,zoom)
    if charging and (state.battle or phone.current() or nearest()~=charging.dock) then charging=nil end
    powerFrame.Visible=charging~=nil
    if charging then
        local power=A.power(workspace:GetServerTimeNow()-charging.t)
        percent.Text=power.."%"
        pin.Position=at(-7,219*(1-power/100))
        percent.TextColor3=K.hex(power>=85 and "ACFF39" or white)
        action.Text="THROW   /   "..power.."%"
        badge.Text="TAP AT GREEN"
    end
    gsDepth.Scale=zoom
    ns.Scale=zoom
    xs.Scale=zoom
    local tiny=size.X<550 or size.Y<500
    bs.Scale=math.min(zoom,size.X/660)
    ds.Scale=math.min(zoom,size.X/585)
    aps.Scale=ds.Scale
    gs.Scale=math.min(zoom,size.X/490)
    if UIS.TouchEnabled then
        bank.AnchorPoint=Vector2.new(0,0)
        bank.Position=UDim2.new(0,1,0,55)
        if size.Y<520 then bs.Scale=math.min(bs.Scale,size.Y/636) end
        dock.Position=rel(0,tiny and .56 or .43)
    else
        bank.AnchorPoint=Vector2.new(0,1)
        bank.Position=rel(0,1)
    end
    title.Position=UDim2.new(.5,0,0,size.X<820 and 47 or 12)
    layer.Visible=not state.battle and not encore and not phone.current()
    prompts.Enabled=layer.Visible
    if t>clock then note.Visible=false end
    phone.frame(t,size)
    if encore then
        local now=workspace:GetServerTimeNow()
        local age=now-encore.time
        glint(.64*math.exp(-(age*9)^2))
        dive.victory(workspace.CurrentCamera,now,size,age,encore.kept)
        if age>=A.encore then advance() end
    elseif state.battle then
        frameFight(state.battle,workspace:GetServerTimeNow(),size)
    end
    if state.p and t-lastHud>.18 then
        lastHud=t
        local p=state.p
        money.Text="$"..p.cash
        rate.Text="+$"..A.income(p).." / min"
        aura.Text=p.aura.." Aura"
        if not me and state.plot and port.Plots:FindFirstChild(state.plot) then
            local plot=port.Plots[state.plot]
            me=make("BillboardGui",plot,{Name="Home beacon",Adornee=plot.Marker,Size=at(182,54),
                StudsOffsetWorldSpace=V(-5,16,-3),MaxDistance=260,AlwaysOnTop=true})
            caption(me,"YOUR BASE",0,0,182,29,23,"FFEF5C")
            caption(me,"▼",0,23,182,27,20,white)
        end
        if me then
            me.Enabled=layer.Visible
            me.StudsOffsetWorldSpace=V(-5,4+12*p.floors+.35*math.sin(t*3),-3)
        end
        local i=nearest()
        if not charging then
        badge.Text=i and "FISHING DOCK" or p.serial==0 and "START HERE" or ""
        action.Text=i and "CAST   /   "..A.waters[state.target==i and i or math.max(i,A.depth(p))][1] or p.serial==0 and "First catch   ›" or "Choose water"
        end
    end
    if t-lastSwim>.04 then
        lastSwim=t
        local cam=workspace.CurrentCamera
        for _,item in ipairs(mascotPoses) do
            if (item[2].Position-cam.CFrame.Position).Magnitude<105 then
                item[1]:PivotTo(item[2]*C(0,.27*math.sin(t*2.55),0)*CFrame.Angles(0,.16*math.sin(t*1.7),0))
            end
        end
        for _,pool in waterfalls do
            local delta=pool.origin-cam.CFrame.Position
            if delta.Magnitude<128 and delta:Dot(cam.CFrame.LookVector)>0 and cam.CFrame.Y>=-3 then
                for j,v in pool.flow do
                    if v[3] then
                        local u=(t*(.6+.06*(j%3))+j*.38197)%1
                        v[1].CFrame=v[2]*C(0,8.45-16.9*u*u,v[4] and .93-1.51*u*u or 0)
                        v[1].Transparency=1-.84*math.sin(math.pi*u)
                    else
                        v[1].CFrame=v[2]*C(.18*math.sin(t*5+j),.51*math.sin(4*t+j*1.13),.32*math.cos(j+t*4))
                    end
                end
            end
        end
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
