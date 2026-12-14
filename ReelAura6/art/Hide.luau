-- Raised scutes on the curved surface, retaining the source part's pivot group.
local T=require("./Tools")
local V,C,r=T.V,T.C,T.r
return function(m,d)
    local list={}
    for _,p in m:GetChildren() do
        if p:FindFirstChild("Contour") and p.Size.X>.86 and p.Size.Y>.78 and p.Size.Z>.74 and not table.find({"Gullet","Orbit","Socket","Pharynx","Iris","Pulse","Throat","Oesophagus","Scream","Pupil","Lens","Maxilla"},p.Name) then table.insert(list,p) end
        if d.id==28 and (p.Name=="Medusa" or p.Name=="Bell") then p.Transparency=.36 end
    end
    local function weight(p) return p.Size.X*p.Size.Y*p.Size.Z end
    table.sort(list,function(a,b) return weight(a)>weight(b) end)
    for k=1,math.min(4,#list) do
        local body=list[k]
        local e=body.Size*.5
        for _,s in {-1,1} do
            for j=1,(k==1 and 12 or 4) do
                local u=((j-1)%4-1.5)*.355+.085*math.cos(j*5)
                local v=(math.ceil(j/4)-1)*.32+.083*math.sin(j*d.id)
                local w=math.sqrt(1-u*u-v*v)*s
                local n=V(u,v,w)
                local pos=e*n
                local normal=(n/e).Unit
                local cf=body.CFrame*r.CFrame.lookAt(pos,pos+normal)*T.rot(0,0,18*s)
                local dim=.68+.24*math.cos(j*17)
                local p=T.part(m,"Scale",V(.386*e.X*dim,.217*e.Y*dim,.13*e.Z),cf,d.palette[1],"Slate",0,true,"Orb")
                p.Color=body.Color:Lerp(r.Color3.fromHex(j%3==0 and "130F22" or d.palette[2]),.48)
                p:SetAttribute("Motion",body:GetAttribute("Motion") or 0)
            end
        end
    end
end
