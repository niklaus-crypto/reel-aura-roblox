local T=require("./art/Tools")
local H=require("./art/Harbour")
local m=T.new("Model",nil,"Test")
local f=H.floor(m,1)
local d=H.dock(m,1,0)
local fish=require("./art/Bestiary")(m,require("./src/Atlas").list[1])
for _,p in fish:GetChildren() do p.CFrame=f.Pod2.Anchor.CFrame*p.CFrame end
require("./art/Preview")(m,"/tmp/slice.json")
