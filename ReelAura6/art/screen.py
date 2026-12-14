"""Optional OpenGL review of Roblox part transforms sampled by tests/phone movie.
The game itself runs entirely in Studio. This renderer approximates surfaces and UI."""
import json, math, os, sys, subprocess, gzip, struct, functools
import moderngl as gl
import numpy as np
from PIL import Image,ImageDraw,ImageFont
ctx=gl.create_standalone_context(backend='egl')
W,H=1280,720
S=1
width,height=int(W*S),int(H*S)
rgb=ctx.texture((width,height),4)
depth=ctx.depth_texture((width,height));depth.compare_func=''
frame=ctx.framebuffer([rgb],depth)
buffer=ctx.simple_framebuffer((width,height))
shader=ctx.program(vertex_shader="""#version 330
in vec3 v,n,center,u,vv,w,params;
in vec4 color;
uniform mat4 proj;
out vec3 N,xy,dims,P;
flat out vec3 options;
flat out vec4 tint;
void main(){
    mat3 M=mat3(u,vv,w);
    N=normalize(M*(n/vec3(dot(u,u),dot(vv,vv),dot(w,w))));
    dims=vec3(length(u),length(vv),length(w));
    xy=v*dims;
    P=M*v+center;
    gl_Position=proj*vec4(P,1.);
    tint=color;
    options=params;
}
""",fragment_shader="""#version 330
in vec3 N,xy,dims,P;
flat in vec4 tint;
flat in vec3 options;
uniform vec3 eye;
uniform int wet;
out vec4 f;
void main(){
    vec3 n=normalize(N);
    vec3 up=normalize(vec3(.52,.95,.32));
    vec3 gaze=normalize(eye-P);
    float shade=.72+.31*max(0.,dot(n,up))+.081*n.y;
    float dist=length(eye-P);
    int mask=int(options.x);
    if(mask>0){
        vec3 len=abs(xy/dims);
        vec2 uv;int i;
        if(len.x>len.z && len.x>len.y){uv=xy.yz;i=0;if(xy.x<0.)i++;}
        else if(len.y>len.z){uv=xy.xz;i=2;if(xy.y<0.)i++;}
        else {uv=xy.xy;i=4;if(xy.z<0.)i++;}
        if((mask & (1<<i))!=0){
            vec2 v=fract(uv)-.5;
            float d=length(v);
            float a=max(.016,fwidth(d));
            float ring=1.-smoothstep(.0,a*.67+.042,abs(d-.256));
            float dotfade=1.-smoothstep(36.,100.,dist);
            float lip=smoothstep(.23,.26,d)*(1.-smoothstep(.29,.36,length(v+vec2(.034,.05))));
            shade+=(.035*(1.-smoothstep(.22,.32,d))+ring*(v.y+v.x*.54)-.21*lip)*dotfade;
        }
    }
    if(options.y==2.)shade+=.031*sin(xy.z*63.+2.*sin(xy.x*1.4)+4.*sin(xy.z*17.1));
    float shiny=pow(max(0.,dot(n,normalize(up+gaze))),38.);
    vec3 col=tint.rgb*shade+(.052*shiny+.035*pow(1.-abs(dot(n,gaze)),3.));
    if(options.y==1.)col=tint.rgb*1.19;
    if(wet==1){
        col=mix(col,vec3(.13,.54,.78),smoothstep(12.,47.,dist)*.48);
        float beam=sin(P.x*.52-P.y*.16+.4*sin(P.z*1.2));
        col+=vec3(.025,.043,.049)*max(beam,0.)*smoothstep(8.,21.,dist);
    } else {
        col=mix(col,vec3(.63,.88,1.),smoothstep(41.,280.,dist)*.56);
    }
    f=vec4(col,options.z>.5?.06:tint.a);
}
""")
post=ctx.program(vertex_shader="""#version 330
out vec2 q;
void main(){
    vec2 v=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
    gl_Position=vec4(v*2.-1.,0.,1.);q=v;
}""",fragment_shader="""#version 330
in vec2 q;
uniform sampler2D tex,dep;
uniform float focus;
uniform vec3 edge;
out vec4 frag;
float z(vec2 u){return .13/max(.0001,1.-texture(dep,u).r);}
void main(){
    vec2 px=1./vec2(textureSize(tex,0));
    vec4 base=texture(tex,q);
    float d=z(q);
    float ao=0.,pet=0.;
    vec3 col=base.rgb;
    float blur=1.65*smoothstep(focus+6.,focus+30.,d);
    vec3 b=vec3(0.);
    for(int i=0;i<10;i++){
        float a=float(i)*2.4;
        vec2 dv=vec2(cos(a),sin(a))*px;
        vec2 c=q+dv*2.4;
        pet+=texture(tex,c).a<.15?1.:0.;
        float dz=d-z(q+dv*(3.+float(i)*.77));
        ao+=smoothstep(.04,.56,dz)*(1.-smoothstep(.64,2.5,dz));
        if(blur>.02)b+=texture(tex,q+dv*blur).rgb;
    }
    if(blur>.02)col=mix(col,b*.1,.79);
    col*=1.-.023*ao;
    if(pet>.1 && base.a>.15)col=mix(col,edge,min(1.,pet*.62));
    if(d>500.)col=mix(vec3(.72,.92,1.),vec3(.13,.63,1.),q.y);
    col=mix(vec3(dot(col,vec3(.21,.72,.07))),col,1.08);
    frag=vec4(col,1.);
}
""")
screen=ctx.vertex_array(post,[])
post['tex']=0;post['dep']=1
geo={}
def polygon(key,vs,fs):
    out=[]
    for face in fs:
        a,b,c=np.array([vs[i] for i in face[:3]])
        n=np.cross(b-a,c-a);n=n/np.linalg.norm(n)
        for j in range(2,len(face)):
            for i in (face[0],face[j-1],face[j]):out.append((*vs[i],*n))
    geo[key]=ctx.buffer(np.float32(out))
