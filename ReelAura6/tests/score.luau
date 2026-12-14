local r=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local A=require("../src/Atlas")
local score=luau.load("local Instance=...\n"..fs.readFile("src/Score.luau"))(r.Instance)
local tones,fx=0,0
r.implementMethod("Sound","Play",function(p)
    assert(p.PlaybackSpeed>0 and p.Volume<=1 and p.SoundId:find("rbxasset://sounds/"))
    if p.SoundId:find("volume_slider.ogg") then tones+=1 else fx+=1 end
end)
r.implementMethod("Sound","Stop",function() end)
local play,toggle=score(r.Instance.new("ScreenGui"),A)
local b={id=35,size=3,mut=4,begin=5,cast=19.64,reveal=8.4}
for i=1,1000 do
    local t=i/30
    if t>20 then b.start=22.25 b.nextHit=math.max(1,math.floor((t-22.25)/2.48)+2) b.period=2.48 end
    play(t,t>=5 and b or nil,t>=30)
end
assert(tones>135 and fx>18)
assert(toggle()==false)
local n=tones+fx
play(40,nil,nil)
assert(n==tones+fx and toggle())
print("PASS • simulated score triggers, mute, local sound paths",tones,"musical notes and",fx,"effects")
