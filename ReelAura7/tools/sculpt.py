"""Author local X-forward, Y-up articulated assets and bake the Roblox reconstruction recipe."""
import bpy,os,math,sys,json
from math import pi,cos,sin,radians,sqrt
from mathutils import Matrix,Vector as V
bpy.ops.wm.read_factory_settings(use_empty=True)
out=os.path.abspath('Assets')
os.makedirs(out,exist_ok=True)
S=bpy.context.scene
S.render.engine='CYCLES';S.cycles.samples=8;S.cycles.max_bounces=2
S.cycles.use_denoising=False
S.render.resolution_x=1160; S.render.resolution_y=830
S.render.film_transparent=True
S.render.image_settings.color_mode='RGBA'
S.view_settings.view_transform='AgX'
S.view_settings.look='AgX - Medium High Contrast'
S.world=bpy.data.worlds.new('Ink');S.world.color=(.19,.24,.32)
M=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
Z=V((0,0,1));I=Matrix.Identity(3)
data={};mats={};groups={}
def rgb(hex):
    return tuple((int(hex[i:i+2],16)/255)**2.2 for i in (0,2,4))
def material(hex,finish):
    k=(hex,finish)
    if k in mats:return mats[k]
    m=bpy.data.materials.new(finish+' '+hex)
    mats[k]=m;m.use_nodes=True;m.diffuse_color=(*rgb(hex),1)
    nodes=m.node_tree.nodes;b=nodes.get('Principled BSDF');l=m.node_tree.links
    b.inputs['Base Color'].default_value=(*rgb(hex),1)
    b.inputs['Metallic'].default_value=.79 if finish=='Metal' else .14
    b.inputs['Roughness'].default_value=.27 if finish in ('Metal','Glass') else .39
    if finish=='Neon':
        b.inputs['Emission Color'].default_value=(*rgb(hex),1)
        b.inputs['Emission Strength'].default_value=2.4
    else:
        noise=nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=26
        bump=nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.26;bump.inputs['Distance'].default_value=.045
        l.new(noise.outputs['Fac'],bump.inputs['Height']);l.new(bump.outputs[0],b.inputs['Normal'])
        noise.location=(-620,-250);bump.location=(-330,-250)
    return m
def start(name,bite):
    global tree,root,groups
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    groups={}
    tree={'name':name,'mouth':bite,'joints':{},'parts':[]};data[name]=tree
    group('Pivot',(0,0,0),'')
def group(name,pos,parent='Pivot'):
    obj=bpy.data.objects.new(name,None)
    S.collection.objects.link(obj);obj.empty_display_size=.13;obj.empty_display_type='SPHERE'
    if parent:
        obj.parent=groups[parent]
        tree['joints'][name]=[parent,list(pos)]
    obj.location=M@(V(pos)-V(tree['joints'].get(parent,[None,[0,0,0]])[1]))
    groups[name]=obj
    return name
def add(n,c,pos,size,kind='Orb',rot=I,g='Pivot',f='Slate'):
    # Local Z is the longitudinal axis of spindles, tapered fins and cylinders.
    if kind=='Rod':bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=.5,depth=1)
    elif kind=='Fang':bpy.ops.mesh.primitive_cone_add(vertices=12,radius1=.5,radius2=.012,depth=1)
    elif kind=='Blade':
        verts=[(s*.5,y,z) for s in (-1,1) for y,z in ((-.5,-.5),(.5,-.5),(.34,.5))]
        mesh=bpy.data.meshes.new(n);mesh.from_pydata(verts,[],[(2,1,0),(3,4,5),(0,1,4,3),(1,2,5,4),(2,0,3,5)])
        o=bpy.data.objects.new(n,mesh);S.collection.objects.link(o);bpy.context.view_layer.objects.active=o
    else:bpy.ops.mesh.primitive_uv_sphere_add(segments=20,ring_count=12,radius=.5)
    o=bpy.context.object;o.name=n
    o.data.transform(Matrix.Diagonal(V(size)).to_4x4())
    for face in o.data.polygons:face.use_smooth=kind not in ('Rod','Blade') or len(face.vertices)==4
    if kind in ('Blade','Fang','Rod'):
        bevel=o.modifiers.new('Fillet','BEVEL');bevel.width=min(size)*.095;bevel.segments=3;bevel.limit_method='ANGLE'
        o.modifiers.new('Normals','WEIGHTED_NORMAL')
    o.data.materials.append(material(c,f))
    o.parent=groups[g];o.location=M@(V(pos)-V(tree['joints'].get(g,[None,[0,0,0]])[1]))
    o.rotation_mode='QUATERNION';o.rotation_quaternion=(M@rot).to_quaternion()
    tree['parts'].append([g,n,kind,c,f,list(pos),list(size),[v for row in rot for v in row]])
