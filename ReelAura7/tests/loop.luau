local json=require("@lune/serde")
local A=require("../src/Atlas")
local rules=require("../src/Rules")(A,math.random,require("../src/Codes"))
math.randomseed(872)
local s={p=rules.fresh()}
local p=s.p
local function near() return true end
local function act(op,a,b,t) return rules.act(s,op,a,b,t or 0,near) end
local function check(op,a,b,t,event)
    local msg,out=act(op,a,b,t)
    assert(out==event,tostring(op).." got "..tostring(msg).."/"..tostring(out))
end
check("Cast",1,nil,0,"fight")
local f=s.battle
assert(f.id==1)
check("Reel",nil,nil,f.cast+.5*f.speed,"fight")
check("Dodge",nil,nil,f.start-.52,"fight")
check("Strike",nil,nil,f.start+.42,"win")
assert(p.bag[1].id==1 and p.clips[1].posted==false and not s.battle)
rules.earn(p,60)
assert(p.cash==0)
check("Pod",1,1,nil,"base")
assert(A.income(p)==30)
rules.earn(p,120)
assert(p.cash==60)
check("Post",1,false,nil,"posted")
assert(p.aura==5*p.followers+p.likes-p.dislikes and p.clips[1].views==20)
act("Post",1)
assert(p.clips[1].views==20)
check("Floor",1,nil,nil,"base")
assert(p.floors==2 and p.bag[1].slot==1 and p.cash==0)
local visitor={p=rules.fresh()}
local function away() return false end
local original=json.encode("json",p)
for _,op in {"Sell","Quote","Floor","Pod"} do
    rules.act(visitor,op,1,2,1,away)
end
assert(original==json.encode("json",p))
assert(not visitor.quote and visitor.p.cash==0)
check("Quote",1,nil,5,"quote")
check("Sell",1,1,6,"sold")
assert(p.cash==75 and #p.bag==0 and A.income(p)==0)
rules.earn(p,120)
check("Code","sunbell",nil,nil,"refresh")
local copy=json.decode("json",json.encode("json",p))
s.p=copy
act("Code","SUNBELL")
assert(copy.used.SUNBELL and copy.cash==150 and copy.floors==2 and #copy.bag==0 and copy.clips[1].posted)
print("PASS • catch, storage, pod, income, post, upgrade, visitor isolation, sale, save roundtrip, code")
