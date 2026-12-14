-- No Roblox services. The server supplies time, randomness and location.
return function(A,random,codes)
local R={}
function R.fresh()
    return {cash=0,credit=0,aura=0,floors=1,rod=1,bag={},serial=0,roles={},role="",relics={},
        followers=0,likes=0,dislikes=0,clips={},seen={},used={}}
end
function R.earn(p,seconds)
    local ticks=p.credit+A.income(p)*seconds
    p.cash+=math.floor(ticks/60)
    p.credit=ticks%60
end
local function find(list,key)
    for j,m in ipairs(list) do if m.key==key then return m,j end end
end
local function spend(p,cost)
    if cost>p.cash then return false end
    p.cash-=cost
    return true
end
local function roll(rod)
    local r=random(1,10000)
    if r<=4+2*rod then return 7 end
    if r<=27+7*rod then return 6 end
    r/=10
    if r<=10+5*rod then return 5 end
    if r<=55+11*rod then return 4 end
    if r<=170+21*rod then return 3 end
    if r<=430+25*rod then return 2 end
    return 1
end
local function finish(s)
    local p,b=s.p,s.battle
    local d=A.look(b)
    s.battle=nil
    p.serial+=1
    local key=p.serial
    local won=d.aura==0 or p.aura>=d.aura
    if won then table.insert(p.bag,1,{id=b.id,size=b.size,mut=b.mut,key=key,slot=0}) end
    table.insert(p.clips,1,{id=b.id,size=b.size,mut=b.mut,key=key,tamed=won,posted=false,likes=0,dislikes=0,views=0,follows=0,comments={}})
    if #p.clips>120 then table.remove(p.clips) end
    return (won and d.title.." in storage!" or "Released • needs "..d.aura.." Aura").."   + Draft","win"
end
function R.tick(s,t)
    local b=s.battle
    if not b then return end
    if not b.start then
        if t>b.cast+16 then s.battle=nil return "The line went slack","end" end
        return
    end
    if t>A.wave(b,13) then s.battle=nil return "It slipped away!","end" end
    local changed=false
    while t>=A.wave(b,b.nextHit)+.12 do
        if b.dodge~=b.nextHit then b.hp-=1 end
        b.nextHit+=1
        changed=true
        if b.hp<=0 then s.battle=nil return "It escaped • dodge before impact","end" end
    end
    if changed then return "","fight" end
end
local function combat(s,op,t)
    local b=s.battle
    if op=="Leave" then s.battle=nil return "Back on the dock","end" end
    if not b.start then
        if op~="Reel" or t<b.cast or t>b.cast+16 or t<(b.retry or 0) then return end
        if math.abs(A.cursor(b,t)-.5)>b.width/2+.045 then
            b.retry=t+.5
            return "Wait for the mint band"
        end
        b.start=t+2.25
        b.nextHit=1
        return "","fight"
    end
    local msg,event=R.tick(s,t)
    if not s.battle then return msg,event end
    local n=b.nextHit
    local untilHit=A.wave(b,n)-t
    if op=="Dodge" and untilHit<=b.window and untilHit>=-.12 then
        if b.dodge~=n then b.dodgedAt=t end
        b.dodge=n
        return "","fight"
    elseif op=="Strike" then
        local hit=n-1
        local age=t-A.wave(b,hit)
        if hit>=1 and b.dodge==hit and b.last~=hit and age<=b.period-b.window-.08 then
            b.struckAt=t
            b.last=hit
            b.life-=1
            if b.life==0 then return finish(s) end
            return "","fight"
        end
    end
    return msg or "Watch the timing",event