def link(n,c,a,b,r,g='Pivot',f='Slate',kind='Orb',thin=1):
    a,b=V(a),V(b);v=b-a
    add(n,c,(a+b)/2,(r*thin,r,v.length+(r*.58 if kind=='Orb' else 0)),kind,Z.rotation_difference(v).to_matrix(),g,f)
def orb(n,c,p,size,g='Pivot',f='Slate',turn=0,kind='Orb'):
    add(n,c,p,size,kind,Matrix.Rotation(radians(turn),3,'Z'),g,f)
def fang(a,b,w,g,c='FCE7B2'):link('Ivory',c,a,b,w,g,'Marble','Fang')
def sail(a,b,w,g,c):
    link('Membrane',c,a,b,w,g,'Fabric','Blade',.18)
    link('Hem','ECB560',a,b,w*.072,g,'Metal')
def circle(n,c,p,u,v,r,th,g,f='Metal',N=16):
    def point(i):
        return V(p)+(cos(i*2*pi/N)*V(u)+sin(i*2*pi/N)*V(v))*r
    for i in range(N):link(n,c,point(i),point(i+1),th,g,f,'Rod')
def eye(p,r,s,c,g):
    p=V(p);d=V((.19,0,s))
    orb('Eye socket','081220',p,(r*1.38,r*1.27,r),g,'Glass')
    orb('Iris',c,p+d*r*.29,(r,r*.95,r*.66),g,'Neon')
    orb('Slit','140D20',p+d*r*.61,(r*.27,r*.78,r*.19),g,'Glass')
    orb('Catchlight','FFF7DA',p+d*r*.7+V((.09,.23,0))*r,(r*.18,)*3,g,'Neon')
def mouth(x,y,L,H,z,n,g,body):
    jaw=group('Mandible',(x,y,0),g)
    orb('Upper maxilla',body,(x+L*.43,y+H*.48,0),(L*1.37,.86*H,z*2.14),g,'Slate',19)
    orb('Cavern','210F28',(x+.28*L,y,0),(.81*L,1.34*H,1.92*z),g)
    orb('Chin',body,(x+L*.49,y-.62*H,0),(1.23*L,.5*H,z*1.94),jaw,'Slate',-22)
    for s in [-1,1]:
        for j,part in [(-1,jaw),(1,g)]:
            def row(t):return V((x+t*L,y+j*H*(.087+.78*t),z*s*(1-.39*t**4)))
            for k in range(n):
                a=row(k/n);b=row((k+1)/n);p=a.lerp(b,.61)
                link('Gums','A03E5D',a,b,.16,part)
                link('Ridge',body,a+V((0,.12*j,0)),b+V((0,.12*j,0)),.22,part)
                fang(p,p+V((-.12,-j*H*(.26+.18*(k%2)+.19*k/n),-.07*s)),1.02*L/n,part)
            fang(row(.97),row(.97)+V((-.16,-j*.78*H,-s*.16)),.245,part)
