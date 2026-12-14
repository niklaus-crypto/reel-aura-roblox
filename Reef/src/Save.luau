-- Studio defaults to server memory, including a player reconnecting to that server.
-- Live sessions hold a renewable lease. Never start a blank profile after a read error.
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local memory=Run:IsStudio() and not script:GetAttribute("UseTestStore")
local cache={}
local db
if not memory then
    db=game:GetService("DataStoreService"):GetDataStore(Run:IsStudio() and "ReelAura_Test_1" or "ReelAura_Live_1")
end
local Save={}
local function update(key,fn)
    for attempt=1,4 do
        local ok,data=pcall(function() return db:UpdateAsync(key,fn) end)
        if ok then return data end
        warn("Reel Aura save",data)
        task.wait(attempt)
    end
end
function Save.open(userId,fresh)
    local key="p"..userId
    local token=Http:GenerateGUID(false)
    local p
    if memory then
        p=cache[key] or fresh()
    else
        local data=update(key,function(old)
            if old and old.owner~=token and old.owner and old.untilTime>os.time() then return nil end
            return {owner=token,untilTime=os.time()+150,profile=old and old.profile or fresh()}
        end)
        if not data or data.owner~=token then return nil end
        p=data.profile
    end
    return {p=p,key=key,token=token,saved=os.time()}
end
function Save.write(s,release)
    while s.writing do task.wait() end
    if s.released then return true end
    s.writing=true
    local ok=true
    if memory then
        cache[s.key]=s.p
    else
        local snapshot=Http:JSONDecode(Http:JSONEncode(s.p))
        local record=update(s.key,function(old)
            if not old or old.owner~=s.token then return nil end
            local row={profile=snapshot}
            if not release then row.owner=s.token row.untilTime=os.time()+150 end
            return row
        end)
        ok=record~=nil
    end
    if ok then s.saved=os.time() s.released=release end
    s.writing=false
    return ok
end
return Save
