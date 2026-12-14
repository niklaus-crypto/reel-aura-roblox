local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local SS=game:GetService("ServerStorage")
local A=require(RS.Atlas)
local Rules=require(script.Parent.Rules)(A,math.random,require(script.Parent.Codes))
local Save=require(script.Parent.Save)
local wire=RS.Tide
local port=workspace.Harbour
local sessions,claims,pending={},{},{}
local function now() return workspace:GetServerTimeNow() end
local function send(player,s,msg,event,key)
    -- Keep frequently changing combat packets independent of inventory size.
    if s.battle and event~="init" then
        wire:FireClient(player,"Fight",s.battle,msg or "")
        return
    end
    wire:FireClient(player,"State",s.p,s.battle or false,msg or "",event or "",key,s.plot.Name)
end
-- Only posted highlights are shared. Drafts, bag IDs, codes and balances stay private.
local function broadcast()
    local rows={}
    for pl,s in pairs(sessions) do
        if not s.closing then
            local count=0
            for _,m in ipairs(s.p.clips) do
                if m.posted then
                    local clip=table.clone(m)
                    clip.author=pl.Name
                    clip.key=pl.Name.."#"..m.key
                    clip.fanCount=s.p.followers
                    table.insert(rows,clip)
                    count+=1
                    if count>=4 then break end
                end
            end
        end
    end
    table.sort(rows,function(a,b) return (a.date or 0)>(b.date or 0) end)
    wire:FireAllClients("Public",rows)
end
local function theme(plot,asset)
    local accent=Color3.fromHex(plot:GetAttribute("Accent"))
    for _,obj in asset:GetDescendants() do
        if obj.Name=="Accent" then obj.Color=accent end
    end
end
local function publicGallery(plot,show)
    local i=plot:GetAttribute("Gallery")
    if show then plot.Deck1.Owner.Lettering.Title.Text=A.galleryNames[i] end
    for j,id in ipairs(A.exhibits[i]) do
        local pod=plot.Deck1["Pod"..j]
        local example=pod:FindFirstChild("Exhibit")
        if example then example:Destroy() end
        if show then
            local d=A.list[id]
            local label=pod.Plate.Lettering.Title
            label.Text=A.plate(d)
            label.TextColor3=Color3.fromHex(A.colors[d.tier])
            local marker=pod.Anchor:Clone()
            marker.Name="Exhibit"
            marker:SetAttribute("Species",id)
            marker.Parent=pod
            marker:AddTag("Swimmer")
        end
    end
end
for _,plot in port.Plots:GetChildren() do
    local preview=plot:FindFirstChild("StudioExhibit")
    if preview then preview:Destroy() end
    publicGallery(plot,true)
end
local function build(s)
    local plot,p=s.plot,s.p
    local origin=plot.Marker.CFrame
    plot.Crown:PivotTo(origin*CFrame.new(0,12*p.floors,0))
    for i=1,p.floors do
        local deck=plot:FindFirstChild("Deck"..i)
        if not deck then
            deck=SS.Deck2:Clone()
            deck.Name="Deck"..i
            deck:PivotTo(origin*CFrame.new(0,12*(i-1)-.45,17))
            theme(plot,deck)
            deck.Parent=plot
            local stairs=SS.Upstage:Clone()
            stairs.Name="Stairs"..i
            stairs:PivotTo(origin*CFrame.new(0,12*(i-2),0))
            stairs.Parent=plot
        end
        for j=1,A.pods do
            local slot=(i-1)*A.pods+j
            local pod=deck["Pod"..j]
            local data
            for _,m in ipairs(p.bag) do if m.slot==slot then data=m break end end
            local label=pod.Plate.Lettering.Title
            local old=pod:FindFirstChild("Occupant")
            if old and (not data or data.key~=old:GetAttribute("Key")) then old:Destroy() old=nil end
            if data then
                local d=A.look(data)
                label.Text=A.plate(d)
                label.TextColor3=Color3.fromHex(A.colors[d.tier])
                if not old then
                    -- Replicate one authoritative anchor instead of the parts of up to 160 animated pets.
                    local pet=pod.Anchor:Clone()
                    pet.Name="Occupant"
                    pet:SetAttribute("Key",data.key)
                    pet:SetAttribute("Species",data.id)
                    pet:SetAttribute("Mutation",data.mut or 0)
                    pet:SetAttribute("Growth",data.size or 1)
                    pet.Parent=pod
                    pet:AddTag("Swimmer")
                end
            else
                label.Text="POD  "..slot
                label.TextColor3=Color3.fromHex("FFF8DB")
            end
        end
    end
end
local function release(player)
    local s=sessions[player]
    if not s or s.closing then return end
    s.closing=true
    broadcast()
    local plot=s.plot
    for _,v in plot:GetChildren() do if v:IsA("Model") then v:Destroy() end end
    local blank=SS.Deck1:Clone()
    blank:PivotTo(plot.Marker.CFrame*CFrame.new(0,-.45,17))
    theme(plot,blank)
    blank.Parent=plot
    local top=SS.Crown:Clone()
    top:PivotTo(plot.Marker.CFrame*CFrame.new(0,12,0))
    theme(plot,top)
    top.Parent=plot
    publicGallery(plot,true)
    plot:SetAttribute("Owner",nil)
    claims[plot]=nil
    if not Save.write(s,true) then warn("Could not release profile",s.key) end
    sessions[player]=nil