def serpent():
    start('ReefSerpent',(3.83,.39,0))
    jade,foam,gold='197B80','BCECD3','E9AB51'
    pts=[(1.75,.57,0),(.94,1.05,0),(-.06,1.14,.15),(-1.06,.84,.34),(-1.86,.18,.36),(-2.08,-.57,.27),(-1.74,-1.25,.04),(-1.02,-1.58,-.19),(-.17,-1.61,-.48),(.55,-1.31,-.68)]
    prev='Pivot'
    for i,p in enumerate(pts):
        p=V(p);r=.96-.075*i
        g=group('Spine%02d'%i,p,prev);prev=g
        orb('Vertebra',jade,p,(2.18*r,2*r,1.97*r),g)
        if i:link('Tendon',jade,pts[i-1],p,2.03*r,g)
        v=(V(pts[max(0,i-1)])-V(pts[min(i+1,len(pts)-1)])).normalized();up=V((-v.y,v.x,0))
        fang(p+up*r*.63,p+up*(1.87*r)-v*.77*r,.58*r,g,gold)
        for s in (-1,1):
            side=V((0,0,s))
            a=p+side*r*.91
            link('Gorget',foam,a+up*r*.65,a-up*.62*r-v*.44*r,.22*r,g,'Marble')
            orb('Tide pearl','50FFDA',a+side*.071,(.19*r,.34*r,.18*r),g,'Neon')
            for k in range(3):
                v2=a+up*r*(.38-k*.33)+v*r*.31
                orb('Scute','329C91',v2,(.45*r,.32*r,.17*r),g,'Metal',-25)
    for t in (-1,1):sail(pts[-1],(1.76,-1.24+t*.7,-.78),.63,prev,'31A494')
    mouth(1.95,.38,1.96,.91,.81,7,'Spine00',jade)
    for s in [-1,1]:
        g=group('Eye'+str(s),(2.51,1.13,.86*s),'Spine00')
        eye((2.51,1.13,.86*s),.52,s,'FAD760',g)
        link('Brow',foam,(2.89,1.34,.98*s),(1.72,1.76,1.09*s),.24,'Spine00','Marble')
        fang((2.04,1.31,.69*s),(.73,2.42,1.27*s),.48,'Spine00',gold)
        g=group('Fin'+str(s),(1.42,.56,.86*s),'Spine00')
        for j in range(3):sail((1.42,.56,.86*s),(.12-.32*j,.21-.43*j,(1.3+.35*j)*s),.62,g,'28A996')
        prevp=V((3.43,.85,.62*s))
        for k in range(1,10):
            p=V((3.43+.6*sin(k*.52),.85-k*.268,(.62+.17*k)*s))
            link('Barbel',gold,prevp,p,.127-.008*k,'Spine00','Metal')
            prevp=p
def angler():
    start('AbyssalLeviathan',(3.69,-.48,0))
    a,b,c='212440','735582','FF634A'
    orb('Body',a,(-.57,0,0),(5.31,3.35,3.29))
    orb('Belly','934D69',(-.44,-.62,0),(4.6,2.7,2.83))
    mouth(.65,-.51,2.99,1.76,1.32,12,'Pivot',b)
    tail=group('Tail',(-2.26,0,0))
    link('Tail stock',a,(-1.99,0,0),(-3.85,.1,0),1.52,tail)
    for s in [-1,1]:
        sail((-3.46,0,0),(-4.76,1.84*s,0),1.32,tail,'C34B60')
        group('Eye'+str(s),(1.38,1.01,s*1.16))
        eye((1.38,1.01,s*1.16),.76,s,'FFC762','Eye'+str(s))
        fang((1.98,1.31,1.2*s),(.26,2.16,1.4*s),.51,'Pivot','936077')
        for k in range(5):
            x=.66-k*.52;z=(1.6-.099*k)*s
            link('Gill cover',b,(x,.81,z),(x-.66,-.77,z),.35)
            link('Luminous slit',c,(x-.17,.62,z+.093*s),(x-.71,-.51,z+.11*s),.082,'Pivot','Neon')
            for l in range(3):
                orb('Fleck','B497BA',(x-.18*l,.32*l,1.64*s-.05*l*s),(.108,)*3)
        g=group('Fin'+str(s),(-.29,0,1.42*s))
        for i in range(4):sail((-.22,-.23,1.31*s),(-.77-.52*i,-1.84+.12*i,(2.17+.26*i)*s),.76,g,'B23B5D')
    for i in range(7):
        g=group('Dorsal'+str(i),(.49-.53*i,1.28-.024*i*i,0))
        sail((.49-.53*i,1.28-.024*i*i,0),(-.59-.53*i,2.72-.18*i,0),.91,g,'AC3554')
    g=group('Lantern',(.62,1.45,0))
    def pt(t):return (.58+3.74*t,1.46+5.7*t*(1-t)+.49*t,0)
    for i in range(14):link('Filament',b,pt(i/14),pt((i+1)/14),.19-.006*i,g)
    orb('Lamp housing','EABD77',pt(1),(.46,.49,.49),g,'Metal',0,'Gem')
    orb('Siren lure','FF6121',(4.32,1.7,0),(.58,.79,.58),g,'Neon')
    circle('Beacon','F2AB47',(4.32,1.71,0),(1,0,0),(0,0,1),.412,.054,g)
