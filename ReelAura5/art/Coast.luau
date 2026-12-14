local T=require("./Tools")
local M=require("./Tiles")
local Kit=require("./StudioKit")
local V,C,R,new=T.V,T.C,T.rot,T.new
local O={}
local function part(m,n,cf,x,y,z,c,mat,shape)
    local p=T.part(m,n,V(x,y,z),cf,c,mat,nil,true,shape)
    p.CastShadow=true
    return p
end
local function block(m,n,cf,x,y,z,c)
    return M.stud(part(m,n,cf,x,y,z,c),"Top","Back","Right","Left","Front")
end
function O.bluffs(parent)
    local m=new("Model",parent,"Lime cliffs")
    for i=-11,11 do
        local x,h,z=i*24,24+6*((i*i+3*i+7)%5),50+(i%3)*3
        if math.abs(i)<2 then h=24 end
        local cf=C(x,0,z)*R(0,180,0)
        M.panel(m,"Terracotta",cf*C(0,h/2-2,0),24,h,4,h/6,"B26031","CE7937")
        part(m,"Cliff",cf*C(0,h/2-3,-9),24,h+2,17,"A75436","Sandstone").CanCollide=true
        block(m,"Turf",cf*C(0,h-1,-8),24,5,20,"54C42D")
        M.path(m,"Crown",cf*C(0,h+1.53,-8),24,20,4,4,"7DDA34","99EC38")
        for j=-2,2 do
            local dep=2+((j*j+3*i+j)%5)
            block(m,"Overhang",cf*C(j*4.8,h-3-dep/2,.58),4.8,dep,1.31,j%2==0 and "65D32C" or "4EC92E")
            if j%2==1 then
                block(m,"Drop",cf*C(j*4.8+.5,h-4-dep,.5),1.9,3,1.14,"54B52F")
            end
            if (i+j)%3==0 then
                local y=h*.42+j*2
                block(m,"Shale",cf*C(j*4.6,y,.52),4.2,2.4,1.4,"988787")
                block(m,"Ochre",cf*C(j*4.6+1.6,y+1.57,.43),2,1.5,1.1,"F49747")
            end
        end
        Kit.place(m,"Tree",C(x-5,h+1.51,z+6)*R(0,i*23,0),1.09+(i%4)*.41)
        Kit.place(m,"Tree",C(x+6,h+1.54,z+9)*R(0,i*34,0),.82+((i+2)%3)*.38)
    end
end
function O.inlet(parent,x,i)
    local m=new("Model",parent,"Reef pass")
    local p=M.palette[i]
    -- Broad stepped falls close the horizon behind the hook. All relief faces the jetty.
    local fall=new("Model",m,"Lagoon falls")
    local crest=C(x,0,-158)
    block(fall,"Foot",crest*C(0,7,0),34,21,12,"B96839")
    M.panel(fall,"Sandstone",crest*C(0,7,6.2),32,20,8,5,"CE703A","DF8241")
    block(fall,"Lime",crest*C(0,18.22,0),34,3.8,13,"6ED628")
    block(fall,"Moss",crest*C(0,20.38,0),34.7,1.11,13.74,"A6F036")
    for _,sign in {-1,1} do
        for j=1,3 do
            block(fall,"Vine",crest*C(sign*(6+j*2.8),16,6.87),1.2+j*.45,7.7-j*.81,.88,j%2==0 and "83E824" or "47C72A")
        end
        local site=crest*C(sign*10.2,2,7)
        block(fall,"Bank",site,9,9,7,"BD6E3B")
        block(fall,"Rim",site*C(0,4.7,0),10,1.8,8,"57DD39")
        M.kelp(fall,site*C(0,5.52,0),1.77,"91E72F","1FB644")
        M.fan(fall,site*C(-sign*2.22,5.64,1),1.2,p[6],p[7])
    end
    for i=-3,3 do
        local col=({"34BEFB","0A83F6","38CEFF","47EBFF","0EAEFA","17D5FF","4BB4FF"})[i+4]
        local cf=crest*C(i*1.55,9.3,8+.35*math.cos(i*3))
        part(fall,"Chute",cf*R(-5,0,0),1.62,23.37,1.87,col)
        part(fall,"Lip",crest*C(i*1.55,20.7,5.14),1.62,1.46,5.58,col)
        part(fall,"Glint",cf*C(.05,(i%3)*3,1.23)*R(-5,0,0),.33,5+i%5,.3,"CAFEFF",nil,"Orb")
        for j=1,2 do
            part(fall,"Foam",crest*C(i*1.75,1-j*1.37,7+j*3),4.3,4.28+math.sin(i*3+j),3.63,j==1 and "F2FDFF" or "AEFBFF",nil,"Orb")
        end
    end
    for _,s in {-1,1} do
        for j=1,2 do
            local w,h=16,8+j*8+4*((i+j+s*2)%3)
            if i==1 then h=8+j*8 end
            local z=-108-j*18
            local cf=C(x+s*(34-7*j),-4,z)
            part(m,"Outcrop",cf*C(0,h/2,0),w-.3,h,15.7,p[1],"Slate")
            M.panel(m,"Check face",cf*C(0,h/2,8),w,h,4,h/4,p[1],p[2])
            M.panel(m,"Channel",cf*C(-8*s,h/2,0)*R(0,-s*90,0),16,h,4,h/4,p[1],p[2])
            block(m,"Shelf",cf*C(0,h,0),17,3,17,p[3])
            block(m,"Crown",cf*C(0,h+1.9,0),17.4,1.1,17.4,p[4])
            for a=-1,1 do
                local dep=3+((j+a+i)%3)*2
                block(m,"Foam",cf*C(5*a,h-dep/2,8.21),3.45,dep,.69,p[3])
            end
            M.star(m,cf*C(1.3*s,h*.51,8.3)*R(0,0,13*s),2.04,p[7],"FFF5AE")
            M.fan(m,cf*C(s*2,h+2,-1),2.3,p[6],p[7])
            M.kelp(m,cf*C(-s*3,h+2,1),1.86,p[5],p[4])
            if j==1 then
                local f=cf*C(-s*5.3,6,8)
                block(m,"Pool",f,6.4,1.4,4.2,p[4])
                M.fan(m,f*C(0,.7,.6),1.32,p[6],p[7])
            end
        end
        -- Narrow flat swells, with white crests, show scale when tracking the lure.
        for j=1,21 do
            local cf=C(x+s*(6+j*7%32),-1.985-.015*(j%4),-78-j*2.9)*R(0,5*math.cos(j),0)
            part(m,"Whitecap",cf,2.5+j%5,.08,.32+j%3*.1,j%3==0 and "F8FFFF" or "81F4FF",nil,"Orb")
            part(m,"Glint",cf*C(2,0,1),1.6,.07,.33,"40C7F6",nil,"Orb")
        end
    end
