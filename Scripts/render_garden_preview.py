"""Design preview of the bundled original sprites in the garden projection; not an iOS screenshot."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import math
root=Path(__file__).resolve().parents[1]
assets=root/'Luma/Assets.xcassets'
fonts='/usr/share/fonts/truetype/dejavu'
def font(sz,bold=False):
    try:return ImageFont.truetype(fonts+('/DejaVuSans-Bold.ttf' if bold else '/DejaVuSans.ttf'),sz)
    except OSError:return ImageFont.load_default()
def scene(n,learned,water,mastered,tier,night=False):
    w,h=184,154
    im=Image.new('RGBA',(w,h),'#292b49' if night else '#e7dff6');d=ImageDraw.Draw(im)
    for layer in range(3):
        colors=['#343454','#3d4561','#435368'] if night else ['#d2c8e9','#c0c9e2','#acbfd2']
        points=[(0,h)]+[(x, int((h*(.48+layer*.11)+math.sin(x/22.5+layer*2.6)*7.5+math.cos(x/12+layer)*2.5)/2)*2) for x in range(0,w+6,4)]+[(w,h)]
        d.polygon(points,fill=colors[layer])
    if not night:
        d.rectangle((137,10,151,24),fill='#fff4d4')
        for x,y in [(10,12),(65,15),(108,35)]:d.rectangle((x,y,x+17,y+2),fill='#f7f1fc');d.rectangle((x+4,y-2,x+12,y),fill='#f7f1fc')
    else:
        d.rectangle((145,10,159,24),fill='#f7e7bd');d.rectangle((150,8,160,20),fill='#292b49')
        for i in range(20):d.point(((i*29+7)%w,(i*13+2)%45),fill='#fff7dc')
    t=min((w-14)/n,(h-48)/(n*.5),29);th=t/2;origin=(w/2,(h-n*th)/2+9)
    def point(x,y):return (round(origin[0]+(x-y)*t/2),round(origin[1]+(x+y)*th/2))
    def center(slot):return point(slot%9+.5,slot//9+.5)
    a,b,c=point(0,n),point(n,n),point(n,0);drop=round(th*.54)
    d.polygon([a,b,(b[0],b[1]+drop),(a[0],a[1]+drop)],fill='#725f73');d.polygon([b,c,(c[0],c[1]+drop),(b[0],b[1]+drop)],fill='#635466')
    avail=sorted([y*9+x for y in range(n) for x in range(n) if (x+y)%2==0 or (x+y)%4==1],key=lambda a:(max(a%9,a//9),a%9+a//9,a))
    thresholds=[1,3,6,10,15,20,30,45,60,80,100,125,150,180,220,250,300,360,420,480,550,650,750,850,1000,1200,1400,1600,1800,2000,2250,2500,2800,3100,3450,3800,4200,4600,5000,5500,6000,6500,7000,7500,8000,8500,9000,9500,10000,10500]
    plants={};varieties=['lavender','daisy','sunflower','tomato','orange','olive','orchid','moonflower']
    for idx,slot in enumerate(avail[:sum(v<=learned for v in thresholds)]):
        if idx>=min(mastered,water):name='leaf' if idx<water else 'sprout'
        else:
            # Later-garden customization across unlocked plants.
            name=varieties[idx%(2 if tier==0 else 6 if tier<4 else 8)]
        plants[slot]=name
    reserved=[y*9+x for y in range(n) for x in range(n) if y*9+x not in avail]
    types=[('bench',0,3),('pond',3,51),('bridge',3,59),('lantern',3,27),('greenhouse',4,43),('fountain',5,71)]
    decor={slot:k for k,req,slot in types if tier>=req and slot in reserved}
    order=sorted([y*9+x for y in range(n) for x in range(n)],key=lambda a:a%9+a//9)
    for slot in order:
        x,y=slot%9,slot//9;p=center(slot)
        path=[point(x,y),point(x+1,y),point(x+1,y+1),point(x,y+1)]
        grass=['#8fba8c','#9bc696','#83b082'];d.polygon(path,fill=grass[(slot*7+y)%3],outline='#80a882')
        if slot in plants:
            bw=t*.34;bh=th*.36;d.polygon([(p[0],p[1]-bh),(p[0]+bw,p[1]),(p[0],p[1]+bh),(p[0]-bw,p[1])],fill='#a88279',outline='#d0a48a')
        elif slot not in avail and slot not in decor:d.rectangle((p[0]-t*.17,p[1]-1,p[0]+t*.17,p[1]+1),fill='#ded0ac')
        else:d.point((p[0]-3,p[1]),fill='#cbdba5')
    def draw_sprite(name,x,y,ww,anchor=42):
        sprite=Image.open(assets/f'garden_{name}.imageset/sprite.png').convert('RGBA');ss=sprite.resize((round(ww),max(1,round(ww*48/40))),Image.Resampling.NEAREST)
        im.alpha_composite(ss,(round(x-ww/2),round(y-ss.height*anchor/48)))
    for slot in order:
        name=plants.get(slot) or decor.get(slot)
        if name:
            x,y=center(slot);draw_sprite(name,x,y,t*(1.24 if slot in decor or name in ('orange','olive') else 1.02))
    if night:
        im.alpha_composite(Image.new('RGBA',im.size,(41,52,93,50)))
        d=ImageDraw.Draw(im)
        for i in range(12):
            x=24+(i*29)%135;y=41+(i*19)%80
            d.rectangle((x,y,x+1,y+1),fill='#ffe4a1')
    if tier>=1:draw_sprite('butterfly',50,76,20,30);draw_sprite('butterfly',133,89,18,30)
    if tier>=2 and not night:draw_sprite('bird',45,28,25,30)
    return im.convert('RGB').resize((552,462),Image.Resampling.NEAREST)
canvas=Image.new('RGB',(1768,630),'#faf8ff');d=ImageDraw.Draw(canvas)
d.text((28,18),"luma.  /  Mi jardín",font=font(32,True),fill='#6f46b8')
d.text((30,60),"Original pixel-art garden · three progression examples",font=font(18),fill='#675b7a')
for i,(n,learned,water,master,tier,night,label,detail) in enumerate([(4,6,1,0,0,False,'Little beginnings','New words become seedlings'),(7,550,55,12,3,False,'Water garden','Review, mastery and new discoveries'),(9,10518,100,100,5,True,'Moon sanctuary','Rare plants and a permanent collection')]):
    x=28+i*580;canvas.paste(scene(n,learned,water,master,tier,night),(x,98))
    d.text((x,572),label,font=font(22,True),fill='#3f3257');d.text((x,600),detail,font=font(16),fill='#675b7a')
canvas.save(root/'Garden-Preview.png')
