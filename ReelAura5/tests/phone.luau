-- Exercise the embedded phone/HUD scripts with Lune datatypes, emulated services and input.
-- Does not reproduce Roblox text layout, device insets, physics or actual touch dispatch.
local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local game=r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local rs=game.ReplicatedStorage
local modules={}
local function signal()
    local callbacks={}
    return {Connect=function(_,f) table.insert(callbacks,f) end,
        emit=function(...) for _,f in callbacks do f(...) end end}
end
local actions={}
local swipe=signal()
local wheel=signal()
local services={
    ReplicatedStorage=rs,UserInputService={InputChanged=wheel,TouchSwipe=swipe},
    TweenService={Create=function(_,o,_,prop) return {Play=function() o.Position=prop.Position end,Cancel=function() end} end}
}
local g={Players={LocalPlayer={Name="ReefTester"}},GetService=function(_,k) return services[k] end}
r.implementProperty("TextButton","Activated",function(b)
    local s=signal()
    actions[b]=s
    return s
end)
r.implementMethod("Instance","ClearAllChildren",function(p)
    for _,c in p:GetChildren() do c:Destroy() end
end)
local function load(script)
    local f=luau.load([[local r,game,require,task=...
local Color3,Instance,UDim2,UDim,Vector2,Vector3,CFrame,Enum,ColorSequence,TweenInfo,time=r.Color3,r.Instance,r.UDim2,r.UDim,r.Vector2,r.Vector3,r.CFrame,r.Enum,r.ColorSequence,{new=function() end},os.clock
]]..script.Source)
    modules[script.Name]=f(r,g,function(m) return modules[m.Name] end,{delay=function(_,cb) cb() end})
end
for _,m in {rs.Atlas,rs.Motion,rs.Dive,rs.Kit,rs.Phone} do load(m) end
local p=require("../src/Rules")(modules.Atlas,math.random,{}).fresh()
p.bag={{id=1,key=1,slot=1}}
p.clips={{key=1,id=1,likes=2,views=20,dislikes=3,comments={{"pete","great!"}},posted=true},{key=2,id=4,likes=0,views=0,dislikes=0,comments={},posted=false}}
local other=table.clone(p.clips[1])
other.author="Visitor"
other.key="Visitor#1"
local state={p=p,scores={{"ReefTester",0,0}},public={other}}
local gui=r.Instance.new("ScreenGui")
local called
local api=modules.Phone(gui,state,function(...) called={...} end,print)
local function click(label)
    for _,b in gui:GetDescendants() do
        if b:IsA("TextButton") and b.Text==label then actions[b].emit() return end
    end
    error("Missing button "..label)
end
local shell=gui.DriftPhone
for _,size in {r.Vector2.new(1440,900),r.Vector2.new(390,844),r.Vector2.new(844,390),r.Vector2.new(320,568)} do
    for _,name in {"Home","Waters","TideFeed","Drafts","Profile","Comments","Pods","Manage","Base","Gear","Codes","Ranks","Likes","Exchange","quote","final"} do
        api.open(name,1)
        api.frame(1,size)
        local scale=shell.UIScale.Scale
        assert(shell.Size.X.Offset*scale<=size.X and shell.Size.Y.Offset*scale<=size.Y)
        assert(api.current()==name)
    end
    api.open("TideFeed")
    swipe.emit(r.Enum.SwipeDirection.Up)
    click("Comments  ·  1")
    assert(api.current()=="Comments")
    api.open("Drafts")
    click("Post")
    assert(called[1]=="Post" and called[2]==2)
    api.open("Pods")
    click("Manage")
    click("Place")
    assert(called[1]=="Pod")
    api.open("Exchange")
    click("Sell")
    assert(called[1]=="Quote")
    api.open("final",1)
    click("Yes, sell for $75")
    assert(called[1]=="Sell" and called[3]==2)
    api.close()
    print("PASS • 16 phone screens + callbacks at",size)
