local r=require("@lune/roblox")
local V,C,E,RGB=r.Vector3.new,r.CFrame.new,r.Enum,r.Color3.fromHex
local function new(class,parent,name,props)
    local a=r.Instance.new(class)
    a.Name=name
    for k,v in pairs(props or {}) do a[k]=v end
    a.Parent=parent
    return a
end
local function rot(x,y,z)
    return r.CFrame.Angles(math.rad(x),math.rad(y),math.rad(z))
end
local function part(m,name,size,cf,col,style,alpha,ghost,shape)
    local p=new("Part",m,name,{Anchored=true,Size=size,CFrame=cf,Color=RGB(col),
        Material=E.Material[style or "SmoothPlastic"],Transparency=alpha or 0,
        CanCollide=not ghost,CanTouch=not ghost,CanQuery=not ghost,
        TopSurface=E.SurfaceType.Smooth,BottomSurface=E.SurfaceType.Smooth})
    if shape=="Orb" then new("SpecialMesh",p,"Contour",{MeshType=E.MeshType.Sphere,Scale=V(1,1,1)})
    elseif shape then p.Shape=E.PartType[shape] end
    if ghost or alpha then p.CastShadow=false end
    return p
end
local function label(p,value,side,color)
    local g=new("SurfaceGui",p,"Lettering",{Face=E.NormalId[side or "Front"],
        CanvasSize=r.Vector2.new(800,math.floor(800*p.Size.Y/p.Size.X)),LightInfluence=0})
    local text=new("TextLabel",g,"Title",{Size=r.UDim2.fromScale(.95,.85),Position=r.UDim2.fromScale(.025,.075),
        BackgroundTransparency=1,Text=value,FontFace=r.Font.new("rbxasset://fonts/families/GothamSSm.json",E.FontWeight.Heavy,E.FontStyle.Normal),TextColor3=RGB(color or "FFF8DB"),TextScaled=true,TextStrokeColor3=RGB("07152C"),TextStrokeTransparency=.05})
    new("UIStroke",text,"Ink",{Color=RGB("091932"),Thickness=math.clamp(19*p.Size.Y/p.Size.X,1.6,6)})
    return text
end
return {new=new,part=part,label=label,r=r,V=V,C=C,rot=rot}