polygon('Block',[(x,y,z)for z in (-1,1)for y in(-1,1)for x in(-1,1)],[(0,2,3,1),(4,5,7,6),(0,4,6,2),(1,3,7,5),(0,1,5,4),(2,6,7,3)])
polygon('Wedge',[(-1,-1,-1),(1,-1,-1),(1,-1,1),(-1,-1,1),(-1,1,1),(1,1,1)],[(0,1,2,3),(3,2,5,4),(0,4,5,1),(1,5,2),(0,3,4)])
for typ in ('Orb','Cylinder'):
    out=[]
    def vert(i,j):
        a=math.pi*2*i/24;c,s=math.cos(a),math.sin(a)
        if typ=='Cylinder':
            if j==0 or j==3:return (1 if j else -1,0,0,1 if j else -1,0,0)
            return (2*j-3,c,s,0,c,s)
        t=j*math.pi/14-math.pi/2
        return (math.cos(t)*c,math.sin(t),math.cos(t)*s)*2
    for i in range(24):
        for j in range(14 if typ=='Orb' else 3):
            for x,y in [(0,0),(0,1),(1,1),(1,1),(1,0),(0,0)]:
                v=vert(i+x,j+y)
                if typ=='Cylinder' and j!=1:v=v[:3]+(1 if j else -1,0,0)
                out.append(v)
    geo[typ]=ctx.buffer(np.float32(out))
geo['Ball']=geo['Orb']
def external(key):
    path='/tmp/studiomesh/'+key+'.mesh'
    if not os.path.isfile(path):return False
    data=open(path,'rb').read()
    if data[:2]==b'\x1f\x8b':data=gzip.decompress(data)
    raw=data.split(b'\n',1)[1]
    size,mode,nv,nf=struct.unpack_from('<HHII',raw)
    step=40 if size==24 else mode&255
    v=np.ndarray((nv,6),dtype='<f4',buffer=raw,offset=size,strides=(step,4)).copy()
    fs=np.ndarray((nf,3),dtype='<u4',buffer=raw,offset=size+nv*step)
    if size==24:
        lod=struct.unpack_from('<II',raw,size+nv*step+nf*12)
        if lod[1]:fs=fs[:lod[1]]
    p=v[:,:3];p[:]=2*(p-p.min(0))/np.maximum(np.ptp(p,axis=0),.00001)-1.
    geo[key]=ctx.buffer(v[fs].astype('f4'))
    return True
def instance(rows):
    bat={}
    for row in rows:
        k,t,d,c,n,info,mask,mat,*pet=row
        if k not in geo and not external(k):continue
        a,b,z=[x*.5 for x in d]
        if n=='Shoal':k='Block'
        flags=1 if mat=='Neon' else 2 if mat.startswith('Wood') else 0
        data=(*t[:3],t[3]*a,t[6]*a,t[9]*a,t[4]*b,t[7]*b,t[10]*b,t[5]*z,t[8]*z,t[11]*z,*c,mask,flags,1 if pet else 0)
        bat.setdefault((k,c[3]<.999),[]).append(data)
    items=[]
    for (k,trans),ls in bat.items():
        buf=ctx.buffer(np.float32(ls))
        vao=ctx.vertex_array(shader,[(geo[k],'3f 3f','v','n'),(buf,'3f 3f 3f 3f 4f 3f /i','center','u','vv','w','color','params')])
        items.append((vao,buf,len(ls),trans))
    return items
