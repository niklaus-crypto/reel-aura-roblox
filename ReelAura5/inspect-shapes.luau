local T=require("./art/Tools")
local A=require("./src/Atlas")
local create=require("./art/Bestiary")
local all=T.new("Model",nil,"Test")
for i,d in A.list do
    local m=create(all,d)
    local origin=T.C((2-(i-1)%5)*11,(3-d.water)*8,0)*T.rot(d.tilt,d.turn,0)
    print(i,d.name,#m:GetChildren())
    for _,p in m:GetChildren() do p.CFrame=origin*p.CFrame end
end
require("./art/Preview")(all,"/tmp/testshapes.json")
