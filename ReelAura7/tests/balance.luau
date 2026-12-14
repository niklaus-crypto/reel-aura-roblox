local A=require("../src/Atlas")
local factory=require("../src/Rules")
local function yes() return true end
local function no() return false end
local values={9000,5000,2500,1000,200,40,1}
for water,w in ipairs(A.waters) do
    for tier,v in ipairs(values) do
        local R=factory(A,function(_,top) return top==10000 and v or top==1000 and 1 or 100 end,{})
        local p=R.fresh()
        local s={p=p,target=water}
        R.act(s,"Cast",water,nil,0,no)
        assert(not s.battle)
        if water>1 then
            R.act(s,"Cast",water,nil,0,yes)
            assert(not s.battle)
            p.aura=1000
            R.act(s,"Cast",water,nil,0,yes)
            assert(not s.battle)
        end
        p.serial=2
        p.rod=5
        p.aura=1000
        R.act(s,"Cast",water,nil,0,yes)
        local b=s.battle
        assert(b.id==A.pool[water][tier])
        local d=A.list[b.id]
        if tier>1 then assert(d.sale>A.list[A.pool[water][tier-1]].sale) end
        R.act(s,"Reel",nil,nil,b.cast,yes)
        assert(not b.start)
        R.act(s,"Reel",nil,nil,b.cast+1.5*b.speed,yes)
        for n=1,b.life do
            local t=A.wave(b,n)
            R.act(s,"Dodge",nil,nil,t-.4,yes)
            R.tick(s,t+.16)
            R.act(s,"Strike",nil,nil,t+.51,yes)
        end
        assert(not s.battle and p.bag[1].id==b.id)
        R.act(s,"Pod",3,1,0,yes)
        assert(A.income(p)==d.rate)
        R.act(s,"Sell",3,1,0,yes)
        assert(p.cash==0)
        R.act(s,"Quote",3,nil,0,yes)
        R.act(s,"Sell",3,1,41,yes)
        assert(p.cash==0)
        R.act(s,"Quote",3,nil,42,yes)
        R.act(s,"Sell",3,1,43,yes)
        if tier>=4 then
            assert(p.cash==0 and #p.bag==1)
            R.act(s,"Sell",3,2,44,yes)
        end
        assert(p.cash==d.sale and #p.bag==0 and A.income(p)==0)
    end
end
local R=factory(A,function(_,n) return n end,{})
local p=R.fresh()
local s={p=p}
p.cash=1000000
p.followers=25
local function act(op,a,b) R.act(s,op,a,b,0,yes) end
for i=2,5 do act("Rod",i) end
assert(p.rod==5)
for i=1,A.limit-1 do act("Floor",i) assert(p.floors==i+1) end
p.bag={{id=1,key=11,slot=1},{id=5,key=13,slot=0}}
act("Pod",13,1)
assert(p.bag[1].slot==0 and p.bag[2].slot==1)
act("Pod",13,33)
assert(p.bag[2].slot==1)
act("Pod",13,0)
assert(A.income(p)==0)
act("Role","Creator")
act("Relic","Prism")
local clip={key=1,id=1,views=0,likes=0,dislikes=0,follows=0,comments={}}
p.clips={clip}
local money=p.cash
act("Post",1,true)
assert(p.cash==money+80 and clip.brand=="FINO" and clip.views==90 and p.aura==-90)
act("Promote",1)
assert(p.cash==money+80-A.promote and clip.views==150 and clip.likes==0 and p.aura==-150)
act("Role","Hunter")
act("Relic","Shell")
act("Cast",1)
assert(s.battle.hp==5)
R.tick(s,25)
assert(not s.battle)
act("Role","Angler")
act("Cast",1)
R.act(s,"Reel",nil,nil,s.battle.cast+1.075,yes)
R.tick(s,35)
assert(not s.battle)
print("PASS • all 35 encounter outcomes, Aura and rod gates, prices, expiry, rare confirmations, swaps, roles, relics, sponsor, zero-like promotion and timeouts")
local low={p=R.fresh()}
low.p.serial=1
local mythic=factory(A,function() return 1 end,{})
mythic.act(low,"Cast",1,nil,0,yes)
local b=low.battle
mythic.act(low,"Reel",nil,nil,b.cast+b.speed/2,yes)
for n=1,b.life do
    local t=A.wave(b,n)
    mythic.act(low,"Dodge",nil,nil,t-.55,yes)
    mythic.act(low,"Strike",nil,nil,t+.45,yes)
end
assert(#low.p.bag==0 and #low.p.clips==1 and not low.p.clips[1].tamed and low.p.clips[1].id==34)
print("PASS • low Aura win earns a release draft without awarding the monster")
R=factory(A,function(_,n) return n==1000 and 1 or n end,{})
local auto={p=R.fresh()}
auto.p.serial=12
auto.p.rod=5
auto.p.aura=300
R.act(auto,"Cast",1,nil,1,yes)
assert(auto.battle.id==18 and auto.battle.dock==1)
auto.battle=nil
auto.p.rod=2
auto.p.aura=999
R.act(auto,"Cast",1,nil,1,yes)
assert(auto.battle.id==10)
auto.battle=nil
auto.target=1
R.act(auto,"Cast",1,nil,1,yes)
assert(auto.battle.id==1)
print("PASS • automatic depth respects both gates and explicit shallow target")