end
function O.club(m)
    -- Local +Z faces inside. The checkerboard continues through the stair hall.
    M.panel(m,"Pool tile",C(0,6,33.61)*R(0,180,0),68,12,17,3,"087DCE","0E90E8")
    for _,s in {-1,1} do
        local cf=C(s*33.51,0,17)*R(0,-s*90,0)
        M.panel(m,"Half wall",cf*C(0,2,0),32,4,16,2,"067AAE","0F8FC6")
        part(m,"Cap rail",cf*C(0,4,0),32,.23,.81,"FFCB41","Metal")
        for j=-1,1 do
            local x=10*j
            local frame=cf*C(x,2,0)
            M.star(m,frame*C(0,0,.33),1.12,"FFD046","FFFADA")
            M.star(m,frame*R(0,180,0)*C(0,0,.71),1.12,"FF8B3D","FFF9B5")
        end
    end
    for _,x in {-9,-1,23.35,33.55,-33.55} do
        for j=0,2 do
            local y=2.75+j*3.13
            part(m,"Fastener",C(x,y,-.76)*R(0,90,0),.22,.36,.36,"FFD035","Metal","Cylinder")
        end
    end
    for _,x in {-5,28.65} do
        local cf=C(x,6.48,33.24)*R(0,180,0)
        for j=1,3 do
            local a=({5.72,5.18,4.52})[j]
            part(m,"Roundel",cf*C(0,0,.2*j)*R(0,90,0),.34,a,a,({"142750","FFC333","1E54AC"})[j],nil,"Cylinder")
        end
        M.star(m,cf*C(0,0,.85),1.58,"FFB61C","FFFBDF")
    end
    M.path(m,"Promenade",C(-5,.088,15.98),5,32,2,12,"006BC7","107DE1")
end
function O.market(m)
    M.panel(m,"Enamel",C(0,5.3,12.43)*R(0,180,0),26,10,10,4,"075C98","0E76BA")
    for _,s in {-1,1} do
        M.panel(m,"Tiles",C(7.8*s,1.63,2.32)*R(0,180,0),4.01,2.6,3,2,"0289BC","16AAE6")
        M.star(m,C(7.87*s,1.7,2.01)*R(0,180,0),.85,"FFE043","FFFFFF")
        for j=0,2 do
            part(m,"Rope",C(s*11.61,3.06+j*.22,4)*R(0,0,90),.19,2.05,2.05,"FFF2D3","Fabric","Cylinder")
        end
    end
end
return O
