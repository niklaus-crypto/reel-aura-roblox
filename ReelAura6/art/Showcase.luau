-- The Studio art library and contact sheet are made from the game models.
-- Transform a clone, keeping each creature's local pivot and motion attributes.
local T=require("./Tools")
local A=require("../src/Atlas")
local fs=require("@lune/fs")
local r,C,V,rot=T.r,T.C,T.V,T.rot
return function(models)
    local sheet=r.Instance.new("DataModel")
    local world=sheet:GetService("Workspace")
    local light=sheet:GetService("Lighting")
    light.Ambient=r.Color3.fromHex("A6BECA")
    light.OutdoorAmbient=r.Color3.fromHex("ABC2D0")
    light.Brightness=2.13
    light.TimeOfDay="10:10:00"
    light.GlobalShadows=true
    local board=T.new("Model",world,"Catalogue")
    local library=models:Clone()
    library.Parent=world
    local function panel(name,x,y,z,w,h,ink,text,color)
        local p=T.part(board,name,V(w,h,.19),C(x,y,z),ink,"SmoothPlastic",nil,true)
        if text then T.label(p,text,"Front",color) end
    end
    panel("Enclosure",0,23,5.48,88,49,"061821")
    panel("Title",0,44.83,.05,29,1.91,"0B2837","THE ABYSSAL NIGHTMARES","FF7856")
    for i,name in A.tiers do
        panel("Rarity",(4-i)*12.21,42.7,.08,11.98,1.14,"122D3C",string.upper(name),A.colors[i])
    end
    for i,d in ipairs(A.list) do
        local m=library[d.name]
        local x,y=(4-d.tier)*12.21,(5-d.water)*8.21+5.02
        local at=C(x,y,0)*rot(d.tilt,d.turn,0)
        for _,p in m:GetChildren() do p.CFrame=at*p.CFrame end
        panel("Brass rim",x,y-.59,5,12.08,8.1,"907C58")
        panel("Backing",x,y-.59,4.79,11.94,7.93,"123443")
        panel("Name",x,y-3.64,0,11.86,1.34,"081D29",string.format("%02d   %s",i,d.name),"FFEED4")
    end
    local camera=T.new("Camera",world,"Camera",{
        CFrame=r.CFrame.lookAt(V(0,23,-95),V(0,23,0)),FieldOfView=36})
    world.CurrentCamera=camera
    fs.writeFile("Creatures.rbxm",r.serializeModel({library}))
    fs.writeFile("Catalogue.rbxl",r.serializePlace(sheet,false))
    local check=r.deserializePlace(fs.readFile("Catalogue.rbxl"))
    assert(#check.Workspace.Creatures:GetChildren()==35)
    for _,v in check:GetDescendants() do assert(not v:IsA("LuaSourceContainer")) end
    print("PASS • editable 5 by 7 Studio catalogue, 35 models and no scripts")
end
