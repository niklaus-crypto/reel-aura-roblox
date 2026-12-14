-- Optional offline shot review. This feeds virtual inputs through the embedded client.
-- A simple avatar stands in for the Studio player's own appearance.
local T=require("./Tools")
local fs=require("@lune/fs")
local json=require("@lune/serde")
local inspect=require("./Extract")
local C,R,V=T.C,T.rot,T.V
return function(work,player,gui,rs,session,frame,send,A,fps)
    local cam=work.CurrentCamera
    local char=player.Character
    char.HumanoidRootPart.Transparency=1
    local location=work.Harbour.Jetty1.Cast.CFrame.Position+V(0,3.08,0)
    local base=C(location)
    char.HumanoidRootPart.CFrame=base
    local function add(name,cf,size,col,kind)
        return T.part(char,name,size,base*cf,col,nil,nil,true,kind)
    end
    add("Face",C(0,1.54,0),V(1.39,1.39,1.39),"FFC449","Orb")
    add("Sweater",C(),V(2,2,1),"0CB8C6")
    add("Belt",C(0,-.93,0),V(2.1,.26,1.1),"10274A")
    add("Collar",C(0,.95,0),V(2.07,.37,1.17),"F24841")
    add("Tail",C(-.41,.44,.6)*R(0,0,-24),V(.46,.94,.14),"FF6445")
    add("Bill",C(0,1.98,-.27)*R(0,0,90),V(.14,1.89,1.89),"173261","Cylinder")
    add("Cap",C(0,2.05,0),V(1.58,.87,1.58),"FF573E","Orb")
    add("Button",C(0,2.49,0),V(.24,.19,.24),"FFDC41","Orb")
    for _,s in {-1,1} do
        add("Leg",C(.5*s,-2,0),V(.98,2,1),"11294D")
        add("Sole",C(.5*s,-2.86,-.06),V(.98,.21,1.13),"FFFBDB")
        add("Eye",C(s*.23,1.63,-.64),V(.08,.2,.071),"121438","Orb")
    end
    add("Left Arm",C(-1.5,0,0),V(.98,2,1),"FFC449")
    add("Sleeve",C(-1.5,.55,0),V(1,.93,1.04),"0E8BB1")
    local arm=add("Right Arm",C(1.5,0,0),V(1,2,1),"FFC449")
    local sleeve=add("Sleeve",C(),V(1.03,.95,1.06),"0E8BB1")
    local joint=T.new("Motor6D",char,"Right Shoulder",{C0=C(1.5,.63,0)})
    local function solve()
        arm.CFrame=base*joint.C0*C(0,-.63,0)
        sleeve.CFrame=arm.CFrame*C(0,.53,0)
    end
    local p=session.p
    p.aura,p.serial,p.rod=2450,4,5
    send("Sync")
    frame(110)
    send("Charge",1)
    frame(111.1)
    send("Cast",1)
    local b=session.battle
    local start=b.begin
    local creature=A.list[b.id]
    local scene=work.LocalCatch
    local pet=scene[creature.name]
    local trench=scene["Reef canyon"]
    local setRows={}
    for _,m in trench:GetChildren() do
        if m:IsA("Model") then
            for _,o in m:GetDescendants() do
                local part=inspect(o)
                if part then table.insert(setRows,part) end
            end
        end
    end
    local frames={}
    local function group(m,parts,shade)
        for _,o in m:GetChildren() do
            local row=inspect(o)
            if row then
                if shade then
                    local c=row[4]
                    for j,v in {.03,.07,.18} do c[j]=v+(c[j]-v)*shade end
                    row[9]=true
                end
                table.insert(parts,row)
            end
        end
    end
    local function getCaptions(m)
        local text={}
        for _,v in m:GetChildren() do
            if v:IsA("TextLabel") then
                local c=v.TextColor3
                table.insert(text,{v.Text,{c.R,c.G,c.B}})
            end
        end
        return text
    end
    local win
    local nextDodge,nextStrike=1,1
    for k=0,42*fps do
        local t=start+k/fps
        solve()
        frame(t)
        if not b.start and t>b.cast+b.speed*.5 then
            send("Reel")
        elseif b.start and not win then
            if t>=A.wave(b,nextDodge)-.56 then send("Dodge") nextDodge+=1 end
            if t>=A.wave(b,nextStrike)+.47 then
                send("Strike")
                nextStrike+=1
                if not session.battle then win=t end
            end
        end
        if not work:FindFirstChild("LocalCatch") then break end
        local rows={}
        group(scene,rows)
        group(pet,rows,pet.Contour.FillTransparency)
        if scene:FindFirstChild("Reef canyon") then group(trench,rows) end
        if scene:FindFirstChild("Zenith") then group(scene.Zenith,rows) end
        group(char,rows)
        local flash=gui["Spray wipe"]
        local labels=getCaptions(gui:FindFirstChild("Reef caption",true))
        local result=gui:FindFirstChild("Catch result",true)
        local extra=result.Visible and getCaptions(result)[1][1] or ""
        local text=""
        for _,obj in gui:GetDescendants() do
            if obj:IsA("TextLabel") and obj.Name=="Combat cue" then text=obj.Text end
        end
        table.insert(frames,{{cam.CFrame:GetComponents()},cam.FieldOfView,rows,labels,
            flash.Visible and 1-flash.BackgroundTransparency or 0,
            extra,text,b.start and "fight" or t>=b.cast and "reel" or "cast",
            A.cursor(b,t),b.width,math.clamp((t-start-A.throw)/A.sink,0,5)})
    end
    assert(win and creature.name=="The Abyssal Deceiver")
    fs.writeFile("/tmp/canyon.json",json.encode("json",setRows))
    fs.writeFile("/tmp/frames.json",json.encode("json",frames))
    print("Exported",#frames,"frames at",fps,"FPS")
end
