local A=require("../src/Atlas")
local factory=require("../src/Rules")
local function yes() return true end
local function rng(a,b)
    if b==1000 then return 875 end
    if b==5 then return 4 end
    return 1
end
local R=factory(A,rng,{})
local s={p=R.fresh()}
local p=s.p
p.serial=1
p.aura=2000
p.rod=5
local function op(name,t,a,b) return R.act(s,name,a,b,t,yes) end
op("Charge",1,1)
op("Cast",1,1)
assert(s.battle.power==0 and A.look(s.battle).water==1)
op("Leave",1.5)
op("Charge",2,1)
op("Cast",3.14,1)
local b=s.battle
assert(b.power==100 and b.id==35 and b.size==3 and b.mut==4)
local d=A.look(b)
assert(d.aura==1180 and d.title=="Colossal Astral Abyssal Deceiver")
op("Reel",b.cast+b.speed*.5)
for i=1,b.life do
    op("Dodge",A.wave(b,i)-.48)
    op("Strike",A.wave(b,i)+.34)
end
assert(A.look(p.clips[1]).title==d.title)
op("Pod",50,2,1)
R.earn(p,60)
assert(p.cash==d.rate)
op("Quote",54,2)
op("Sell",55,2,1)
assert(p.cash==d.rate)
op("Sell",56,2,2)
assert(p.cash==d.rate+d.sale and A.income(p)==0)
math.randomseed(2255)
local counts={}
for _,power in {0,50,100} do
    local deep=0
    for _=1,50000 do if A.rollDepth(5,power,math.random)==5 then deep+=1 end end
    assert(math.abs((.52+.00425*power)^4-deep/50000)<.01)
    table.insert(counts,deep)
end
assert(counts[3]>counts[2] and counts[2]>counts[1])
print("PASS • 150,000 casts, deepest counts at 0 / 50 / 100% power",unpack(counts))
print("PASS • charge timing, Colossal Astral Aura, mutation in replay, display, earnings and confirmed sale")
