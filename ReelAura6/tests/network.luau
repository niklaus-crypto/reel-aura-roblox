-- Feed requests into the actual serialized server script using local substitutes for Roblox services.
local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local game=r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local work=game.Workspace
local server=game.ServerScriptService
local rs=game.ReplicatedStorage
local function sig()
    local fn
    return {Connect=function(_,f) fn=f end,emit=function(...) return fn(...) end}
end
local players={PlayerAdded=sig(),PlayerRemoving=sig(),GetPlayers=function() return {} end}
local receive=sig()
local t=5
local news={}
local uuid=0
local services={Players=players,ReplicatedStorage=rs,ServerStorage=game.ServerStorage,
    HttpService={GenerateGUID=function() uuid+=1 return tostring(uuid) end},RunService={IsStudio=function() return true end}}
local g={GetService=function(_,k) return services[k] end,BindToClose=function() end}
local task={spawn=function(f,...) return coroutine.resume(coroutine.create(f),...) end,wait=coroutine.yield}
local modules={}
local function load(script)
    local f=luau.load([[local game,workspace,script,require,task,CFrame,Vector3,Color3=...
]]..script.Source)
    modules[script.Name]=f(g,work,script,function(m) return modules[m.Name] end,task,r.CFrame,r.Vector3,r.Color3)
end
r.implementMethod("Workspace","GetServerTimeNow",function() return t end)
r.implementProperty("RemoteEvent","OnServerEvent",function() return receive end)
r.implementMethod("RemoteEvent","FireClient",function(_,player,...) news[player]={...} end)
r.implementMethod("RemoteEvent","FireAllClients",function() end)
r.implementMethod("Model","PivotTo",function(m,origin)
    local diff=origin*m.PrimaryPart.CFrame:Inverse()
    for _,part in m:GetDescendants() do
        if part:IsA("BasePart") then part.CFrame=diff*part.CFrame end
    end
end)
for _,m in {rs.Atlas,server.Codes,server.Rules,server.Save,server.Harbour} do load(m) end
local function join(id)
    local ch=r.Instance.new("Model")
    local root=r.Instance.new("Part")
    root.Name="HumanoidRootPart"
    root.Parent=ch
    ch.PrimaryPart=root
    local player={Parent=players,UserId=id,Name="Tester"..id,Character=ch}
    players.PlayerAdded.emit(player)
    return player,work.Harbour.Plots[news[player][7]]
end
local function request(player,...)
    t+=.2
    receive.emit(player,...)
    return news[player][2]
end
local owner,plot=join(1)
local guest,other=join(2)
assert(other~=plot and not plot.Deck1.Pod1:FindFirstChild("Exhibit"))
for _,open in work.Harbour.Plots:GetChildren() do
    if not open:GetAttribute("Owner") then assert(open.Deck1.Pod1.Exhibit) end
end
request(owner,"Go",1)
request(owner,"Cast",1)
local b=news[owner][2]
t=b.cast+.5*b.speed-.2
request(owner,"Reel")
t=b.start-.8
request(owner,"Dodge")
t=b.start+.2
local p=request(owner,"Strike")
assert(p.bag[1].id==1)
request(owner,"Pod",1,1)
local pod=plot.Deck1.Pod1
local sw=pod.Occupant
assert(sw.CFrame==pod.Anchor.CFrame)
t+=120
request(owner,"Post",1)
request(owner,"Go","home")
request(owner,"Floor",1)
assert(plot.Deck2 and plot.Stairs2 and sw==pod.Occupant and p.floors==2)
assert(math.abs(plot.Deck2.Pod3.Anchor.CFrame.Y-plot.Deck1.Pod3.Anchor.CFrame.Y-12)<.001)
guest.Character:PivotTo(plot.Marker.CFrame)
request(guest,"Code","SUNBELL")
request(guest,"Floor",1)
request(guest,"Pod",1,0)
request(guest,"Quote",1)
local visitor=request(guest,"Sell",1,1)
assert(visitor.floors==1 and visitor.cash==75 and sw==pod.Occupant and p.bag[1].slot==1)
players.PlayerRemoving.emit(owner)
assert(not plot:FindFirstChild("Deck2") and plot.Deck1.Pod1.Exhibit and not plot.Deck1.Pod1:FindFirstChild("Occupant"))
owner,plot=join(1)
assert(plot.Deck2 and plot.Deck1.Pod1.Occupant)
request(owner,"Go","market")
request(owner,"Quote",1)
p=request(owner,"Sell",1,1)
assert(not plot.Deck1.Pod1:FindFirstChild("Occupant") and p.cash>=75)
players.PlayerRemoving.emit(owner)
owner,plot=join(1)
p=news[owner][2]
assert(p.floors==2 and #p.bag==0 and p.clips[1].posted)
print("PASS • server entrypoint, two simulated players, preserved assignments, visitor denial, memory reconnect before and after sale")
request(owner,"Go","home")
p.cash=500000
for i=2,4 do request(owner,"Floor",i) end
assert(p.floors==4 and not plot:FindFirstChild("Deck5"))
for n=1,32 do
    p.bag[n]={id=n%35+1,key=100+n,slot=0}
end
for n=1,32 do
    request(owner,"Pod",100+n,n)
    local deck=plot["Deck"..math.ceil(n/8)]
    local j=(n-1)%8+1
    local a=deck["Pod"..j]
    assert(a.Occupant:GetAttribute("Key")==100+n)
    assert(math.abs(a.Anchor.CFrame.Z-deck.Pod1.Anchor.CFrame.Z-(j>4 and 20 or 0))<.01)
end
request(owner,"Pod",101,33)
assert(p.bag[1].slot==1)
local plots={[plot]=1,[other]=2}
for i=3,5 do
    local _,claimed=join(i)
    assert(not plots[claimed])
    plots[claimed]=i
end
local sixth={Parent=players,Name="Six",UserId=6,Kick=function(self,reason) self.refused=reason end}
players.PlayerAdded.emit(sixth)
assert(sixth.refused and #work.Harbour.Plots:GetChildren()==5)
players.PlayerRemoving.emit(owner)
owner,plot=join(1)
assert(plot.Deck4.Pod8.Occupant:GetAttribute("Key")==132)
print("PASS • 5 independent plots, sixth join refused, 4 floors, 32 occupied pods, slot 33 rejected and slot 32 restored")
