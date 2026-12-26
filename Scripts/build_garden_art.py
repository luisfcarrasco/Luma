"""Original hand-authored pixel sprites for Luma. No external game assets."""
from PIL import Image, ImageDraw
from pathlib import Path
import random,json,math
ROOT=Path(__file__).resolve().parents[1]/"Luma"/"Assets.xcassets"
rng=random.Random(871)
W,H=40,48
PALETTE={'shadow':'#33464b','stem':'#336b57','dark':'#24554d','green':'#4e9062','light':'#82bf78','mint':'#c1dc8a','gold':'#f5ca75','purple':'#9464be','pink':'#e8a9d4','cream':'#fff4d0','soil':'#9b695f'}
def sprite(name,fn,size=(W,H)):
    im=Image.new('RGBA',size); d=ImageDraw.Draw(im); fn(d)
    out=ROOT/('garden_'+name+'.imageset');out.mkdir(exist_ok=True)
    im.save(out/'sprite.png')
    (out/'Contents.json').write_text(json.dumps({'images':[{'filename':'sprite.png','idiom':'universal'}],'info':{'author':'xcode','version':1}},indent=2))
    return im
def rect(d,x,y,w,h,color):d.rectangle((x,y,x+w-1,y+h-1),fill=color)
def poly(d,p,c):d.polygon(p,fill=c)
def shadow(d,x=20,y=42,r=11):d.ellipse((x-r,y-3,x+r,y+3),fill='#536d59')
def leaf(d,x,y,direction=1,c='#82bf78'):
    poly(d,[(x,y),(x+direction*4,y-5),(x+direction*10,y-6),(x+direction*8,y),(x+direction*3,y+2)],c)
    d.line((x,y,x+direction*7,y-4),fill='#477d60',width=1)
def stem(d,x,y,top,branch=True):
    rect(d,x-1,top,3,y-top,'#346450');rect(d,x,top,1,y-top,'#75ad70')
    if branch:
        leaf(d,x,y-5,-1);leaf(d,x,y-12,1)
def flower(d,x,y,c,light,center='#f7ca72',r=4):
    poly(d,[(x-r-2,y-2),(x-r,y-5),(x-1,y-5),(x,y-7),(x+3,y-5),(x+r+2,y-2),(x+r+2,y+2),(x+2,y+5),(x-3,y+5),(x-r-2,y+2)],c)
    rect(d,x-3,y-4,3,2,light);rect(d,x-1,y-1,3,3,center);rect(d,x,y-2,2,1,'#fff2bb')
def sprout(d):
    shadow(d,r=6);stem(d,20,42,34,False)
    leaf(d,19,36,-1,'#70ab75');leaf(d,21,34,1,'#a8d07c')
def growing(d):
    shadow(d,r=9);stem(d,20,42,20);leaf(d,20,28,-1);leaf(d,20,23,1,'#a5ce7b')
def lavender(d):
    shadow(d,r=12)
    for x,t in [(12,24),(17,15),(22,18),(27,23),(31,29)]:
        stem(d,x,42,t,False);leaf(d,x,36,1 if x%2 else -1,'#78a884')
        for yy in range(t,t+10,3):
            rect(d,x-3,yy,6,3,'#805baf');rect(d,x-2,yy-1,3,2,'#c8a3e9')
        rect(d,x-1,t-3,2,3,'#ead0f1')
def daisy(d):
    shadow(d,r=12)
    for x,t in [(11,23),(21,16),(29,25)]:
        stem(d,x,42,t);flower(d,x,t,'#eadfc4','#ffffff',r=3)
def sunflower(d):
    shadow(d,r=11);stem(d,20,42,15);leaf(d,20,33,-1);leaf(d,20,24,1)
    flower(d,20,14,'#f3bd4e','#ffefa0','#875a4b',r=7);rect(d,18,12,4,4,'#a97743')
def tomato(d):
    shadow(d,r=13);stem(d,20,42,18)
    for x,y in [(9,26),(16,17),(27,23),(29,34),(14,35)]:
        leaf(d,20,y,-1 if x<20 else 1,'#6ea66c')
        d.ellipse((x-4,y-3,x+4,y+4),fill='#bb625b');rect(d,x-2,y-2,4,3,'#f18a72');rect(d,x-2,y-4,4,2,'#3e7b55')
def tree(d,olive=False):
    shadow(d,r=15);poly(d,[(17,42),(24,42),(22,19),(18,15),(17,27)],'#81594f')
    rect(d,18,25,2,14,'#b08266')
    colors=('#4b796b','#7fa18a','#b2bf99') if olive else ('#3a725f','#6ca467','#a7ca75')
    blob=[(20,3),(25,3),(25,5),(30,5),(30,8),(34,8),(34,15),(37,15),(37,23),(33,23),(33,28),(27,28),(27,32),(12,32),(12,28),(6,28),(6,23),(3,23),(3,13),(7,13),(7,8),(13,8),(13,4)]
    poly(d,blob,colors[0]);poly(d,[(8,12),(13,8),(19,6),(26,6),(31,11),(33,18),(29,22),(20,25),(10,23),(7,19)],colors[1]);poly(d,[(10,11),(16,8),(22,9),(24,12),(18,15),(12,16)],colors[2])
    for x,y in [(11,19),(24,12),(28,23),(17,25),(30,15)]:
        rect(d,x,y,3,3,'#c69c67' if olive else '#f1a563')
        rect(d,x,y,1,1,'#ffe3a1')
