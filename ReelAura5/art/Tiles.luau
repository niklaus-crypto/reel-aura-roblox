-- Native Plastic studs are a repeating Roblox surface. Inset checks are geometry, so they
-- also read at low quality settings and at distances where Roblox fades surface detail.
local T=require("./Tools")
local V,C,R,new=T.V,T.C,T.rot,T.new
local stud=T.r.Enum.SurfaceType.Studs
local M={}
function M.stud(p,...)
    p.Material=T.r.Enum.Material.Plastic
    for _,face in {...} do p[face.."Surface"]=stud end
    return p
end
-- Local +Z faces the viewer. Supply the centre of the finished wall.
function M.panel(parent,name,cf,w,h,nx,ny,a,b)
    local folder=new("Model",parent,name)
    local dx,dy=w/nx,h/ny
    local function tile(name,x,y,z,w,h,depth,col)
        local part=T.part(folder,name,V(w,h,depth),cf*C(x,y,z),col,"Plastic",nil,true)
        part.CastShadow=true
        return M.stud(part,"Back")
    end
    tile("Ground",0,0,-.29,w,h,.52,a)
    for y=1,ny do
        for x=1+y%2,nx,2 do
            tile("Check",(x-.5)*dx-w/2,(y-.5)*dy-h/2,-.022,dx,dy,.126,b)
        end
    end
    return folder
end
function M.path(parent,name,cf,w,l,nx,nz,a,b)
    return M.panel(parent,name,cf*R(-90,0,0),w,l,nx,nz,a,b)
end
M.palette={
    -- wall, checker, edge, top, foliage, branch, light, floor, tile
    {"0672BB","0C8DCD","008B9F","28DECA","74EC73","FF606B","FFB667","F6C971","FFE89B"},
    {"CC4A32","E75F29","F88022","FFBD23","C8E847","F13666","FFDD53","FFAE35","FFE65E"},
    {"5530AE","6C40C0","9143DD","EA73EC","9DF5F6","FF81C4","FFE287","9175DE","BE95FB"},
    {"2385CA","419FDF","7AE2FA","E3FFFF","29E7CE","6C67EA","C0FEFF","86D6FF","D6F9FF"},
    {"221658","332174","572DA7","9846E5","1BE9CB","F74183","FAA32B","423097","5949BF"}
}
-- A branching sea fan with rounded caps, in a local plane.
function M.fan(parent,cf,scale,col,tip)
    local function branch(x,y,angle,len,r)
        local start=cf*C(x*scale,y*scale,0)*R(0,0,angle)
        local p=T.part(parent,"Sea fan",V(r,len,r)*scale,start*C(0,len*scale*.5,0),col,nil,nil,true)
        T.part(parent,"Bud",V(r,r,r)*1.13*scale,start*C(0,len*scale,0),tip,nil,nil,true,"Orb")
    end
    branch(0,0,0,2.85,.51)
    for _,k in {-1,1} do
        local h=k==1 and .55 or 1.08
        branch(0,h,-58*k,1.2,.42)
        branch(1.02*k,h+.56,0,1.18,.43)
    end
end
function M.kelp(parent,cf,scale,a,b)
    for i=-1,1 do
        local h=(i==0 and 3.85 or i==1 and 2.41 or 3.04)*scale
        T.part(parent,"Ribbon",V(.65*scale,h,.4*scale),cf*R(i*8,i*13,i*27)*C(0,h*.43,0),i==0 and a or b,nil,nil,true,"Orb")
    end
end
-- Five lobes, with a contrasting central pearl.
function M.star(parent,cf,scale,a,b)
    for i=0,4 do
        T.part(parent,"Star arm",V(.65,1.51,.46)*scale,cf*R(0,0,i*72)*C(0,.59*scale,0),a,nil,nil,true,"Orb")
    end
    T.part(parent,"Heart",V(.68,.68,.53)*scale,cf*C(0,0,.13*scale),b,nil,nil,true,"Orb")
end
return M
