-- Build an independent, temporary Studio camera check. Never write back to the game.
local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
local place=r.deserializePlace(fs.readFile("ReelAura.rbxl"))
local rules=place.ServerScriptService.Rules
local src=rules.Source
local enabled=[[local cameraPreview=game:GetService("RunService"):IsStudio() and not script.Parent.Save:GetAttribute("UseTestStore")
]]
local function change(pattern,value)
    local updated,n=src:gsub(pattern,value)
    assert(n==1,pattern)
    src=updated
end
change("aura=0,floors=1,rod=1","aura=cameraPreview and 2450 or 0,floors=1,rod=cameraPreview and 5 or 1")
change("local d=A.look%({id=id,mut=mutation,size=size}%)",([=[
        if cameraPreview then
            local reel={35,26,34,30,29,28,31,32,27,33}
            local preview=(s.preview or 0)
            id=reel[preview % #reel+1]
            a=A.list[id].water
            mutation=({4,0,2,3,5,0,4,1,3,2})[preview % #reel+1]
            size=preview%3==0 and 3 or 2
            s.preview=preview+1
        end
        local d=A.look({id=id,mut=mutation,size=size})]=]):gsub("%%","%%%%"))
rules.Source=enabled..src
luau.load(rules.Source)
local port=place.Workspace.Harbour
port.Start.CFrame=r.CFrame.new(port.Jetty1.Cast.CFrame.Position+r.Vector3.new(0,.31,0))
fs.writeFile("CameraTest.rbxl",r.serializePlace(place,false))
local check=r.deserializePlace(fs.readFile("CameraTest.rbxl"))
local a=require("./src/Atlas")
for _,studio in {true,false} do
    local factory=luau.load("local script,game=...\n"..check.ServerScriptService.Rules.Source)(
        check.ServerScriptService.Rules,{GetService=function() return {IsStudio=function() return studio end} end})
    local R=factory(a,math.random,{})
    local s={p=R.fresh()}
    local function run(op,t) return R.act(s,op,1,nil,t,function() return true end) end
    run("Cast",1)
    local b=s.battle
    assert(b.dock==1 and b.id==(studio and 35 or 1))
    assert(s.p.aura==(studio and 2450 or 0))
    run("Reel",b.cast+.5*b.speed)
    for i=1,b.life do
        local t=a.wave(b,i)
        run("Dodge",t-.48)
        run("Strike",t+.4)
    end
    assert(s.p.bag[1].id==b.id)
    if studio then
        local seen={[b.id]=true}
        for i=2,10 do
            run("Cast",50*i)
            local nextId=s.battle.id
            assert(nextId>=26 and not seen[nextId])
            seen[nextId]=true
            run("Leave",50*i+1)
        end
    end
end
print("PASS • separate CameraTest.rbxl, Studio-only five-level The Abyssal Deceiver cast, normal first catch outside Studio")
