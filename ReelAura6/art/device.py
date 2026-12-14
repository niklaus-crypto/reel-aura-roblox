"""Inspect the actual Luau UI layout with substitute fonts and Blender specimen preview."""
from PIL import Image, ImageDraw, ImageFont
import numpy as np,json,math
from functools import lru_cache
S=3
def rgb(v): return tuple(round(255*a) for a in v)
@lru_cache(None)
def font(n,marks):
    return ImageFont.truetype('/usr/share/fonts/truetype/'+('dejavu/DejaVuSans-Bold.ttf' if marks else 'open-sans/OpenSans-Bold.ttf'),n)
def paint(im,obj):
    x,y,w,h=[round(obj[k]*S) for k in ('x','y','w','h')]
    radius=S*obj['radius']
    if not w or not h: return
    if obj['a']>0:
        mask=Image.new('L',(w,h))
        ImageDraw.Draw(mask).rounded_rectangle((0,0,w-1,h-1),radius,fill=round(obj['a']*255))
        base=rgb(obj['bg'])
        if 'gradient' in obj:
            a,b,angle=obj['gradient'];angle*=math.pi/180
            u=np.linspace(0,1,w)[None,:]*math.cos(angle)+np.linspace(0,1,h)[:,None]*math.sin(angle)
            u/=u.max()
            arr=np.uint8(np.array(base)*(a*(1-u[:,:,None])+b*u[:,:,None]))
            img=Image.fromarray(arr)
        else:img=Image.new('RGB',(w,h),base)
        im.paste(img,(x,y),mask)
    draw=ImageDraw.Draw(im)
    if 'stroke' in obj:draw.rounded_rectangle((x,y,x+w-1,y+h-1),radius,outline=rgb(obj['stroke']),width=S)
    if obj.get('text'):
        t=obj['text'];n=int(obj['font']*S*.93)
        special=t in ('−','•••','♥','▷','↑','↓','‹','›')
        f=font(n,special)
        while f.getlength(t)>w and n>14:n-=1;f=font(n,special)
        draw.text((x if obj['left'] else x+w/2,y+h/2-1),t,font=f,fill=rgb(obj['color']),anchor='lm' if obj['left'] else 'mm')
    if obj.get('replay'):
        pic=Image.open('/tmp/grid2.png').convert('RGBA').crop((2400,698,2880,1047))
        pic=pic.crop(pic.getchannel('A').getbbox())
        pic=pic.resize((round(pic.width*h/pic.height*.8),round(h*.8)),Image.Resampling.LANCZOS)
        im.paste(pic,(x+(w-pic.width)//2,y+(h-pic.height)//2),pic)
    for v in obj['children']:paint(im,v)
canvas=Image.new('RGB',(790*S,668*S),'#131e30')
for i,name in enumerate(['Home','TideFeed']):
    im=Image.new('RGBA',(344*S,612*S))
    paint(im,json.load(open('/tmp/'+name+'.json')))
    canvas.paste(im,((34+378*i)*S,28*S),im)
canvas.resize((1580,1336),Image.Resampling.LANCZOS).save('Previews/Phone.png')