def orchid(d):
    shadow(d,r=11);stem(d,20,42,14);leaf(d,20,35,-1,'#4b947b');leaf(d,20,33,1,'#8dbb81')
    for x,y in [(12,20),(25,14),(28,25)]:flower(d,x,y,'#b56cb3','#f6bbe7','#fbf2ad',r=5)
def moon(d):
    shadow(d,r=12)
    for x,y in [(13,24),(23,14),(29,27)]:
        stem(d,x,42,y)
        flower(d,x,y,'#c3b6f3','#fff5fe','#78ded5',r=4)
        rect(d,x-6,y-8,1,2,'#e6f6ff')
def pond(d):
    poly(d,[(20,24),(36,31),(36,38),(20,45),(4,38),(4,31)],'#7a8a7e')
    poly(d,[(20,26),(33,32),(33,37),(20,42),(7,37),(7,32)],'#366c83')
    poly(d,[(20,28),(30,33),(30,36),(20,39),(10,35),(12,32)],'#72b5c5')
    rect(d,12,33,8,1,'#c4e8dd');rect(d,22,37,7,1,'#bbebd4')
    d.ellipse((22,29,29,33),fill='#4d996b');rect(d,25,29,3,2,'#eab5ce')
def bench(d):
    shadow(d,r=12);rect(d,8,31,24,4,'#8a6c60');rect(d,9,25,22,5,'#c6a382');rect(d,10,24,20,2,'#ead0a1')
    for x in (10,28):rect(d,x,28,2,13,'#79645b')
    rect(d,8,34,24,3,'#e0b28c')
def lantern(d):
    shadow(d,r=5);rect(d,19,17,3,25,'#7a665c');rect(d,15,14,11,10,'#9c7a6e');rect(d,17,15,7,7,'#fbe0a3');rect(d,14,12,13,3,'#6c596a');rect(d,18,10,5,2,'#6c596a')
def bridge(d):
    shadow(d,r=14);poly(d,[(5,36),(12,27),(27,27),(35,36),(35,40),(5,40)],'#8c7868')
    for x in range(8,33,4):rect(d,x,32 if 13<x<28 else 35,3,4,'#d5bc9b')
    for x in (7,14,25,32):rect(d,x,24 if 10<x<30 else 28,2,9,'#806a61')
    d.line((7,28,14,23,25,23,33,28),fill='#d7b58f',width=2)
def greenhouse(d):
    shadow(d,r=17);poly(d,[(6,23),(20,12),(35,23),(35,40),(20,47),(6,40)],'#718b87')
    poly(d,[(6,23),(20,14),(20,42),(6,36)],'#a4ccc1');poly(d,[(20,14),(35,23),(35,38),(20,45)],'#7cafb0')
    poly(d,[(3,23),(20,4),(38,23),(20,16)],'#d4e7d5')
    for p in [(6,23,6,39),(13,28,13,43),(20,16,20,45),(28,29,28,41),(35,23,35,39),(3,23,20,4),(20,4,38,23),(6,23,20,30),(20,30,35,23)]:
        d.line(p,fill='#597b7e',width=2)
    rect(d,24,31,5,10,'#5d827c');rect(d,25,33,3,6,'#e3d5a3')
def fountain(d):
    shadow(d,r=16);d.ellipse((4,33,36,44),fill='#796b91');d.ellipse((6,30,34,40),fill='#c9b8cc');d.ellipse((9,32,31,38),fill='#77bdc7')
    rect(d,18,16,4,18,'#ded3cc');d.ellipse((12,17,28,24),fill='#a692c0');rect(d,20,11,1,7,'#a7f0e4')
    for x,y in [(15,13),(24,13),(11,20),(29,20),(17,26),(23,26)]:rect(d,x,y,1,4,'#d8fbef')
def butterfly(d):
    poly(d,[(20,22),(14,16),(10,17),(10,23),(15,25),(20,24),(25,25),(30,23),(30,17),(26,16)],'#ac79ce')
    rect(d,12,18,4,3,'#e7bdea');rect(d,25,18,4,3,'#f1c4dc');rect(d,20,21,1,5,'#57425b')
def bird(d):
    poly(d,[(12,25),(18,19),(23,21),(26,15),(29,18),(29,23),(33,25),(29,27),(22,28),(17,31),(12,28)],'#879abb')
    rect(d,25,20,2,2,'#3b425f');rect(d,29,23,4,1,'#e5bf79');rect(d,17,24,7,3,'#c0c9e0')
for name,fn in [('sprout',sprout),('leaf',growing),('lavender',lavender),('daisy',daisy),('sunflower',sunflower),('tomato',tomato),('orange',tree),('olive',lambda d:tree(d,True)),('orchid',orchid),('moonflower',moon),('pond',pond),('bench',bench),('lantern',lantern),('bridge',bridge),('greenhouse',greenhouse),('fountain',fountain),('butterfly',butterfly),('bird',bird)]:sprite(name,fn)
print('18 original pixel sprites generated')
