# Blender inspection of the exported place geometry. Studio-specific materials and text are approximated.
import bpy,sys,mathutils as mu,json,math,gzip,struct,os
args=sys.argv[sys.argv.index("--")+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine='CYCLES'
s.cycles.samples=int(args[0])
s.cycles.max_bounces=0
s.cycles.transparent_max_bounces=8
s.cycles.use_denoising=False
s.render.resolution_x=int(args[1])
s.render.resolution_y=round(int(args[1])*(.456 if args[2]=='reelhome' else .78))
s.view_settings.view_transform='Standard'
s.world=bpy.data.worlds.new('sky')
s.world.use_nodes=True
s.world.cycles.sampling_method="NONE"
nd=s.world.node_tree.nodes
links=s.world.node_tree.links
b=nd.get('Background')
light=nd.new('ShaderNodeLightPath')
mix=nd.new('ShaderNodeMixRGB')
mix.inputs[1].default_value=(.17,.2,.24,1)
mix.inputs[2].default_value=(.101,.58,1,1)
links.new(light.outputs[0],mix.inputs[0]);links.new(mix.outputs[0],b.inputs[0])
geo={}
for k,op in [('Cylinder',bpy.ops.mesh.primitive_cylinder_add),('Orb',bpy.ops.mesh.primitive_uv_sphere_add),('Block',bpy.ops.mesh.primitive_cube_add)]:
    if k=='Orb':op(segments=16,ring_count=10)
    else:op()
    obj=bpy.context.object
    geo[k]=obj.data
    if k!='Block':bpy.ops.object.shade_smooth()
    bpy.data.objects.remove(obj,do_unlink=True)
def mesh(key,vs,fs):
    g=bpy.data.meshes.new(key);g.from_pydata(vs,[],fs)
    geo[key]=g
mesh('Wedge',[(-1,-1,-1),(1,-1,-1),(1,-1,1),(-1,-1,1),(-1,1,1),(1,1,1)],[(0,1,2,3),(3,2,5,4),(0,4,5,1),(1,5,2),(0,3,4)])
def readmesh(id):
    data=open('/tmp/studiomesh/'+id+'.mesh','rb').read()
    if data[:2]==b'\x1f\x8b':data=gzip.decompress(data)
    header,content=data.split(b'\n',1)
    size,mode,nv,nf=struct.unpack_from('<HHII',content)
    step=40 if size==24 else mode&255
    verts=list(struct.unpack_from('<3f',content,size+i*step) for i in range(nv))
    faces=list(struct.unpack_from('<3I',content,size+nv*step+i*12) for i in range(nf))
    if size==24:
        lod=struct.unpack_from('<II',content,size+nv*step+nf*12)
        if lod[1]>0:faces=faces[:lod[1]]
    hi=list(map(max,zip(*verts)));lo=list(map(min,zip(*verts)))
    mesh(id,[tuple((2*v[j]-hi[j]-lo[j])/max(.000001,hi[j]-lo[j]) for j in range(3)) for v in verts],faces)
    for p in geo[id].polygons:p.use_smooth=True
def vec(x,y,z):return mu.Vector((x,-z,y))
def aim(obj,target):obj.rotation_euler=(target-obj.location).to_track_quat('-Z','Y').to_euler()
materials={}
def mat(c,emission=False,surface=""):
    if surface not in {"Wood","WoodPlanks","Brick","Sandstone","Slate","Sand","Fabric"}:surface=""
    key=tuple(c)+(emission,surface)
    if key in materials:return materials[key]
    m=bpy.data.materials.new("coat")
    rgb=tuple(x**2.2 for x in c[:3])+(1,)
    m.diffuse_color=rgb
    if len(c)==4 and c[3]<1 or emission:
        m.use_nodes=True
        tree=m.node_tree
        out=tree.nodes.get('Material Output')
        if emission:
            node=tree.nodes.new("ShaderNodeEmission");node.inputs[0].default_value=rgb
        else:
            node=tree.nodes.new("ShaderNodeBsdfTransparent")
            node.inputs[0].default_value=tuple(1-c[3]*(1-x) for x in c[:3])+(1,)
        tree.links.new(node.outputs[0],out.inputs[0])
    else:
        m.use_nodes=True
        node=m.node_tree.nodes.get("Principled BSDF")
        node.inputs["Base Color"].default_value=rgb
        node.inputs["Roughness"].default_value=.63
        node.inputs["Specular IOR Level"].default_value=.08
        node.inputs["Emission Color"].default_value=rgb
        node.inputs["Emission Strength"].default_value=.53
        if surface:
            tree=m.node_tree
            geoNode=tree.nodes.new('ShaderNodeNewGeometry')
            coord=tree.nodes.new('ShaderNodeVectorMath');coord.operation="MULTIPLY"
            tree.links.new(geoNode.outputs[0],coord.inputs[0])
            coord.inputs[1].default_value=(.33,4,4) if surface.startswith("Wood") else (3,3,3)
            noise=tree.nodes.new("ShaderNodeTexNoise")
            tree.links.new(coord.outputs[0],noise.inputs[0])
            noise.inputs["Scale"].default_value=2.15
            tint=tree.nodes.new("ShaderNodeMixRGB")
            tint.inputs[1].default_value=tuple(a*.59 for a in rgb)
            tint.inputs[2].default_value=tuple(a*1.32 for a in rgb)
            tree.links.new(noise.outputs[0],tint.inputs[0])
            tree.links.new(tint.outputs[0],node.inputs["Base Color"])
            bump=tree.nodes.new("ShaderNodeBump");bump.inputs["Distance"].default_value=.033
            tree.links.new(noise.outputs[0],bump.inputs["Height"]);tree.links.new(bump.outputs[0],node.inputs["Normal"])
    materials[key]=m
    return m
def obj(n,g,M,col):
    o=bpy.data.objects.new(n,g)
    s.collection.objects.link(o);o.matrix_world=M
    if not g.materials:g.materials.append(col)
    o.material_slots[0].link='OBJECT';o.material_slots[0].material=col
    return o
def tr(x,y,z):return mu.Matrix.Translation((x,y,z))
def diag(x,y,z):return mu.Matrix.Diagonal((x,y,z,1))
font=bpy.data.fonts.load('/usr/share/fonts/truetype/open-sans/OpenSans-ExtraBold.ttf')
def text(info,m,size):
    word,face,*rgb=info
    f=bpy.data.curves.new('letter','FONT')
    f.body=word;f.align_x='CENTER';f.align_y='CENTER'
    f.font=font;f.space_line=.94;f.resolution_u=3
    if face=='Back':m=m@mu.Matrix.Rotation(math.pi,4,'Y')
    f.size=min(size[0]*.94/(.641*max(map(len,word.split('\n')))),size[1]*.95/len(word.split('\n')))
    o=obj('Type',f,m@tr(0,0,-size[2]/2-.04)@diag(-1,1,-1),mat(rgb,True))
    f2=f.copy();f2.offset=f.size*.039
    obj('Rim',f2,m@tr(0,-.021,-size[2]/2-.018)@diag(-1,1,-1),mat((.03,.06,.14),True))
# Reconstruct the Roblox one-stud grid on each flagged face in local coordinates.
def grid(w,h):
    key="stud%dx%d"%(w,h)
    if key not in geo:
        vs=[];fs=[]
        for i in range(w):
            for j in range(h):
                u=i-w/2+.5;v=j-h/2+.5
                idx=len(vs)
                for z,r in [(0,.282),(.068,.282),(.085,.246)]:
                    for a in range(10):
                        q=a*math.pi/5
                        vs.append((u+math.cos(q)*r,v+math.sin(q)*r,z))
                for off in (idx,idx+10):
                    for a in range(10):
                        b=off+(a+1)%10
                        fs.append((off+a,b,b+10,off+a+10))
                fs.append(tuple(range(idx+20,idx+30)))
        mesh(key,vs,fs)
    return geo[key]
for k,t,dim,col,n,info,stud,surface in json.load(open('/tmp/'+args[2]+'.json')):
    if abs(t[0])>144 and dim[0]<100:continue
    if k not in geo:readmesh(k)
    R=mu.Matrix((t[3:6],t[6:9],t[9:12]))
    origin=(mu.Matrix(((1,0,0),(0,0,-1),(0,1,0)))@R).to_4x4()
    origin.translation=vec(*t[:3])
    if info:text(info,origin,dim)
    if n=='Port light' and t[2]<10:
        light=bpy.data.lights.new("pod","AREA")
        light.energy=212;light.color=(.76,.94,1);light.shape="DISK";light.size=6
        lamp=bpy.data.objects.new("pool",light)
        s.collection.objects.link(lamp); lamp.location=vec(t[0],t[1]-.28,t[2]+.75)
        aim(lamp,vec(t[0],t[1]-4.6,t[2]+6))
    M=origin@diag(*[v*.5 for v in dim])
    if k=='Cylinder':M=M@mu.Matrix.Rotation(math.pi/2,4,'Y')
    obj(n,geo[k],M,mat(col,surface=surface))
    if n=='Lawn':stud=0
    if stud and abs(t[0])<110:
        for face in range(6):
            if not stud&(1<<face): continue
            axis=face//2
            w,h=[min(210,int(v+.05)) for j,v in enumerate(dim) if j!=axis]
            if n=='Lawn': h=64
            if w*h==0:continue
            D=mu.Matrix.Rotation(math.pi/2,4,"Y") if axis==0 else mu.Matrix.Rotation(-math.pi/2,4,'X') if axis==1 else mu.Matrix.Identity(4)
            if axis==0:w,h=h,w
            if face%2:D=D@mu.Matrix.Rotation(math.pi,4,'Y')
            obj('relief',grid(w,h),origin@D@tr(0,0,dim[axis]*.5),mat(col))
bpy.ops.object.light_add(type='SUN',location=(5,7,12))
sun=bpy.context.object;sun.data.energy=1.36;sun.data.angle=.21
aim(sun,vec(0,0,0))
bpy.ops.object.camera_add()
cam=s.camera=bpy.context.object
views={'reelhome':((44,6.8,-72),(51.3,7.32,1.0),33.9),'reeltower':((39,15,-73),(52,24.7,1.0),29),'market':((8,7,-38),(0,10,1),29),'walk':((-19,10,-29),(26,6,-7),23),'base':((40,6.9,-32),(49,6,0),16.2),'harbour':((46,10,-42),(33,9,1),16.6),'inlet':((4,6,-64),(0,5,-101),24),'exchange':((4.75,5.7,-19.5),(0,7.4,1.0),22),'dock':((-9,7,-19),(2,8.1,-52),23)}
for view in args[2:]:
    eye,target,fl=views[view]
    cam.location=vec(*eye);aim(cam,vec(*target));cam.data.lens=fl
    s.render.filepath='/tmp/'+view+'.png'
    bpy.ops.render.render(write_still=True)