coast=instance([r for r in json.load(open('/tmp/exhibit.json')) if (abs(r[1][0])<128 and r[1][2]<-26 or r[2][0]>120)])
stars=os.environ.get('RA_STARS')=='1'
trench=[] if stars else instance(json.load(open('/tmp/canyon.json')))
frames=json.load(open('/tmp/signatures.json' if stars else '/tmp/frames.json'))
def render(idx):
    cam,fov,parts,labels,flash,extra,msg,phase,cursor,w,progress=frames[idx]
    eye=cam[:3];wet=eye[1]<-3
    M=np.eye(4);M[:3,:3]=np.array(cam[3:]).reshape(3,3).T;M[:3,3]=-M[:3,:3]@eye
    f=1/math.tan(math.radians(fov*.5))
    proj=np.array([[f*H/W,0,0,0],[0,f,0,0],[0,0,-1,-.26],[0,0,-1,0]])
    shader['proj'].write(np.float32((proj@M).T).tobytes())
    shader['eye'].value=tuple(eye)
    shader['wet'].value=int(wet)
    actor=instance(parts)
    frame.use();frame.clear(.34,.68,1,1);ctx.enable(gl.DEPTH_TEST)
    items=(trench if wet else coast)+actor
    ctx.disable(gl.BLEND)
    for transparent in [False,True]:
        if transparent:
            ctx.enable(gl.BLEND)
            ctx.blend_func=gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA,gl.ZERO,gl.ONE
            frame.depth_mask=False
        for vao,buf,num,tr in items:
            if tr==transparent:vao.render(instances=num)
    frame.depth_mask=True
    for vao,buf,_,_ in actor:vao.release();buf.release()
    ctx.disable(gl.BLEND);ctx.disable(gl.DEPTH_TEST)
    buffer.use();rgb.use(0);depth.use(1)
    post['focus']=8. if wet else 12.
    post['edge']=(1.,.48,.7)
    screen.render(vertices=3)
    im=Image.frombytes('RGB',(width,height),buffer.read(components=3),'raw','RGB',0,-1)
    if S!=1:im=im.resize((W,H),Image.Resampling.LANCZOS)
    draw=ImageDraw.Draw(im)
    dark='#0A182C';mint='#5AF5D0';tile='#203654';white='#F4FBFF'
    def text(x,y,v,sz,c=white,border=0):
        draw.text((x,y),v,font=font(sz),fill=c,anchor="mm",stroke_fill='#0C1428',stroke_width=border)
    def box(x,y,w,h,col,r=10):
        draw.rounded_rectangle((x,y,x+w,y+h),r,fill=col)
    for i,(v,c) in enumerate(labels):text(W/2,36+i*38,v,30 if not i else 20,tuple(int(255*s) for s in c),3 if not i else 2)
    if wet and phase=="cast" and progress<5:
        box(41,260,54,245,dark,16)
        box(66,278,4,200,tile,2);box(66,278,4,40*progress,mint,2)
        for j in range(1,6):
            level=max(1,int(progress+.48));y=278+j*40
            box(52,y-16,32,32,'#FFD068' if level==j else mint if level>j else tile,16)
            text(68,y,str(j),16,dark if level>=j else white)
    if not extra:
        box(1203,204,72,48,dark,12);text(1239,228,"Leave",15,"#FF7E7B")
    if extra:
        text(640,628,extra,20,"#FFF6B1",2)
        box(544,652,192,50,mint,14);text(640,677,'Continue',20,dark)
    elif phase!='cast':
        box(452,567 if phase=="reel" else 642,376,153 if phase=="reel" else 78,dark,19)
        text(640,589 if phase=="reel" else 665,msg,18)
        box(470,611 if phase=="reel" else 687,340,15,tile,6)
        if phase=='reel':
            box(640-170*w,611,340*w,15,mint,7);box(466+340*cursor,605,8,27,white,3)
            box(466,641,348,60,mint,13);text(640,671,'REEL    [ E ]',21,dark)
        else:
            dodge='DODGE' in msg;strike='STRIKE' in msg
            dt=17.47+2.48*math.ceil((idx/18-17.47-.12)/2.48)-idx/18
            box(470,687,340*max(0,min(1,dt/2.48)),15,"#FF7E7B" if dodge else mint,6)
            for x,v,on,c in [(44,'DODGE   [ Q ]',dodge,'#FF7E7B'),(1088,'STRIKE   [ E ]',strike,mint)]:
                box(x-3,555,154,95,dark,32)
                box(x,558,148,89,c if on else tile,30)
                draw.rounded_rectangle((x+5,563,x+143,641),25,outline=c,width=2)
                for k in range(3):
                    xx=x+58+k*14
                    draw.line((xx,572,xx+6,582),fill=white,width=5)
                text(x+74,604,v,17,dark if on else white)
    if flash>.01:im=Image.blend(im,Image.new('RGB',im.size,'#CAFFFF'),flash)
    return im
@functools.lru_cache(None)
def font(sz):return ImageFont.truetype('/usr/share/fonts/truetype/open-sans/OpenSans-ExtraBold.ttf',sz)
if stars:
    canvas=Image.new('RGB',(1930,2720),'#090e1f')
    for i in range(10):
        shot=render(i)
        canvas.paste(shot.resize((952,536),Image.Resampling.LANCZOS),(8+962*(i%2),6+543*(i//2)))
    canvas.save('Previews/Reveals.jpg',quality=94)
elif len(sys.argv)>1:
    for v in sys.argv[1:]:render(int(v)).save('/tmp/frame'+v+'.png')
else:
    proc=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','18','-i','-', '-an','-vcodec','libx264','-threads','2','-pix_fmt','yuv420p','-crf','16','-preset','veryfast','-movflags','faststart','Previews/Cast.mp4'],stdin=subprocess.PIPE)
    for i in range(len(frames)):
        if not i%48:print("Frame",i,flush=True)
        proc.stdin.write(render(i).tobytes())
    proc.stdin.close();assert proc.wait()==0
