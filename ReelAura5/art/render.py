# Offline inspection of native part geometry. No Roblox renderer required.
import bpy,sys,mathutils as mu,json,math
args=sys.argv[sys.argv.index("--")+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine='CYCLES'
s.cycles.samples=16
s.cycles.max_bounces=1
s.cycles.transparent_max_bounces=6
s.cycles.use_denoising=False
s.render.resolution_x=int(args[2])
s.render.resolution_y=int(args[3])
s.view_settings.view_transform='Standard'
s.world=bpy.data.worlds.new('sky')
s.world.color=(.24,.31,.42)
s.world.cycles.sampling_method="NONE"
s.render.film_transparent=True
geo={}
for k,op in [('Cylinder',bpy.ops.mesh.primitive_cylinder_add),('Orb',bpy.ops.mesh.primitive_uv_sphere_add),('Block',bpy.ops.mesh.primitive_cube_add)]:
    op()
    obj=bpy.context.object
    geo[k]=obj.data
    if k!='Block': bpy.ops.object.shade_smooth()
    bpy.data.objects.remove(obj,do_unlink=True)
wedge=bpy.data.meshes.new("Wedge")
wedge.from_pydata([(-1,-1,-1),(1,-1,-1),(1,-1,1),(-1,-1,1),(-1,1,1),(1,1,1)],[],[(0,1,2,3),(3,2,5,4),(0,4,5,1),(0,3,4),(1,5,2)])
geo["Wedge"]=wedge
def vec(x,y,z):return mu.Vector((x,-z,y))
def aim(obj,target):obj.rotation_euler=(target-obj.location).to_track_quat('-Z','Y').to_euler()
materials={}
for k,t,dim,col,n in json.load(open(args[0])):
    if col[3]<.5:continue
    obj=bpy.data.objects.new(n,geo[k])
    s.collection.objects.link(obj)
    R=mu.Matrix((t[3:6],t[6:9],t[9:12]))
    M=mu.Matrix(((1,0,0),(0,0,-1),(0,1,0)))@R@mu.Matrix.Diagonal([v*.5 for v in dim])
    if k=='Cylinder':M=M@mu.Matrix.Rotation(math.pi/2,3,'Y')
    obj.matrix_world=M.to_4x4()
    obj.location=vec(*t[:3])
    glow=n in ("Iris","Glint","Pulse","Lure","Port light")
    key=tuple(col)+(glow,)
    if key not in materials:
        mat=bpy.data.materials.new(n)
        mat.diffuse_color=tuple(v**2.2 for v in col[:3])+(1,)
        mat.use_nodes=True
        sh=mat.node_tree.nodes.get('Principled BSDF')
        sh.inputs['Alpha'].default_value=col[3]
        sh.inputs['Base Color'].default_value=mat.diffuse_color
        sh.inputs["Roughness"].default_value=.415
        sh.inputs["Specular IOR Level"].default_value=.25
        sh.inputs["Emission Color"].default_value=mat.diffuse_color
        sh.inputs["Emission Strength"].default_value=1.18 if glow else .09
        materials[key]=mat
    if not obj.data.materials:obj.data.materials.append(materials[key])
    obj.material_slots[0].link='OBJECT'
    obj.material_slots[0].material=materials[key]
bpy.ops.object.light_add(type='SUN',location=(-7,6,10))
sun=bpy.context.object
sun.data.energy=3.2
sun.data.angle=.47
aim(sun,vec(0,0,0))
for loc,power,c in [((3,-7,4),4.7,(.38,.8,1)),((4,6,0),1.08,(1,.67,.51))]:
    bpy.ops.object.light_add(type='SUN',location=loc)
    sun=bpy.context.object;sun.data.energy=power;sun.data.color=c;sun.data.angle=.45
    aim(sun,vec(0,0,0))
bpy.ops.object.camera_add(location=vec(*map(float,args[4:7])))
cam=s.camera=bpy.context.object
aim(cam,vec(*map(float,args[7:10])))
cam.data.type='ORTHO'
cam.data.ortho_scale=float(args[10])
s.render.filepath=args[1]
bpy.ops.render.render(write_still=True)
