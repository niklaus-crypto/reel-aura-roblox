local fs=require("@lune/fs")
local serde=require("@lune/serde")
local luau=require("@lune/luau")
local A=require("../src/Atlas")
local R=require("../src/Rules")(A,math.random,require("../src/Codes"))
local store,fail,uuid={},false,0
local db={}
function db:UpdateAsync(key,fn)
    if fail then error("simulated outage") end
    local v=fn(store[key])
    if v then store[key]=v end
    return v
end
local http={}
function http:GenerateGUID() uuid+=1 return "token"..uuid end
function http:JSONEncode(p) return serde.encode("json",p) end
function http:JSONDecode(s) return serde.decode("json",s) end
local services={HttpService=http,RunService={IsStudio=function() return false end},
    DataStoreService={GetDataStore=function(_,name) assert(name=="ReelAura_Live_1") return db end}}
local game={GetService=function(_,key) return services[key] end}
local save=luau.load("local game,task,warn=...\n"..fs.readFile("src/Save.luau"))(game,{wait=function() end},function() end)
local old=save.open(77,R.fresh)
assert(not save.open(77,R.fresh))
old.p.floors=2
old.p.bag={{id=1,slot=5,key=1}}
old.p.serial=1
old.p.cash=316
old.p.aura=33
old.p.followers=5
old.p.likes=8
old.p.used.SUNBELL=true
assert(save.write(old,false))
old.p.cash=317
assert(store.p77.profile.cash==316)
assert(save.write(old,true))
local active=save.open(77,R.fresh)
local p=active.p
assert(p.cash==317 and p.aura==33 and p.followers==5 and p.likes==8 and p.floors==2 and p.bag[1].slot==5 and p.used.SUNBELL)
store.p77.untilTime=os.time()-1
local nextOwner=save.open(77,R.fresh)
assert(not save.write(active,false))
assert(save.write(nextOwner,true))
fail=true
assert(not save.open(77,R.fresh))
assert(store.p77.profile.cash==317)
print("PASS • simulated live save, lease exclusion, expiry, stale writer denial, outage and load")
