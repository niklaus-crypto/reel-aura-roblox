-- Device-independent layout units are scaled at the shell, never per control.
local K={}
local function hex(s) return Color3.fromHex(s) end
K.hex=hex
local at,dim=UDim2.fromOffset,UDim2.fromScale
K.ink="0A182C"
K.night="111F39"
K.tile="203654"
K.frost="B6D1E8"
K.mint="5AF5D0"
K.gold="FFD068"
K.coral="FF7E7B"
K.white="F3FBFF"
function K.make(class,parent,props)
    local v=Instance.new(class)
    for k,x in pairs(props) do v[k]=x end
    v.Parent=parent
    return v
end
local make=K.make
function K.round(p,r)
    return make("UICorner",p,{CornerRadius=UDim.new(0,r)})
end
function K.stroke(p,c,w)
    make("UIStroke",p,{Color=hex(c),Thickness=w or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
function K.gradient(p,a,b,angle)
    make("UIGradient",p,{Color=ColorSequence.new(hex(a),hex(b)),Rotation=angle or 90})
end
function K.box(p,x,y,w,h,c,r)
    local a=make("Frame",p,{Size=at(w,h),Position=at(x,y),BorderSizePixel=0,
        BackgroundColor3=hex(c or K.night),BackgroundTransparency=c and 0 or 1})
    if r then K.round(a,r) end
    return a
end
function K.txt(p,str,x,y,w,h,size,col,left,font)
    local a=make("TextLabel",p,{Text=str,Position=at(x,y),Size=at(w,h),BackgroundTransparency=1,
        TextColor3=hex(col or K.white),Font=font or Enum.Font.GothamBold,TextSize=size,
        TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
        TextWrapped=true})
    return a
end
function K.btn(p,str,x,y,w,h,c,fn,col,size)
    local b=make("TextButton",p,{Size=at(w,h),Position=at(x,y),Text=str,BackgroundColor3=hex(c or K.tile),
        TextColor3=hex(col or K.white),TextSize=size or 15,TextWrapped=true,Font=Enum.Font.GothamBold,
        AutoButtonColor=true,BorderSizePixel=0})
    K.round(b,13)
    if h>=44 then
        local shine=K.box(b,11,3,w-22,2,"FFFFFF",2)
        shine.BackgroundTransparency=.69
        local edge=K.box(b,11,h-5,w-22,3,"020617",3)
        edge.BackgroundTransparency=.64
        for i=1,math.floor(w/16)-1 do
            local d=K.box(b,9+i*15,h-11,4,3,"FFFFFF",2)
            d.BackgroundTransparency=.86
            d.Rotation=-20
        end
    end
    if fn then
        b.Activated:Connect(fn)
        if game:GetService("RunService") and game:GetService("SoundService") then
            local t=game:GetService("TweenService")
            local scale=make("UIScale",b,{Scale=1})
            local function ease(x)
                t:Create(scale,TweenInfo.new(.105,Enum.EasingStyle.Quad),{Scale=x}):Play()
            end
            b.MouseButton1Down:Connect(function() ease(.945) end)
            b.MouseButton1Up:Connect(function() ease(1) end)
            b.MouseLeave:Connect(function() ease(1) end)
        end
    end
    return b
end
function K.wave(p,x,y,s,color)
    for i,v in ipairs({.36,.67,1,.74,.45}) do
        local b=K.box(p,x+(i-1)*s*.19,y+s*(1-v)/2,s*.122,s*v,color,9)
        b.Rotation=16
    end
end
function K.scroll(p,y,h)
    local sc=make("ScrollingFrame",p,{Size=at(302,h),Position=at(15,y),BackgroundTransparency=1,
        BorderSizePixel=0,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=dim(0,0),
        ScrollBarThickness=3,ScrollBarImageColor3=hex(K.mint),ScrollingDirection=Enum.ScrollingDirection.Y})
    make("UIListLayout",sc,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
    return sc
end
function K.card(p,h,col)
    local b=K.box(p,0,0,295,h,col or K.tile,15)
    b.LayoutOrder=#p:GetChildren()
    return b
end
return K