end
-- Now execute Play with the embedded Phone module, emulating Roblox's frame and remote signals.
local work=game.Workspace
local wireEvent=signal()
local player=g.Players.LocalPlayer
local pg=r.Instance.new("PlayerGui")
function player:WaitForChild() return pg end
player.Character=r.Instance.new("Model")
local root=r.Instance.new("Part")
root.Name="HumanoidRootPart"
root.CFrame=work.Harbour.Jetty1.Cast.CFrame
root.Parent=player.Character
player.CharacterRemoving=signal()
services.Players=g.Players
services.UserInputService.InputBegan=signal()
services.RunService={RenderStepped=signal()}
local add,remove=signal(),signal()
services.CollectionService={GetInstanceAddedSignal=function() return add end,GetInstanceRemovedSignal=function() return remove end,GetTagged=function() return {} end}
services.ProximityPromptService={PromptTriggered=signal()}
local serverTime=100
local dim=r.Vector2.new(1400,860)
r.implementMethod("Model","PivotTo",function(m,cf)
    local delta=cf*m.PrimaryPart.CFrame:Inverse()
    for _,obj in m:GetDescendants() do
        if obj:IsA("BasePart") then obj.CFrame=delta*obj.CFrame end
    end
end)
work.CurrentCamera.CameraType=r.Enum.CameraType.Custom
work.CurrentCamera.Focus=r.CFrame.new(1,2,3)
r.implementMethod("Workspace","GetServerTimeNow",function() return serverTime end)
r.implementMethod("Instance","WaitForChild",function(m,k) return m[k] end)
r.implementProperty("RemoteEvent","OnClientEvent",function() return wireEvent end)
local rules=require("../src/Rules")(modules.Atlas,math.random,{})
local session
r.implementMethod("RemoteEvent","FireServer",function(_,op,a,b)
    if op=="Sync" then
        wireEvent.emit("State",session.p,false,"","init",nil,"Plot1")
        return
    end
    local msg,event=rules.act(session,op,a,b,serverTime,function() return true end)
    if session.battle then wireEvent.emit("Fight",session.battle,msg) else wireEvent.emit("State",session.p,false,msg,event,a) end
end)
session={p=rules.fresh()}
-- Lune has no display size or Position alias. Supply those reads explicitly.
local play=game.StarterPlayer.StarterPlayerScripts.Play.Source:gsub("gui.AbsoluteSize","viewport()"):gsub("root.Position","root.CFrame.Position"):gsub("Cast.Position","Cast.CFrame.Position")
local fn=luau.load([[local r,game,workspace,require,task,time,viewport=...
local Color3,Instance,UDim2,UDim,Vector2,Vector3,CFrame,Enum,ColorSequence=r.Color3,r.Instance,r.UDim2,r.UDim,r.Vector2,r.Vector3,r.CFrame,r.Enum,r.ColorSequence
]]..play)
fn(r,g,work,function(m) return modules[m.Name] end,{delay=function(_,cb) cb() end,wait=function() end,spawn=function() end},function() return serverTime end,function() return dim end)
gui=pg.ReelAura
local function frame(t)
    serverTime=t
    local msg,event=rules.tick(session,t)
    if event then wireEvent.emit("State",session.p,session.battle or false,msg,event) end
    services.RunService.RenderStepped.emit()
end
if require("@lune/process").args[1]=="movie" then
    local rec=require("../art/Frames")
    dim=r.Vector2.new(1280,720)
    -- Fix the rarity roll for a reproducible five-level example.
    rules=require("../src/Rules")(modules.Atlas,function() return 1 end,{})
    return rec(work,player,gui,rs,session,frame,function(...) rs.Tide:FireServer(...) end,modules.Atlas,24)