def kraken():
    start('VoidKraken',(1.26,.24,0))
    a,b,c='322457','9E4BA1','FE69E0'
    orb('Hood',a,(0,1.02,0),(3.45,3.63,3.47))
    orb('Heart','661B73',(1.24,.23,0),(1.49,1.91,1.91))
    circle('Iris ring','F7BE5B',(1.93,.25,0),(0,1,0),(0,0,1),.73,.15,'Pivot','Metal',20)
    orb('Reactor',c,(2,.25,0),(.72,1.23,1.23),'Pivot','Neon')
    orb('Event horizon','310A48',(2.28,.25,0),(.32,.77,.77),'Pivot','Glass')
    for s in (-1,1):
        g=group('Eye'+str(s),(1.36,1.4,.92*s))
        eye((1.36,1.4,.92*s),.64,s,'AFFCFF',g)
        link('Cowl',b,(1.52,1.57,.63*s),(.58,2.3,1.68*s),.38)
        g=group('Fin'+str(s),(0,1.78,1.1*s))
        for k in range(3):sail((0,1.64,1.18*s),(-1.25-.37*k,2.67-.43*k,2.28*s),.8,g,b)
    for i in range(7):
        t=pi*i/6
        fang((.88,2.21,1.12*cos(t)),(.34,2.94+.53*sin(t)**5,1.73*cos(t)),.37,'Pivot','F2C366')
    g=group('Mandible',(1,-.41,0))
    for s in (-1,1):fang((1.46,-.38,.56*s),(1.9,-1.41,.15*s),.58,g)
    for i in range(8):
        a0=i*pi/4+.15
        dr=V((cos(a0),0,sin(a0)));side=V((-sin(a0),0,cos(a0)))
        pts=[]
        for j in range(10):
            t=j/9
            r=1.12+3.75*sin(t*1.98)
            y=.27-6.17*t+5.41*t*t+1.6*(-1)**i*t*t
            pts.append(dr*r+side*(sin(t*pi*1.6)*(.53+.16*i))+V((0,y,0)))
        parent='Pivot'
        for j in range(9):
            if j%3==0:parent=group('Arm%d_%d'%(i,j//3),pts[j],parent)
            u,v=pts[j:j+2];w=1.08-j*.105
            link('Tentacle',a if j<=4 else '703279',u,v,w,parent)
            orb('Knuckle',a if j<=4 else '703279',v,(w*.87,)*3,parent)
            below=(v-u).normalized().cross(side).normalized()
            if below.y>0:below=-below
            p=(u+v)*.5+below*w*.456
            orb('Sucker',b,p,(.43*w,.32*w,.46*w),parent)
            orb('Pulse',c,p+below*.1*w,(.256*w,)*3,parent,'Neon')
def rod():
    start('MythicAuraRod',(0,4.36,0))
    dark,gold,light='19233D','FFBD52','4CF8FF'
    def shaft(y1,y2,w,mat,f='Metal'):link('Blank',mat,(0,y1,0),(0,y2,0),w,'Pivot',f,'Rod')
    shaft(-.56,.63,.249,dark,'Fabric')
    for i in range(8):shaft(-.55+.143*i,-.51+.143*i,.268,gold if i%3==0 else '462F50')
    shaft(.55,1.49,.23,gold)
    shaft(1.22,4.41,.093,dark)
    shaft(1.22,1.81,.19,dark)
    shaft(1.8,3.02,.139,light,'Neon')
    for j in range(6):
        y=1.64+j*.509
        shaft(y,y+.088,.184,gold)
        circle('Guide',gold,(0,y,-.13),(1,0,0),(0,0,1),.084,.026,'Pivot','Metal',10)
    g=group('Reel',(0,.87,.36))
    for k in (-1,1):
        link('Flange',gold,(.169*k,.87,.36),(.218*k,.87,.36),.746,g,'Metal','Rod')
        circle('Bearing',light,(.22*k,.87,.36),(0,1,0),(0,0,1),.258,.045,g,'Neon')
        orb('Axle',dark,(.246*k,.87,.36),(.127,.23,.23),g,'Metal',0,'Gem')
    link('Spool',dark,(-.18,.87,.36),(.18,.87,.36),.59,g,'Metal','Rod')
    link('Crank',gold,(.29,.87,.36),(.33,.52,.06),.079,g,'Metal','Rod')
    link('Crank grip',dark,(.33,.52,.06),(.59,.52,.06),.13,g,'Fabric','Rod')
    for j in range(3):
        y=1.64+.34*j
        g=group('Orbit'+str(j),(0,y,0))
        circle('Energy',light,(0,y,0),(1,0,0),(0,.25,1),.335-.045*j,.048,g,'Neon')
        for s in [-1,1]:fang((.19*s,y,0),(.36*s,y+.35,0),.11,g,gold)
    orb('Tip',light,(0,4.36,0),(.154,)*3,'Pivot','Neon')
def export(name,turn,el,scale):
    tree['turn']=turn
    objs=list(S.objects)
    bpy.context.view_layer.update()
    for ob in objs:
        if ob.type=='MESH':
            ob.data.update()
            assert not ob.data.validate(verbose=False),ob.name
    dest=os.path.join(out,name)
    bpy.ops.wm.save_as_mainfile(filepath=dest+'.blend',copy=True)
    bpy.ops.export_scene.fbx(filepath=dest+'.fbx',use_mesh_modifiers=True,object_types={'MESH','EMPTY'},add_leaf_bones=False,bake_anim=False)
    bpy.ops.export_scene.gltf(filepath=dest+'.glb',export_format='GLB',export_apply=True,export_texcoords=True)
    cam=bpy.data.objects.new('Review',bpy.data.cameras.new('Camera'));S.collection.objects.link(cam);S.camera=cam
    cam.data.type='ORTHO';cam.data.ortho_scale=scale
    target=V((0,0,1.81 if name.endswith('Rod') else .47 if name.startswith('Void') else 0))
    a=radians(turn)
    cam.location=target+V((sin(a)*14,-cos(a)*14,el));cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler()
    if name.endswith('Rod'):cam.rotation_euler.rotate_axis('Z',-.52)
    for pos,power,size,color in [((4,-4,7),780,5,(1,.73,.61)),((-4,-6,1),500,5,(.39,.83,1)),((-2,4,5),1450,4,(.42,.84,1))]:
        light=bpy.data.lights.new('Caustic','AREA');light.energy=power;light.size=size;light.color=color
        o=bpy.data.objects.new('Rim',light);S.collection.objects.link(o);o.location=pos;o.rotation_euler=(target-V(pos)).to_track_quat('-Z','Y').to_euler()
    S.render.filepath=os.path.abspath('Previews/'+name+'.png')
    bpy.ops.render.render(write_still=True)
    print('SCULPT',name,len(tree['parts']),len(tree['joints']),flush=True)
for fn,turn,e,z in [(rod,39,1,7.55),(serpent,23,2,9.1),(angler,24,1,10.9),(kraken,71,4.5,11.6)]:
    fn();export(tree['name'],turn,e,z)
json.dump(data,open('Assets/rigs.json','w'),separators=(',',':'))
