"""Lay out the gallery render, with names and economy values from Atlas."""
from PIL import Image,ImageDraw,ImageFont
import json
data=json.load(open('/tmp/atlas.json'))
pets=Image.open('/tmp/grid2.png').convert('RGBA')
page=Image.new('RGB',(2000,1770),'#08182d')
pen=ImageDraw.Draw(page)
def label(x,y,title,size,ink='#ecf8ff',anchor='lm',bold=True):
    font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans'+('-Bold' if bold else '')+'.ttf',size)
    pen.text((x,y),title,fill=ink,font=font,anchor=anchor)
for i,h in enumerate([23,35,54,38,27]):
    x=59+i*14
    pen.rounded_rectangle((x,68-h//2,x+8,68+h//2),4,fill='#5af5d0')
label(150,68,'REEL AURA',48)
label(1945,66,'HARBOUR FIELD GUIDE     /     25 CATCHES',25,'#93b7d1','rm')
for i,t in enumerate(data['tiers']):
    x=60+380*i
    col='#'+data['colors'][i]
    pen.rounded_rectangle((x,138,x+362,144),3,fill=col)
    label(x+181,180,t.upper(),23,col,'mm')
for j,w in enumerate(data['waters']):
    y=208+301*j
    label(61,y+20,'%02d   /   %s'%(j+1,w[0].upper()),20,'#65e5d3')
    label(1940,y+20,'%s Aura    •    %s rod'%(w[1],data['rods'][w[2]-1][0]),19,'#93b7d1','rm',False)
    for i in range(5):
        x=60+380*i
        d=data['list'][5*j+i]
        pen.rounded_rectangle((x,y+42,x+362,y+281),22,fill='#122e4b')
        pic=pets.crop((400*i,291*j,400*i+400,291*j+291))
        pic.thumbnail((267,194),Image.Resampling.LANCZOS)
        page.paste(pic,(x+181-pic.width//2,y+36),pic)
        label(x+181,y+225,d['name'],23,anchor='mm')
        label(x+181,y+257,'$%s/min    •    $%s sale'%(d['rate'],d['sale']),18,'#b6d1e8','mm',False)
label(60,1735,'Native Roblox model geometry  /  Offline Blender render',18,'#84a3bd',bold=False)
page.save('FieldGuide.png')
