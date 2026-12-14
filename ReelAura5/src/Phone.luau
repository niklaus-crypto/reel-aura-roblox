local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local A=require(RS.Atlas)
local K=require(RS.Kit)
local bind=require(RS.Motion)
local make,box,txt,btn=K.make,K.box,K.txt,K.btn
local ink,tile,night,mint,frost,coral,gold,white=K.ink,K.tile,K.night,K.mint,K.frost,K.coral,K.gold,K.white
local at=UDim2.fromOffset
local player=game.Players.LocalPlayer
return function(gui,state,fire,toast)
    local api={}
    local outer=box(gui,0,0,344,612,"080D18",39)
    outer.Name="DriftPhone"
    outer.AnchorPoint=Vector2.new(.5,.5)
    outer.Visible=false
    outer.Active=true
    K.stroke(outer,"8399AC",2)
    local scale=make("UIScale",outer,{Scale=1})
    local screen=box(outer,6,6,332,600,"FFFFFF",34)
    K.gradient(screen,"193457","0A1026",76)
    local clock=txt(screen,"",14,6,72,26,13)
    box(screen,119,10,94,22,"050A16",20)
    box(screen,194,16,10,10,"263650",5)
    for i=1,4 do box(screen,234+i*5,25-i*3,3,i*3,white,2) end
    K.stroke(box(screen,263,14,21,11,nil,3),white)
    box(screen,265,16,15,7,mint,2)
    local page,selected,anim,index,clipList,cash,scroller
    local nextClock=0
    local body=box(screen,0,0,332,600)
    local tween
    local function move(y)
        if tween then tween:Cancel() end
        tween=Tween:Create(outer,TweenInfo.new(.28,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),
            {Position=UDim2.fromScale(.5,y)})
        tween:Play()
    end
    local function close()
        page=nil
        anim=nil
        move(1.65)
        task.delay(.3,function() if not page then outer.Visible=false end end)
    end
    api.close=close
    function api.current() return page end
    local home=btn(screen,"",88,563,156,36,ink,function() api.open("Home") end)
    home.BackgroundTransparency=1
    box(home,17,19,122,5,white,4)
    btn(screen,"×",289,6,34,34,"354D68",close,white,24)
    local function nav(where,id)
        return function() api.open(where,id) end
    end
    local function call(op,a,b)
        return function() fire(op,a,b) end
    end
    local function titleLine(...)
        local label=txt(...)
        make("UITextSizeConstraint",label,{MinTextSize=10,MaxTextSize=label.TextSize})
        label.TextWrapped=false
        label.TextScaled=true
    end
    local function header(title,dest)
        local back=dest or "Home"
        btn(body,"‹",15,42,40,39,tile,nav(back),white,27)
        titleLine(body,title,65,42,245,39,22,nil,true)
    end
    local function list(y)
        scroller=K.scroll(body,y,565-y)
        return scroller
    end
    local function choice(sc,title,desc,cta,fn,color)
        local v=K.card(sc,78)
        titleLine(v,title,13,7,174,24,16,color or white,true)
        txt(v,desc,13,31,171,40,12,frost,true)
        btn(v,cta,188,13,97,52,mint,fn,ink,14)
    end
    local function get(items,key)
        for _,v in items do if v.key==key then return v end end
    end
    local function viewport(parent,id,x,y,w,h)
        local d=A.list[id]
        local view=make("ViewportFrame",parent,{Position=at(x,y),Size=at(w,h),BackgroundTransparency=1,
            Ambient=K.hex("B5D5ED"),LightColor=K.hex("FFF2D2"),LightDirection=Vector3.new(-.38,-.7,.65)})
        local cam=make("Camera",view,{FieldOfView=38})
        view.CurrentCamera=cam
        local pet=RS.Creatures[d.name]:Clone()
        pet.Parent=view
        local pose=bind(pet,d)
        local start=time()
        anim=function(t)
            local f=(t-start)%4.6
            local radius=16-2*math.min(1,math.max(0,f-2.1))
            cam.CFrame=CFrame.lookAt(Vector3.new(5+3*math.sin(f*1.366),2,-radius),Vector3.zero)
            pose(CFrame.new(0,f<.72 and -5*(1-f/.72)^2 or 0,0),t,"clip",1.9-f)
        end
        anim(time())
    end
    local function dashboard(p)
        K.wave(body,20,46,27,mint)
        txt(body,"REEL AURA",57,41,180,38,21,white,true,Enum.Font.GothamBlack)
        txt(body,"@"..player.Name,19,78,295,22,14,frost,true)
        local funds=box(body,16,112,300,102,ink,18)
        K.stroke(funds,"345474")
        txt(funds,"HARBOUR CASH",15,10,204,20,12,frost,true)
        cash=txt(funds,"$"..p.cash,15,33,205,38,27,mint,true)
        txt(funds,"+$"..A.income(p).." / min",16,71,190,23,14,white,true)
        txt(funds,"AURA",196,22,94,23,12,gold)
        txt(funds,tostring(p.aura),190,44,103,30,19,gold)
        local channel=btn(body,"",16,225,300,85,tile,nav("Profile"))
        for i,v in ipairs({{p.followers,"Followers"},{p.likes,"Likes"},{#p.clips,"Replays"}}) do
            txt(channel,tostring(v[1]),3+(i-1)*98,12,98,32,22)
            txt(channel,v[2],3+(i-1)*98,45,98,24,13,frost)
        end
        local app=btn(body,"",16,323,300,84,"FFFFFF",nav("TideFeed"))
        K.gradient(app,"126B82","32419A",22)
        local icon=box(app,12,10,64,64,ink,17)
        K.wave(icon,14,13,37,mint)
        txt(app,"TideFeed",91,10,180,34,23,white,true,Enum.Font.GothamBlack)
        txt(app,"Reels  /  Drafts  /  Profile",92,43,200,30,13,white,true)
        txt(app,"›",260,16,33,48,30)
        for i,v in ipairs({"Pods","Waters","Gear","Ranks","Codes","Profile"}) do
            local x=(i-1)%3
            btn(body,v,16+102*x,420+math.floor((i-1)/3)*69,96,59,tile,nav(v),i==1 and mint or white,16)
        end
    end
    local function feed(p,key)
        clipList={}
        index=1
        for _,v in p.clips do
            if page=="TideFeed" or (page=="Drafts" and not v.posted) or (page=="Profile" and v.posted) then
                table.insert(clipList,v)
                if v.key==key then index=#clipList end
            end
        end
        if page=="TideFeed" then
            local cursor=2
            for _,v in state.public do
                if v.author~=player.Name then
                    table.insert(clipList,math.min(cursor,#clipList+1),v)
                    cursor+=2
                end
            end
            if key then
                for n,v in clipList do if v.key==key then index=n end end
            end
        end
        btn(body,"‹",12,43,36,39,tile,nav("Home"),white,26)
        for i,v in ipairs({"TideFeed","Drafts","Profile"}) do
            btn(body,v,52+(i-1)*90,43,87,39,v==page and mint or tile,nav(v),v==page and ink or white,14)
        end
        local m=clipList[index]
        txt(body,"@"..(m and m.author or player.Name).."    /    "..(m and m.fanCount or p.followers).." followers",16,88,300,25,14,frost,true)
        if not m then
            txt(body,page=="Profile" and "Post a draft to fill your profile." or "Win a fight to make a reel.",32,204,268,70,21)
            btn(body,page=="Profile" and "Drafts" or "Go fishing",40,300,252,54,mint,nav(page=="Profile" and "Drafts" or "Waters"),ink)
            return
        end
        selected=m.key
        local d=A.list[m.id]
        local v=box(body,14,119,304,300,"FFFFFF",20)
        K.gradient(v,A.waters[d.water][5],"10234C")
        for i=1,13 do
            K.stroke(box(v,12+(i*61)%272,30+(i*31)%190,5+i%9,5+i%9,nil,20),"73B6CF")
        end
        viewport(v,m.id,0,7,304,246)
        txt(v,(m.posted and "REPLAY" or "DRAFT").."  /  "..index.." of "..#clipList,13,7,190,23,12,ink,true)
        if m.brand then
            local logo=box(v,199,8,94,30,ink,9)
            K.wave(logo,8,5,19,gold)
            txt(logo,"FINO",29,1,61,28,17,gold)
        end
        titleLine(v,d.name,13,223,238,34,22,white,true)
        txt(v,A.tiers[d.tier].."  /  "..A.waters[d.water][1],13,255,278,27,14,A.colors[d.tier],true)
        btn(v,"↑",256,172,38,39,night,function() api.step(-1) end,white,22)
        btn(v,"↓",256,216,38,39,night,function() api.step(1) end,white,22)
        txt(body,m.likes.." likes    "..m.dislikes.." dislikes    "..m.views.." views",14,421,304,30,14)
        btn(body,"Comments  ·  "..#m.comments,14,453,304,39,tile,nav("Comments",m.key))
        if m.author then
            txt(body,"Harbour replay   /   NPC engagement only",14,497,304,52,14,frost)
        elseif m.posted then
            btn(body,"Promote   /   $"..A.promote,14,498,304,43,mint,call("Promote",m.key),ink)
            txt(body,"Extra NPC viewers • likes vary",14,543,304,23,12,frost)
        else
            btn(body,"Post",14,498,112,46,mint,call("Post",m.key),ink)
            local ready=p.followers>=A.sponsor
            btn(body,ready and "FINO ad  +$80" or "Sponsor at "..A.sponsor.." fans",134,498,184,46,ready and gold or tile,
                ready and call("Post",m.key,true) or nil,ready and ink or frost,14)
            txt(body,"NPC viewers   /   Swipe or scroll for more",14,545,304,23,12,frost)
        end
    end
    function api.step(dir)
        if clipList and #clipList>1 then api.open(page,clipList[(index-1+dir)%#clipList+1].key) end
    end
    local last=0
    UIS.InputChanged:Connect(function(input)
        if clipList and input.UserInputType==Enum.UserInputType.MouseWheel and time()-last>.24 then
            last=time()
            api.step(input.Position.Z<0 and 1 or -1)
        end
    end)
    UIS.TouchSwipe:Connect(function(dir)
        if not clipList then return end
        if dir==Enum.SwipeDirection.Up then api.step(1) elseif dir==Enum.SwipeDirection.Down then api.step(-1) end
    end)
    local function inventory(p,sell)
        header(sell and "Fish Exchange" or "My aquarium")
        if not sell then
            btn(body,"Visit base",15,93,147,44,tile,call("Go","home"))
            btn(body,"Fish Exchange",170,93,146,44,gold,call("Go","market"),ink)
        end
        local y=sell and 90 or 146
        txt(body,sell and "Sale value  /  income while displayed" or "Storage earns $0   •   "..p.floors*A.pods .." pods",16,y,302,28,14,frost,true)
        local sc=list(y+34)
        if #p.bag==0 then choice(sc,"No catches yet","Start at Sunbell Bay","Waters",nav("Waters")) end
        for _,m in ipairs(p.bag) do
            local d=A.list[m.id]
            local pos=m.slot==0 and "Stored" or "Pod "..m.slot
            choice(sc,d.name,A.tiers[d.tier].."  /  "..pos.."\n$"..d.sale.." sale   •   $"..d.rate.."/min",
                sell and "Sell" or "Manage",sell and call("Quote",m.key) or nav("Manage",m.key),A.colors[d.tier])
        end
    end
    local function manage(p,key)
        local m=get(p.bag,key)
        if not m then return api.open("Pods") end
        local d=A.list[m.id]
        header(d.name,page=="Manage" and "Pods" or "Exchange")
        viewport(body,m.id,27,85,278,160)
        txt(body,A.tiers[d.tier].."   /   $"..d.rate.." per min in a pod",12,248,308,27,15,A.colors[d.tier])
        if page=="Manage" then
            if m.slot>0 then btn(body,"Move to storage",15,283,302,46,tile,call("Pod",key,0)) end
            local sc=list(m.slot>0 and 338 or 288)
            for n=1,A.pods*p.floors do
                local title="Empty"
                for _,other in p.bag do if other.slot==n then title=A.list[other.id].name break end end
                local c=K.card(sc,57)
                txt(c,n.."   /   "..title,12,5,177,46,15,nil,true)
                btn(c,m.slot==n and "Here" or title=="Empty" and "Place" or "Swap",195,6,93,45,mint,call("Pod",key,n),ink)
            end
        else
            txt(body,page=="final" and "Last check • "..A.tiers[d.tier] or "Sell permanently?",15,291,302,42,22,coral)
            txt(body,"Payout   +$"..d.sale.."\nThis catch and its pod income will be gone.",24,337,284,81,17)
            btn(body,page=="final" and "Yes, sell for $"..d.sale or "Confirm $"..d.sale,16,434,300,54,coral,call("Sell",key,page=="final" and 2 or 1),ink)
            btn(body,"Keep it",16,497,300,46,tile,nav("Exchange"))
        end
    end
    local function shop(p)
        header("Harbour market")
        cash=txt(body,"$"..p.cash.."   /   "..A.rods[p.rod][1].." rod   /   "..(p.role=="" and "No role" or p.role),15,88,302,29,14,mint,true)
        local sc=list(125)
        local rod=A.rods[p.rod+1]
        if rod then choice(sc,rod[1].." rod","Deeper water, wider reel band and better odds","$"..rod[2],call("Rod",p.rod+1),gold) end
        for i,v in ipairs({"Angler","Hunter","Creator"}) do
            local m=({"Wider reel band","+1 health in fights","+50% NPC viewers"})[i]
            choice(sc,v,"Role  /  "..m,p.role==v and "Active" or p.roles[v] and "Equip" or "$"..A.roles[v],call("Role",v))
        end
        for i,v in ipairs({"Prism","Shell"}) do
            choice(sc,v.." artefact",i==1 and "+35 viewers on a species’ first post" or "+1 health with any role",
                p.relics[v] and "Active" or "$"..A.relics[v],call("Relic",v),mint)
        end
    end
    function api.open(where,id)
        local p=state.p
        if not p or state.battle then return end
        if not page then
            outer.Position=UDim2.fromScale(.5,1.65)
            outer.Visible=true
            move(.5)
        end
        body:ClearAllChildren()
        page,selected,anim,clipList,cash,scroller=where,id,nil,nil,nil,nil
        if where=="Home" then dashboard(p)
        elseif where=="TideFeed" or where=="Drafts" or where=="Profile" then feed(p,id)
        elseif where=="Comments" then
            local m=get(p.clips,id) or get(state.public,id)
            header("NPC comments","TideFeed")
            if m then
                btn(body,"Back to reel",15,90,300,42,tile,nav("TideFeed",id))
                local sc=list(143)
                if #m.comments==0 then txt(sc,"No comments yet",0,0,290,66,16,frost) end
                for _,reply in m.comments do
                    local card=K.card(sc,80)
                    txt(card,"@"..reply[1],12,8,273,22,14,mint,true)
                    txt(card,reply[2],12,31,273,43,14,white,true)
                end
            end
        elseif where=="Pods" or where=="Exchange" then inventory(p,where=="Exchange")
        elseif where=="Manage" or where=="quote" or where=="final" then manage(p,id)
        elseif where=="Gear" then shop(p)
        elseif where=="Waters" then
            header("Choose a dock")
            txt(body,p.aura.." Aura    /    "..A.rods[p.rod][1].." rod",15,87,302,28,15,mint,true)
            local sc=list(122)
            for i,w in ipairs(A.waters) do
                local can=i==1 or (p.aura>=w[2] and p.rod>=w[3])
                choice(sc,w[1],w[2].." Aura  /  "..A.rods[w[3]][1].." rod\n5 species",can and (i==A.depth(p) and "Max depth" or "Target") or "Locked",can and call("Go",i,i<A.depth(p)) or nil,can and mint or frost)
            end
        elseif where=="Base" then
            header("My harbour")
            txt(body,p.floors.." floors    /    "..p.floors*A.pods .." pods",15,106,302,40,21)
            cash=txt(body,"$"..p.cash.."    •    $"..A.income(p).." per min",15,151,302,35,18,mint)
            btn(body,"Manage pods",15,212,302,57,tile,nav("Pods"))
            if p.floors<A.limit then
                txt(body,"Add a staircase and floor "..(p.floors+1).."\nCapacity grows to "..(p.floors+1)*A.pods .." pods",15,298,302,80,18)
                btn(body,"Buy floor    /    $"..A.floorCost(p.floors),15,388,302,58,gold,call("Floor",p.floors),ink)
            else txt(body,"Top floor reached",15,320,302,60,19) end
        elseif where=="Ranks" or where=="Likes" then
            header("Harbour ranks")
            local col=where=="Ranks" and 2 or 3
            btn(body,"Followers",15,92,147,46,col==2 and mint or tile,nav("Ranks"),col==2 and ink or white)
            btn(body,"Total likes",170,92,147,46,col==3 and mint or tile,nav("Likes"),col==3 and ink or white)
            local sc=list(154)
            local rows=table.clone(state.scores)
            table.sort(rows,function(a,b) return a[col]>b[col] end)
            for i,row in ipairs(rows) do
                local v=K.card(sc,54)
                txt(v,i.."    "..row[1],10,4,199,46,14,nil,true)
                txt(v,tostring(row[col]),211,4,80,46,15,gold)
            end
        elseif where=="Codes" then
            header("Reward codes")
            txt(body,"Each code works once per account.",18,143,296,65,18)
            local field=make("TextBox",body,{Position=at(15,230),Size=at(302,63),Text="",PlaceholderText="Enter code",
                BackgroundColor3=K.hex(ink),TextColor3=K.hex(white),Font=Enum.Font.GothamBold,TextSize=19,ClearTextOnFocus=false})
            K.round(field,14)
            btn(body,"Redeem",15,307,302,55,mint,function() fire("Code",field.Text) end,ink)
        end
    end
    function api.refresh()
        if page then
            local y=scroller and scroller.CanvasPosition
            api.open(page,selected)
            if scroller and y then scroller.CanvasPosition=y end
        end
    end
    function api.frame(t,size)
        scale.Scale=math.min((size.Y-12)/612,(size.X-14)/344,1.15)
        if not page then return end
        if t>=nextClock then
            nextClock=t+1
            clock.Text=os.date("%H:%M")
        end
        if cash then
            local p=state.p
            local suffix=""
            if page=="Base" then suffix="    •    $"..A.income(p).." per min"
            elseif page=="Gear" then suffix="   /   "..A.rods[p.rod][1].." rod   /   "..(p.role=="" and "No role" or p.role) end
            cash.Text="$"..p.cash..suffix
        end
        if anim then anim(t) end
    end
    return api
end
