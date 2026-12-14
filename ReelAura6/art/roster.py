"""Typeset the numbered aquarium catalogue using the actual model render and Atlas."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import json, csv, numpy as np
data=json.load(open('/tmp/atlas.json'))
pets=Image.open('/tmp/grid2.png').convert('RGBA')
W,H=3160,1628
X,Y=93,177
cell,step=430,282
cw,ch=cell-12,step-13
fonts='/usr/share/fonts/truetype/open-sans/OpenSans-'
rng=np.random.default_rng(475)
def shade(w,h,bg,light,noise=1):
    y,x=np.mgrid[:h,:w]
    d=((x/w-.49)**2*3.6+(y/h-.43)**2*2.35)
    c=np.array(bg)[None,None,:]+np.array(light)[None,None,:]*np.exp(-2*d)[:,:,None]
    c+=rng.normal(0,noise,(h,w,1))
    return Image.fromarray(np.clip(c,0,255).astype('uint8'))
page=shade(W,H,[4,14,20],[5,19,23],1.25)
pen=ImageDraw.Draw(page)
def font(sz,style='CondBold'):
    return ImageFont.truetype(fonts+style+'.ttf',sz)
def label(x,y,t,sz,ink='#e5faf9',anchor='lm',style='CondBold',limit=9999):
    while font(sz,style).getlength(t)>limit: sz-=1
    pen.text((x,y),t,anchor=anchor,fill=ink,font=font(sz,style))
def bolt(x,y):
    pen.ellipse((x-4,y-4,x+4,y+4),fill='#0a141a',outline='#7e6d50',width=1)
    pen.line((x-2,y+2,x+2,y-2),fill='#988060',width=1)
# Masthead and depth axis
label(94,61,'THE ABYSSAL NIGHTMARES',84,'#ff694f')
label(1010,64,'35 DEEP-SEA MONSTERS',48,'#86dcd8')
for i,h in enumerate([24,39,60,44,28]):
    x=2723+i*19
    pen.rounded_rectangle((x,62-h//2,x+11,62+h//2),6,fill='#68efcd')
label(3088,60,'REEL AURA',47,'#e4fff8','rm','ExtraBold')
for i,t in enumerate(data['tiers']):
    x=X+cell*i
    col='#'+data['colors'][i]
    pen.line((x,139,x+cw,139),fill='#3e5152',width=2)
    width=font(27,'Bold').getlength(t.upper())/2+20
    pen.rectangle((x+cw/2-width,120,x+cw/2+width,157),fill='#07161c')
    label(x+cw/2,138,t.upper(),27,col,'mm','Bold')
def panel(x,y,pic,d,i,j):
    tint=(16,45,49) if i!=4 else (31,39,53)
    surf=shade(cw-12,ch-12,[4,16,22],tint,1.48)
    glints=ImageDraw.Draw(surf)
    for _ in range(64):
        x1=int(rng.integers(0,cw)); y1=int(rng.integers(0,ch-60));r=int(rng.integers(0,3))
        glints.ellipse((x1,y1,x1+r,y1+r),fill=('#284456','#264149','#26434c')[r])
    pen.rounded_rectangle((x,y,x+cw,y+ch),11,fill='#2f2d29',outline='#9a8160',width=2)
    pen.rounded_rectangle((x+4,y+4,x+cw-4,y+ch-4),8,fill='#061318',outline='#66513c',width=2)
    page.paste(surf,(x+6,y+6))
    for v in (x+12,x+cw-12):
        for w in (y+12,y+ch-12):bolt(v,w)
    label(x+23,y+28,'%02d'%d['id'],27,'#dbcea8')
    bbox=pic.getchannel('A').point(lambda a: 255 if a>56 else 0).getbbox()
    assert bbox
    pic=pic.crop(bbox)
    pic.thumbnail((cw-42,ch-65),Image.Resampling.LANCZOS)
    pos=(x+(cw-pic.width)//2,y+12+(ch-65-pic.height)//2)
    a=pic.getchannel('A')
    page.paste((0,6,8),(pos[0],pos[1]+7,pos[0]+pic.width,pos[1]+7+pic.height),a.filter(ImageFilter.GaussianBlur(6)))
    page.paste(pic,pos,pic)
    title=d['name'].upper()
    rw=min(cw/2-24,20+font(31).getlength(title)/2)
    center=x+cw/2
    pen.rounded_rectangle((center-rw,y+ch-48,center+rw,y+ch-3),6,fill='#101a1e',outline='#5d5a4c',width=2)
    label(center,y+ch-27,title,31,'#fff4dc','mm',limit=2*rw-20)
for j,w in enumerate(data['waters']):
    y=Y+j*step
    band=Image.new('RGBA',(ch,62))
    ImageDraw.Draw(band).text((ch/2,31),w[0].upper(),anchor='mm',fill=('#'+w[4] if j<4 else '#96a4ff'),font=font(29))
    band=band.transpose(Image.Transpose.ROTATE_90)
    page.paste(band,(21,y),band)
    for i in range(7):
        x=X+i*cell
        crop=pets.crop((round(i*pets.width/7),round(j*pets.height/5),round((i+1)*pets.width/7),round((j+1)*pets.height/5)))
        panel(x,y,crop,data['list'][data["pool"][j][i]-1],i,j)
label(X,H-26,'REEL AURA    /    NATIVE ROBLOX MODELS',18,'#8fb2b3','lm','Bold')
label(3090,H-26,'OFFLINE RENDER    •    STUDIO LIGHTING WILL VARY',18,'#8fb2b3','rm','Bold')
page.save('FieldGuide.png')
with open('Species.csv','w',newline='') as out:
    writer=csv.writer(out)
    writer.writerow(['ID','Name','Water','Rarity','Tame Aura','Rod','Cash per minute','Sale Cash','Attack','Distinguishing feature'])
    for d in data['list']:
        w=data['waters'][d['water']-1]
        writer.writerow([d['id'],d['name'],w[0],data['tiers'][d['tier']-1],d['aura'],data['rods'][w[2]-1][0],d['rate'],d['sale'],d['attack'],d['trait']])