end
local function join(player)
    if pending[player] or sessions[player] then return end
    local plot
    for _,m in port.Plots:GetChildren() do if not claims[m] then plot=m break end end
    if not plot then player:Kick("Harbour full • please join another server") return end
    claims[plot]=player
    pending[player]=true
    local s=Save.open(player.UserId,Rules.fresh)
    if not s or player.Parent~=Players then
        claims[plot]=nil
        if s then Save.write(s,true) else player:Kick("Profile busy or unavailable. Please rejoin shortly.") end
        pending[player]=nil
        return
    end
    pending[player]=nil
    sessions[player]=s
    -- The previous layout had 24 total slots. All old indices fit the new layout.
    s.p.floors=math.clamp(s.p.floors,1,A.limit)
    s.plot=plot
    s.earned=now()
    publicGallery(plot,false)
    plot:SetAttribute("Owner",player.UserId)
    plot.Deck1.Owner.Lettering.Title.Text=player.Name.."'s Aquarium"
    build(s)
    send(player,s,"","init")
    broadcast()
end
local function position(player)
    local ch=player.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    if root then return root.CFrame.Position end
end
local function travel(player,dest,face)
    local ch=player.Character
    if ch and ch:FindFirstChild("HumanoidRootPart") then
        ch:PivotTo(CFrame.lookAt(dest,Vector3.new(face.X,dest.Y,face.Z)))
        ch.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
    end
end
local function accrue(s,t)
    Rules.earn(s.p,math.max(0,t-s.earned))
    s.earned=t
end
wire.OnServerEvent:Connect(function(player,op,a,b)
    local s=sessions[player]
    if not s or s.closing or typeof(op)~="string" or #op>16 then return end
    local t=now()
    if not s.reset or t>s.reset then s.reset=t+1 s.calls=0 end
    s.calls+=1
    if s.calls>16 then return end
    for _,v in pairs({a,b}) do
        if typeof(v)=="number" then
            if not (math.abs(v)<1e9 and v%1==0) then return end
        elseif typeof(v)=="string" then
            if #v>40 then return end
        elseif typeof(v)~="boolean" then return end
    end
    if op=="Sync" then
        if not s.lastSync or t-s.lastSync>1.5 then
            s.lastSync=t
            send(player,s,"","init")
            broadcast()
        end
        return
    end
    local pos=position(player)
    if not pos then return end
    local home=s.plot.Marker.CFrame.Position
    local market=port.Exchange.Counter.CFrame.Position
    local function near(where,i)
        if where=="home" then return (pos-home).Magnitude<32 end
        if where=="market" then return (pos-market).Magnitude<17 end
        if where=="dock" then return (pos-port["Jetty"..i].Cast.CFrame.Position).Magnitude<11 end
    end
    if not s.battle and op=="Go" then
        s.charge=nil
        s.target=(b==true and A.waters[a]) and a or nil
        if a=="home" then travel(player,home+Vector3.new(-5,4,-17),home+Vector3.new(-5,0,0))
        elseif a=="market" then travel(player,market+Vector3.new(0,3,-8),market)
        elseif A.waters[a] then
            local ring=port["Jetty"..a].Cast.CFrame.Position
            travel(player,ring+Vector3.new(0,4,0),ring+Vector3.new(0,4,-20))
        else return end
        send(player,s,"","arrival",a)
        return
    end
    accrue(s,t)
    local msg,event=Rules.act(s,op,a,b,t,near)
    if op=="Cast" and event=="fight" then
        local ring=port["Jetty"..s.battle.dock].Cast.CFrame.Position
        travel(player,ring+Vector3.new(0,3.2,0),ring+Vector3.new(0,3.2,-12))
    end
    if event=="base" or event=="sold" then build(s) end
    if msg or event then send(player,s,msg,event,a) end
    if event=="posted" then broadcast() end
end)
Players.PlayerRemoving:Connect(release)
Players.PlayerAdded:Connect(join)
for _,player in Players:GetPlayers() do task.spawn(join,player) end
task.spawn(function()
    local last,rank=0,0
    while task.wait(.07) do
        local t=now()
        local payout=t-last>=1
        local boards=t-rank>=5
        if boards then rank=t end
        if payout then last=t end
        local scores={}
        for player,s in pairs(sessions) do
            if s.closing then continue end
            if s.battle then
                local msg,event=Rules.tick(s,t)
                if event then send(player,s,msg,event) end
            end
            if payout then
                accrue(s,t)
                wire:FireClient(player,"Cash",s.p.cash)
                if os.time()-s.saved>125 then player:Kick("Save service offline • reconnect shortly")
                elseif os.time()-s.saved>45 and not s.writing and (not s.retry or t>s.retry) then
                    s.retry=t+12
                    task.spawn(Save.write,s,false)
                end
            end
            if boards then table.insert(scores,{player.Name,s.p.followers,s.p.likes}) end
        end
        if boards then
            wire:FireAllClients("Scores",scores)
            for j,k in ipairs({"Followers","Likes"}) do
                table.sort(scores,function(a,b) return a[j+1]>b[j+1] end)
                local lines={string.upper(k),""}
                for i,row in ipairs(scores) do
                    table.insert(lines,i..".   "..row[1].."     "..row[j+1])
                end
                port["Hall of Fame"][k].Lettering.Title.Text=table.concat(lines,"\n")
            end
        end
    end
end)
game:BindToClose(function()
    for player in pairs(sessions) do task.spawn(release,player) end
    local start=os.clock()
    while (next(sessions) or next(pending)) and os.clock()-start<28 do task.wait(.2) end
end)
