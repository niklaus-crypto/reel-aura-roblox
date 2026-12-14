local fs=require("@lune/fs")
local r=require("@lune/roblox")
local luau=require("@lune/luau")
for _,path in {"ReelAura.rbxl","CameraTest.rbxl","ReelAura.rbxlx"} do
    local place=r.deserializePlace(fs.readFile(path))
    local faces,checks,scripts,parts=0,0,0,0
    for _,obj in place:GetDescendants() do
        if obj:IsA("BasePart") then
            parts+=1
            if obj.Name=="Check" then checks+=1 end
            if obj.BackSurface==r.Enum.SurfaceType.Studs then faces+=1 end
        elseif obj:IsA("LuaSourceContainer") then
            scripts+=1
            luau.load(obj.Source)
            local ext=obj:IsA("LocalScript") and ".client" or obj:IsA("Script") and ".server" or ""
            local source=fs.readFile("src/"..obj.Name..ext..".luau")
            assert((obj.Source==source)==(path~="CameraTest.rbxl" or obj.Name~="Rules"))
        end
    end
    assert(scripts==10 and faces>1200)
    assert((place.ServerScriptService.Rules.Source:find("cameraPreview")~=nil)==(path=="CameraTest.rbxl"))
    assert(place.ServerScriptService.Save:GetAttribute("UseTestStore")==false)
    print("PASS •",path,"scripts",scripts,"parts including templates",parts,"studded back faces",faces,"raised checks",checks)
end