end
local first={"kelp","nova","dock","sandy","capt","pixel","reef","mango","lil","miso","pearl","briny","tuna","atlas","sora"}
local last={"Skips","Bubble","Loops","Tan","Drift","Sails","Park","Vee","Waves","Kid","Ray","Fin","Plays","Reels"}
local function pick(a) return a[random(1,#a)] end
local function audience(p,m,count)
    local d=A.look(m)
    local tier=d.tier
    local before=p.aura
    local hearts,subs,down=0,0,0
    local replies={
        "How long did "..d.name.." take?",
        "Heading to "..A.waters[d.water][1].." now!",
        d.mut>0 and "The "..A.mutations[d.mut].name.." mutation on "..d.name.."!!" or "Look at the "..d.trait.."!",
        m.tamed and "Put "..d.name.." in the front tank!" or "Come back with "..d.aura.." Aura!",
        tier>=4 and "A "..A.tiers[tier].." on my feed?!" or "How do you dodge "..d.attack.."?",
        "That last hit on "..d.name.." was close.",
    }
    for i=1,count do
        local n=random(1,100)
        if n<=18+10*tier then
            hearts+=1
            if random(1,100)<=12+7*tier then subs+=1 end
        elseif n>94 then down+=1 end
        if random(1,100)<=6+4*tier then
            table.insert(m.comments,1,{pick(first)..pick(last)..random(1,99),pick(replies)})
            if #m.comments>12 then table.remove(m.comments) end
        end
    end
    m.views+=count
    m.likes+=hearts
    m.dislikes+=down
    m.follows+=subs
    p.likes+=hearts
    p.dislikes+=down
    p.followers+=subs
    p.aura+=5*subs+hearts-down
    return string.format("%d views   •   %+d Aura   •   +%d fans",count,p.aura-before,subs)
end
local poor="Earn more Cash in your pods"
-- All inventory keys are scoped to the caller's session. No target player argument.
function R.act(s,op,a,b,t,near)
    local p=s.p
    if s.battle then return combat(s,op,t) end
    if op=="Charge" then
        if not A.waters[a] or not near("dock",a) then return end
        s.charge={at=t,dock=a}
        return "","charging"
    elseif op=="Cast" then
        local water=A.waters[a]
        if not water or not near("dock",a) then return "Stand on the casting ring" end
        if #p.bag>=120 then return "Storage full • sell a catch" end
        if a>1 and p.aura<water[2] then return "Needs "..water[2].." Aura" end
        if p.rod<water[3] then return "Needs "..A.rods[water[3]][1].." rod" end
        local dock=a
        local power=50
        local charge=s.charge
        if charge and charge.dock==dock then power=A.power(t-charge.at) end
        s.charge=nil
        local ceiling=s.target==dock and a or A.depth(p)
        a=A.rollDepth(ceiling,power,random)
        local intro=p.serial==0 and a==1
        local id=A.pool[a][intro and 1 or roll(p.rod)]
        local mutation=not intro and random(1,100)<=18 and random(1,#A.mutations) or 0
        local grow=intro and 100 or random(1,100)
        local size=grow<=4 and 3 or grow<=22 and 2 or 1
        local d=A.look({id=id,mut=mutation,size=size})
        local period=({puff=2.85,ray=2.42,leviathan=2.1,crab=2.6,squid=2.48,shark=2.26})[d.kind] or 2.5
        s.battle={id=id,dock=dock,power=power,mut=mutation,size=size,begin=t,reveal=A.revealTime(d),cast=t+A.throw+A.sink*a+A.revealTime(d),speed=intro and 2.15 or 1.33-.07*(a-1),
            width=intro and .68 or .32+.04*p.rod+(p.role=="Angler" and .17 or 0),
            life=intro and 1 or 1+math.ceil(d.tier/2)+(mutation>0 and 1 or 0),hp=(p.role=="Hunter" and 4 or 3)+(p.relics.Shell and 1 or 0),
            window=intro and 1.55 or .85+.08*(5-d.tier),period=period+(id%5)*.046}
        return "","fight"
    elseif op=="Pod" then
        local m=find(p.bag,a)
        if not m or type(b)~="number" or b%1~=0 or b<0 or b>A.pods*p.floors then return end
        if b>0 then
            for _,other in p.bag do
                if other.slot==b then other.slot=m.slot break end
            end
        end
        m.slot=b
        return b==0 and "Moved to storage" or "Swimming in pod "..b,"base"
    elseif op=="Floor" then
        if not near("home") then return "Visit your own plot" end
        if p.floors>=A.limit or a~=p.floors then return end
        if not spend(p,A.floorCost(a)) then return poor end
        p.floors+=1
        return "Eight new pods upstairs","base"
    elseif op=="Quote" or op=="Sell" then
        if not near("market") then return "Visit the Fish Exchange" end
        local m,j=find(p.bag,a)
        if not m then return end
        local d=A.look(m)
        if op=="Quote" then
            s.quote={key=a,expires=t+40,step=1}
            return "","quote"
        end
        local q=s.quote
        if not q or q.key~=a or t>q.expires then return "Request a new quote" end
        if d.tier>=4 and q.step==1 then q.step=2 return "","final" end
        if b~=q.step then return end
        s.quote=nil
        p.cash+=d.sale
        table.remove(p.bag,j)
        return "Sold "..d.name.."   +$"..d.sale,"sold"
    elseif op=="Rod" then
        local item=A.rods[p.rod+1]
        if not item or p.rod+1~=a then return end
        if not spend(p,item[2]) then return poor end
        p.rod+=1
        return item[1].." equipped","refresh"
    elseif op=="Role" or op=="Relic" then
        local role=op=="Role"
        local cost=(role and A.roles or A.relics)[a]
        local owned=role and p.roles or p.relics
        if not cost or (not owned[a] and not spend(p,cost)) then return poor end
        owned[a]=true
        if role then p.role=a end
        return a.." equipped","refresh"
    elseif op=="Code" and type(a)=="string" then
        a=string.upper(a):gsub("%s","")
        if not codes[a] then return "Unknown code" end
        if p.used[a] then return "Already redeemed" end
        p.used[a]=true
        p.cash+=codes[a]
        return "Redeemed   +$"..codes[a],"refresh"
    elseif op=="Post" or op=="Promote" then
        local m=find(p.clips,a)
        if not m then return end
        local count=20+math.min(100,math.floor(math.sqrt(p.followers)))
        if op=="Post" then
            if m.posted then return end
            if b==true then
                if p.followers<A.sponsor then return "Reach "..A.sponsor.." followers" end
                m.brand="FINO"
                p.cash+=80
            end
            if p.relics.Prism and not p.seen[m.id] then count+=35 end
            p.seen[m.id]=true
            m.posted=true
            m.date=math.floor(t)
            table.remove(p.clips,table.find(p.clips,m))
            table.insert(p.clips,1,m)
        else
            if not m.posted then return end
            if not spend(p,A.promote) then return poor end
            count=40
        end
        if p.role=="Creator" then count=math.floor(count*1.5) end
        return audience(p,m,count),"posted"
    end
end
return R
end
