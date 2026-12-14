local fs=require("@lune/fs")
local luau=require("@lune/luau")
for _,name in fs.readDir("src") do
    local ok,err=pcall(luau.load,fs.readFile("src/"..name))
    print(name,ok and "OK" or err)
    assert(ok)
end
