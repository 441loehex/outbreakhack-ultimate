"""Generate 1:1 inspection sheets from the exact game textures."""
from press import *
from math import ceil
folder=PROOF/'assets'
data=json.loads((folder/'catalog.json').read_text())
font=ImageFont.truetype(FONT,14)
def read(k): return Image.open(OUT/(k+'.png')).convert('RGBA')
def sheet(name,items,cols):
    width=max(160,max(i.width for k,i in items)+16)
    height=max(i.height for k,i in items)+40
    base=Image.new('RGB',(width*cols,height*ceil(len(items)/cols)),'#19282f')
    draw=ImageDraw.Draw(base)
    for n,(label,im) in enumerate(items):
        x,y=(n%cols)*width,(n//cols)*height
        draw.text((x+8,y+5),label+'  ·  1x',fill='#f9cd86',font=font)
        base.paste(im,(x+(width-im.width)//2,y+26),im)
    base.save(folder/(name+'.png'))
for name,types,num in [('plants',['tree','root'],3),('vehicles',['car'],3),('hardware',['kit'],8),('objects',['door','crate','shadow'],3),('rooms',['room','section'],2),('roads',['lot'],1)]:
    sheet(name,[(k,read(k)) for k in data if k.startswith(tuple(types))],num)
houses=[]
for i,title in enumerate(['House','Motor Inn','Clinic','Market','Fire Station','Pharmacy','Apartments','Fuel Stop','Depot','Diner','Library','Cabin']):
    s=Image.new('RGBA',(1008,1080))
    for part in ('house','porch','roof'):
        key=part+str(i)
        s.alpha_composite(read(key),tuple(data[key]['offset']))
    houses.append((title,s.crop(s.getbbox())))
    if i%4==3:
        sheet('block'+str(i//4),houses,2)
        houses=[]
for kind in ['human','sick']:
    tiles=[]
    for i in range(6):
        im=read(kind+str(i))
        for d in range(8):
            tiles.append((kind+str(i)+' '+str(d),im.crop((120*d,1200,120*d+120,1350))))
    sheet(kind,tiles,8)
    im=read(kind+'0')
    sheet(kind+'-motion',[(str(f),im.crop((0,f*150,960,(f+1)*150))) for f in range(14)],2)