end
for _,touch in {false,true} do
    services.UserInputService.TouchEnabled=touch
    if touch then dim=r.Vector2.new(375,812) end
    session={p=rules.fresh()}
    rs.Tide:FireServer("Sync")
    frame(serverTime+1)
    click("CAST   /   Sunbell Bay")
    local b=session.battle
    frame(b.cast+.5*b.speed)
    local function input(key,text)
        if touch then click(text) else services.UserInputService.InputBegan.emit({KeyCode=r.Enum.KeyCode[key]},false) end
    end
    input("E","REEL")
    frame(b.start-.7)
    input("Q","DODGE")
    frame(b.start+.4)
    input("E","STRIKE")
    frame(serverTime+.1)
    assert(session.p.bag[1].slot==0)
    assert(gui:FindFirstChild("Catch result",true).Visible and work.LocalCatch.Celebration)
    assert(work.CurrentCamera["Reel focus"] and not work.LocalCatch:FindFirstChild("Reef canyon"))
    if touch then click("Continue") else frame(serverTime+modules.Atlas.encore+.1) end
    assert(not work:FindFirstChild("LocalCatch") and not work.CurrentCamera:FindFirstChild("Reel focus"))
    assert(work.CurrentCamera.Focus==r.CFrame.new(1,2,3))
    click("Place")
    local owner=session.p
    local slot=owner.bag[1].slot
    assert(slot>0 and modules.Atlas.income(owner)==30)
    rules.earn(owner,120)
    wireEvent.emit("Cash",owner.cash)
    frame(serverTime+120)
    assert(owner.cash==60)
    click("Post")
    assert(session.p.bag[1].slot>0 and session.p.clips[1].posted)
    click("×")
    local plot=work.Harbour.Plots.Plot1
    player.UserId=9876
    plot:SetAttribute("Owner",player.UserId)
    services.ProximityPromptService.PromptTriggered.emit(plot.Deck1.Expand.Upgrade)
    click("Buy floor    /    $60")
    assert(owner.cash==0 and owner.floors==2 and owner.bag[1].slot==slot)
    click("×")
    services.ProximityPromptService.PromptTriggered.emit(work.Harbour.Exchange.Counter.Market)
    click("Sell")
    assert(owner.cash==0 and owner.bag[1].slot==slot)
    click("Confirm $75")
    assert(owner.cash==75 and #owner.bag==0 and modules.Atlas.income(owner)==0)
    click("×")
    local serde=require("@lune/serde")
    session={p=serde.decode("json",serde.encode("json",owner))}
    rs.Tide:FireServer("Sync")
    frame(serverTime+2)
    local loaded=session.p
    assert(loaded.floors==2 and loaded.cash==75 and #loaded.bag==0)
    assert(loaded.clips[1].posted and loaded.aura==owner.aura)
    plot:SetAttribute("Owner",nil)
    print("PASS • "..(touch and "touch buttons" or "keyboard and UI").." cast, reel, dodge, strike, display, income, post, floor, confirmed sale and profile reload")
end
local atlas=modules.Atlas
local function textOnScreen(needle)
    for _,v in gui:GetDescendants() do
        if v:IsA("TextLabel") and v.Text:find(needle,1,true) then return true end
    end
end
local shoulder=r.Instance.new("Motor6D")
shoulder.Name="RightShoulder"
shoulder.Parent=player.Character
local hand=r.Instance.new("Part")
hand.Name="RightHand"
hand.Parent=player.Character
hand.CFrame=r.CFrame.new(1.2,3,-53)
local rest=r.CFrame.new(1,.5,0)
shoulder.C0=rest
for depth=1,5 do
    dim=depth%2==1 and r.Vector2.new(390,844) or r.Vector2.new(1440,900)
    local p=rules.fresh()
    p.rod=depth
    p.aura=1000
    p.serial=1
    session={p=p}
    rs.Tide:FireServer("Sync")
    frame(serverTime+1)
    rs.Tide:FireServer("Cast",1)
    local b=session.battle
    local d=atlas.list[b.id]
    assert(d.water==depth and b.dock==1)
    frame(b.begin+.35)
    local canyon=work.LocalCatch["Reef canyon"]
    assert(#canyon:GetChildren()>=depth+2 and canyon["Garden"..depth] and canyon["Level"..depth])
    assert(not canyon:FindFirstChild("Level"..(depth+1)))
    assert(canyon["Level"..depth].Pivot.CFrame.Y==-18-24*depth)
    local first=work.CurrentCamera.FieldOfView
    frame(b.begin+.39)
    assert(shoulder.C0~=rest and textOnScreen("Casting off"))
    rs.Tide:FireServer("Reel")
    assert(not b.start)
    frame(b.begin+1.15)
    assert(first~=work.CurrentCamera.FieldOfView)
    frame(b.begin+atlas.throw)
    assert(gui["Spray wipe"].Visible)
    for n=1,depth do
        frame(b.begin+atlas.throw+atlas.sink*(n-.15))
        assert(textOnScreen("Level "..n.."   /   "..atlas.waters[n][1]))
        local offset=work.CurrentCamera.CFrame.Y-(-18-24*(n-.15))
        assert(offset>.69 and offset<7.2 and work.CurrentCamera.CFrame.LookVector.Y<0)
    end
    frame(b.cast-.88)
    assert(work.LocalCatch[d.name].Contour.FillTransparency<.1)
    frame(b.cast-.24)
    assert(work.LocalCatch[d.name].Contour.FillTransparency>.99)
    assert(textOnScreen(d.name) and shoulder.C0==rest)
    frame(b.cast+.5*b.speed)
    assert(textOnScreen("Need "..d.aura.." Aura    /    You have 1000"))
    click("Leave")
    assert(not work:FindFirstChild("LocalCatch") and work.CurrentCamera.CameraType==r.Enum.CameraType.Custom)
end
rs.Tide:FireServer("Cast",1)
frame(serverTime+.4)
click("Leave")
assert(shoulder.C0==rest and not work:FindFirstChild("LocalCatch"))
print("PASS • isolated canyon sets, lens, silhouette, splash, manual and automatic victory exits")
print("PASS • cast shoulder pose, hook follow, levels 1–5, caught species, Aura, blocked early reel, camera and arm restore")

-- A release has its own hero title, no confetti, and must lead to Drafts.
local normalRules=rules
rules=require("../src/Rules")(atlas,function() return 1 end,{})
session={p=rules.fresh()}
session.p.serial=1
rs.Tide:FireServer("Sync")
rs.Tide:FireServer("Cast",1)
local battle=session.battle
frame(battle.cast+.5*battle.speed)
assert(textOnScreen("Need 35 Aura"))
rs.Tide:FireServer("Reel")
for i=1,battle.life do
    local hit=atlas.wave(battle,i)
    frame(hit-.42)
    rs.Tide:FireServer("Dodge")
    frame(hit+.43)
    rs.Tide:FireServer("Strike")
end
frame(serverTime+.36)
assert(not session.battle and textOnScreen("RELEASED") and #session.p.bag==0)
assert(not work.LocalCatch:FindFirstChild("Celebration"))
click("Continue")
assert(not work:FindFirstChild("LocalCatch") and not work.CurrentCamera:FindFirstChild("Reel focus"))
click("Post")
assert(session.p.clips[1].posted)
click("×")
rules=normalRules
local pool=work.Harbour.Jetty1["Reef pass"]["Lagoon falls"]
work.CurrentCamera.CFrame=r.CFrame.lookAt(r.Vector3.new(0,8,-83),pool.Chute.CFrame.Position)
frame(serverTime+.25)
local glint=pool.Glint.CFrame
frame(serverTime+.18)
assert(glint~=pool.Glint.CFrame)
print("PASS • low Aura release camera, no award or confetti, postable draft and waterfall motion")

local pod=work.Harbour.Plots.Plot1.Deck1.Pod8
local anchor=pod.Anchor:Clone()
anchor.Parent=pod
anchor.Name="Occupant"
anchor:SetAttribute("Species",25)
add.emit(anchor)
work.CurrentCamera.CFrame=r.CFrame.lookAt(anchor.CFrame.Position+r.Vector3.new(0,0,-15),anchor.CFrame.Position)
frame(serverTime+.6)
assert(anchor:FindFirstChild("The Abyssal King"))
work.CurrentCamera.CFrame=r.CFrame.new(0,200,0)
frame(serverTime+.6)
assert(not anchor:FindFirstChild("The Abyssal King"))
work.CurrentCamera.CFrame=r.CFrame.lookAt(anchor.CFrame.Position+r.Vector3.new(0,0,-9),anchor.CFrame.Position)
frame(serverTime+.6)
assert(anchor:FindFirstChild("The Abyssal King"))
remove.emit(anchor)
assert(not anchor:FindFirstChild("The Abyssal King"))
print("PASS • display from replicated pod anchor, distance culling, reload and removal")

for _,key in {"Gear","Fish","Base","Sell","Phone","Pods"} do
    local b=gui:FindFirstChild(key,true)
    assert(b and b:IsA("TextButton") and b:FindFirstChildOfClass("ViewportFrame"))
end
services.ProximityPromptService.PromptTriggered.emit({Name="Equipment"})
assert(textOnScreen("Harbour market"))
click("×")
assert(work.Harbour.Plots.Plot1:FindFirstChild("Home beacon"))
print("PASS • six 3D HUD icons, tackle shop interaction and owner beacon")
