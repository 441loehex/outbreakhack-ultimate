"""Bake projected artwork to lit RGB and a one-byte glyph address per cell."""
from PIL import Image, ImageDraw, ImageFont, ImageColor
from pathlib import Path
import numpy as np
from random import Random
from math import sin, cos, pi, sqrt
import sys
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'assets/visual'
FONT='/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf'
letters=' '+''.join(chr(i) for i in range(33,127))
font=ImageFont.truetype(FONT,17)
atlas=Image.new('L',(16*12,6*18))
for i,c in enumerate(letters):
    ImageDraw.Draw(atlas).text((i%16*12+1,i//16*18-2),c,255,font=font)
glyph=np.array(atlas).reshape(6,18,16,12).transpose(0,2,1,3).reshape(-1,18,12)[:95]/255
coverage=glyph.mean((1,2))
shape=glyph.reshape(-1,3,6,2,6).mean((2,4)).reshape(-1,6)
assert coverage[0]==0 and min(coverage[1:])>0
shape=(shape-coverage[:,None])/(shape.std(1)[:,None]+.025)
families=[".,:;=+~xX#%&","'.,:;vYyrxVW*","_,:;/\\iI7T#M","-_=:/\\+xAH#","':;^/\\|()jW@","-+:~*oO%8&#"]
ramps=np.array([np.array(sorted([letters.index(c) for c in f],key=coverage.item))[np.linspace(0,len(f)-1,32).astype(int)] for f in families])
# A six-bit spatial hash indexes contrast-normalized shapes.
vectors=((np.arange(64)[:,None]>>np.arange(6))&1)*2.-1
edge=np.array([letters.index(c) for c in r".,:;/\|()_-+=<>^viYL7J#%"])
lut=edge[np.argmax(vectors@shape[edge].T,axis=1)]
assert lut[1+4+16]!=lut[2+8+32]
def rgb(c,k=1):
    if isinstance(c,str): c=ImageColor.getrgb('#'+c)
    return tuple(min(255,max(0,int(t*k))) for t in c[:3])

class Sheet:
    def __init__(self,width,height,origin,seed=12,cell=(6,9)):
        self.im=Image.new('RGBA',(width,height))
        self.pen=ImageDraw.Draw(self.im)
        self.o=origin
        self.r=Random(seed)
        self.cell=cell
    def xy(self,x,y,z=0):
        return round(self.o[0]+x*52-y*40),round(self.o[1]+x*26+y*34-z*50)
    def face(self,points,c,m=0):
        self.pen.polygon([self.xy(*p) for p in points],rgb(c)+(m+1,))
    def line(self,a,b,c,width=2,m=2):
        self.pen.line([self.xy(*a),self.xy(*b)],rgb(c)+(m+1,),width)
    def dot(self,p,x,y,c,m=1):
        a,b=self.xy(*p)
        self.pen.ellipse((a-x,b-y,a+x,b+y),rgb(c)+(m+1,))
    def slab(self,x,y,z,u,v,c,m=0):
        self.face([(x,y,z),(x+u,y,z),(x+u,y+v,z),(x,y+v,z)],c,m)
    def block(self,x,y,z,u,v,h,c,m=3):
        self.face([(x+u,y,z),(x+u,y+v,z),(x+u,y+v,z+h),(x+u,y,z+h)],rgb(c,.55),m)
        self.face([(x,y+v,z),(x+u,y+v,z),(x+u,y+v,z+h),(x,y+v,z+h)],rgb(c,.81),m)
        self.slab(x,y,z+h,u,v,c,m)
    def encode(self,art=True):
        u,v=self.cell
        w,h=self.im.size
        raw=np.asarray(self.im).reshape(h//v,v,w//u,u,4).transpose(0,2,1,3,4)
        mat=raw[:,:,:,:,3]
        mask=mat>0
        count=mask.sum((2,3))
        color=raw[:,:,:,:,:3].sum((2,3))/np.maximum(count[:,:,None],1)
        light=(raw[:,:,:,:,0]*.25+raw[:,:,:,:,1]*.6+raw[:,:,:,:,2]*.15)
        q=light.reshape(h//v,w//u,3,v//3,2,u//2).mean((3,5)).reshape(h//v,w//u,6)
        mean=q.mean(2)
        code=((q>mean[:,:,None])*(1<<np.arange(6))).sum(2)
        material=mat[:,:,v//2,u//2].clip(1)-1
        ramp=np.clip((mean*.087+np.random.default_rng(42).normal(1,5.1,mean.shape)).astype(int),0,31)
        selected=ramps[material,ramp]
        ids=np.where(q.std(2)>17,lut[code],selected)
        if art:
            # Favor hand-directed material families on inner contours.
            ids=np.where((count>u*v*.85)&(material>0)&(q.std(2)<34),selected,ids)
        index=np.where(count>=u*v*.24,ids+1,0)
        return Image.fromarray(np.dstack((color.clip(0,255),index)).astype('uint8'))
    def save(self,name):
        self.encode().save(OUT/(name+'.png'))
        if '--compare' in sys.argv:
            self.encode(False).save(OUT/('shape_'+name+'.png'))

def ground(n):
    s=Sheet(1488,972,(648,6),n)
    r=s.r
    s.slab(0,0,0,16,16,'475253')
    for _ in range(1100):
        x,y=r.uniform(.05,15.9),r.uniform(.05,15.9)
        s.dot((x,y),r.randrange(1,7),r.randrange(1,4),r.choice(['343f42','58615e','606660']),0)
    for i in range(2,15,3):
        s.slab(i,.08,0,1.65,.062,'d5b56d')
        s.slab(.08,i,0,.062,1.65,'d5b56d')
    for i in range(8):
        s.slab(1.85,14.67+i*.32,0,.71,.18,'abae9c')
    for i in range(24):
        x,y=r.uniform(.7,15),r.uniform(.7,15)
        for j in range(6):
            a,b=x+r.uniform(-.17,.17),y+r.uniform(-.1,.15)
            s.line((x,y),(a,b),'283339',r.randrange(1,4))
            x,y=a,b
    s.slab(1.7,1.7,0,12.6,12.6,'26393b')
    s.slab(1.78,1.78,0,12.44,12.37,'b5b39a')
    for i in range(10):
        for j in range(10):
            if min(i,j)<1 or max(i,j)>8:
                s.slab(1.86+i*1.23,1.86+j*1.22,0,1.19,1.18,rgb('979783',r.uniform(.91,1.1)),3)
    s.slab(2.6,2.6,0,10.8,10.75,'656f42',1)
    for _ in range(370):
        x,y=r.uniform(2.65,13.3),r.uniform(2.65,13.3)
        s.dot((x,y),r.randrange(2,16),r.randrange(2,9),r.choice(['475b3a','758549','a99e51','3b523c']),1)
    for i in range(6):
        s.slab(6.76,11.67+i*.39,0,1.57,.35,rgb('b29e7b',r.uniform(.84,1.15)))
    s.face([(3,3),(13,3),(14.6,5),(14.5,12.9),(5,13),(3,12)],'344446',1)
    for _ in range(120):
        x=r.uniform(2.7,13.4)
        y=r.choice([r.uniform(2.4,3.2),r.uniform(12.1,13.45)])
        if abs(x-7.5)<.92: continue
        for j in range(6):
            s.line((x,y),(x+r.uniform(-.14,.14),y,r.random()*.38),r.choice(['acb65c','596637','384e36','e3b467']),3,1)
    s.save('lot'+str(n))

def window(s,x,y,side=False,h=1.36,width=1.52):
    def panel(a,z,u,v,d,c):
        if side: s.block(x+d,y+a,z,.06,u,v,c,5)
        else: s.block(x+a,y+d,z,u,.06,v,c,5)
    panel(-.1,.72,width+.2,h+.2,0,'2b3436')
    panel(0,.82,width,h,.05,'bac0a6')
    for i in range(2):
        for j in range(2):
            panel(.08+i*width*.47,.88+j*h*.46,width*.41,h*.42,.105,'385761' if j else '25373e')
            panel(.08+i*width*.47,1.03+j*h*.46,width*.4,.09,.16,'85a7a5')
    panel(-.15,.67,width+.3,.1,.18,'d1be93')

def outside(n):
    s=Sheet(1008,1080,(408,324),n)
    colors=['cbb892','cb7554','c8d8c9','b39462','9e5746','86ada4','9b846c','b6ada3','74807b','b96348','aa815c','95734d']
    wall=colors[n]
    roof=['4d6061','70473b','657779','525955','613e37','36595b'][n%6]
    s.block(3,3,0,10,9,3.1,wall)
    for i in range(15):
        z=.14+i*.2
        s.line((3,12,z),(13,12,z),rgb(wall,.58),2)
        s.line((13,3,z),(13,12,z),rgb(wall,.38),2)
        if n in [3,4,6,10]:
            for j in range(10):
                x=3+j+(i%2)*.5
                s.line((x,12,z),(x,12,z+.19),'6c503e',2)
    for x in [3,12.75]: s.block(x,12,0,.24,.1,3,'ead9ac')
    for x in [4.1,9.3]: window(s,x,12,width=2.1 if n in [2,3,5,9] else 1.65)
    for y in [4.1,6.8,9.4]: window(s,13,y,True)
    s.block(6.82,12,0,1.36,.1,2.46,'efdfb7')
    s.block(7,12.1,0,1,.04,2.27,'121f24')
    for i in range(3): s.block(6.1+i*.12,12+i*.31,0,2.9-i*.24,.34,.29-.08*i,'ac9674')
    for x in [6.15,8.68]:
        s.block(x,12.92,0,.18,.18,2.55,'e4d6aa')
        s.block(x-.06,12.86,0,.3,.3,.65,wall)
    if n in [0,1,6,10,11]:
        for y,z in [(2.6,3.1),(12.48,3.1)]:
            s.face([(2.56,y,z),(13.48,y,z),(13.48,7.5,5.25),(2.56,7.5,5.25)],roof,2)
        s.face([(13,3,3),(13,12,3),(13,7.5,5.17)],rgb(wall,.64),3)
        for j in range(17):
            t=j/17
            y,z=7.5+4.98*t,5.25-2.15*t
            s.line((2.56,y,z),(13.48,y,z),rgb(roof,.42),4)
            s.line((2.56,y+.06,z-.03),(13.48,y+.06,z-.03),rgb(roof,1.55),2)
            for k in range(20):
                x=2.56+(k+j%2*.5)*.54
                kshade=s.r.uniform(.77,1.36)
                s.face([(x,y+.07,z),(x+.52,y+.07,z),(x+.52,y+.26,z-.11),(x,y+.26,z-.11)],rgb(roof,kshade),2)
                s.line((x,y,z),(x,y+.27,z-.12),rgb(roof,.48),3)
        for y in [2.6,12.48]: s.line((13.47,y,3.1),(13.47,7.5,5.25),'c9bc95',9)
        s.line((2.56,7.5,5.25),(13.48,7.5,5.25),'afa684',8)
        s.block(9.8,8,4.7,.78,.74,1.39,'a65d42')
        s.block(9.69,7.91,6,.99,.96,.2,'dcbd8d')
    else:
        s.block(2.88,2.9,3,10.27,9.27,.35,roof)
        s.slab(3.2,3.2,3.36,9.6,8.65,'566164',2)
        for i in range(3):
            s.block(5+i*1.3,5,3.4,1.1,1.3,.52,'98a39c')
            s.dot((5.5+i*1.3,5.6,3.93),19,11,'29393b',3)
        s.block(3,12.12,2.69,10,.15,.65,wall)
        if n in [2,5]:
            s.block(7.32,12.4,2.77,.32,.1,1.22,'e06943')
            s.block(6.89,12.4,3.2,1.18,.1,.32,'e06943')
    s.line((2.6,12.45,3.1),(13.45,12.45,3.1),'c7bc9a',7)
    s.line((12.83,12.2,3.1),(12.83,12.2,0),'535550',6)
    for i in range(12):
        x=5.8+i*.28
        s.face([(x,12,2.92),(x+.28,12,2.92),(x+.28,13.4,2.53),(x,13.4,2.53)],('deac6c' if i%2 else 'b44f36') if n in [1,3,9] else roof,2)
    if n==7:
        for x in (4.0,11.0):
            s.block(x,13,0,.32,.32,2.77,'d4c698')
            s.block(x-.2,12.85,0,.65,.49,1.38,'ae4a37')
            s.block(x-.1,13.33,.75,.49,.08,.54,'1e353c')
        s.block(3,12,2.66,10,1.68,.37,'c0b780')
    if n==9:
        for j in range(3): s.line((3,12.4,3+j*.16),(13,12.4,3+j*.16),'ffd18a',5)
    s.save('house'+str(n))

def room(n):
    s=Sheet(1008,1080,(408,324),n)
    clinical=n==2
    wood='bc9667' if n==0 else ('93ada5' if clinical else 'ac825a')
    s.slab(3,3,0,10,9,'272f31')
    for j in range(23):
        y=3.87+j*.315
        for i in range(5):
            x=3.66+i*1.72
            s.slab(x,y,0,1.695,.296,rgb(wood,s.r.uniform(.78,1.14)),2)
    s.block(3,3,0,10,.94,2.88,'a7bdb5' if clinical else 'd7c395')
    s.block(3,3,0,.94,9,2.88,'b3bfa8' if clinical else 'bcb991')
    for z in [.13,1.03,2.68]:
        s.line((3.94,3.94,z),(13,3.94,z),'614438',7)
        s.line((3.94,3.94,z),(3.94,12,z),'463d32',7)
    for x in [5,8,10.6]: window(s,x,4,width=1.36)
    for y in [5.4,8.5]: window(s,4,y,True)
    # A low kitchen run, sink and upper shelving along the rear wall.
    for i in range(5):
        x=6.9+i
        s.block(x,4,0,.97,.64,.92,'94a9a0' if clinical else '966644')
        s.block(x+.08,4.65,.12,.8,.05,.62,'6d877f' if clinical else '684531')
        s.line((x+.38,4.73,.65),(x+.65,4.73,.65),'ecdaac',4)
    s.block(6.88,4,.93,5.1,.77,.1,'e1cfa6')
    s.slab(8.7,4.1,1.04,1.1,.51,'45606a')
    for x in [7.3,7.63,10.6,11.21]:
        s.block(x,4.14,1.03,.22,.21,s.r.uniform(.18,.48),s.r.choice(['7e9963','ba6748','efbd6e']))
    # Rugs and furniture contact shadows.
    if not clinical:
        for i,c in enumerate(['4a3e34','a85b3f','e3ac6a','874332','994c37','764333']):
            s.slab(5.96+i*.089,7.28+i*.089,0,3.98-i*.178,2.9-i*.178,c,4)
        for i in range(4):
            for j in range(2):
                x,y=6.86+i*.73,8.24+j*.88
                s.face([(x-.32,y),(x,y+.39),(x+.32,y),(x,y-.39)],'c88e58',4)
                s.dot((x,y),6,4,'5e4d44')
    s.slab(9,6,0,3.1,1.47,'58483a')
    s.block(9,6,0,3,1,1.36,'976b49')
    for j in range(3):
        s.block(9.03,7,.14+j*.4,2.94,.04,.32,'332c28')
        for i in range(12):
            if s.r.random()<.25: continue
            s.block(9.11+i*.23,7.04,.15+j*.4,.15,.07,s.r.uniform(.15,.31),s.r.choice(['c39458','939e79','ded1a6','9d5a39']))
    s.block(9,6,1.36,3,1,.08,'d9b786')
    # Bed with an inset quilt, folded sheet, pillow, night stand and shade.
    s.slab(10.06,8.06,0,2.1,2.94,'514235')
    s.block(10.16,8,0,1.64,2.64,.42,'795841')
    s.block(10.18,8,.42,1.58,2.54,.27,'e1d4ab')
    s.block(10.18,8.72,.69,1.58,1.83,.08,'79a8a4' if not clinical else 'ccdacc',4)
    for i in range(6):
        s.line((10.18+i*.28,8.77,.8),(10.18+i*.28,10.52,.8),'548182',3)
    s.block(10.47,8.12,.7,1,.43,.14,'fff2c6',4)
    s.block(11.13,7.28,0,.63,.61,.8,'b38358')
    s.line((11.44,7.56,.8),(11.44,7.56,1.55),'553430',5)
    s.dot((11.44,7.56,1.53),14,13,'ffdc8c',5)
    if clinical:
        s.block(4,4,0,1.62,.75,2.42,'99c3bb')
        s.block(4.65,4.76,1,.25,.08,1.12,'f36744')
        s.block(4.25,4.76,1.43,1.07,.08,.28,'f36744')
    else:
        s.block(4.07,4.64,0,1.14,2.74,.38,'485f55')
        s.block(4,4.64,.34,.36,2.74,.74,'769181')
        for j in range(3):
            s.block(4.4,4.75+j*.82,.38,.84,.77,.25,'91a187',4)
        for y in [4.57,7.15]: s.block(4.1,y,.34,1.1,.32,.49,'698579')
    for x,u in [(3,4),(8,5)]:
        s.block(x,11.15,0,u,.85,.39,'caa574')
    s.block(12,4,0,1,7.28,.39,'a4805a')
    s.slab(7,11,0,1,1,'e0b56d')
    s.save('room'+str(n))

def props():
    for i in range(2):
        s=Sheet(144,72,(72,36))
        s.dot((.1,.04),35,13,'121f24',1)
        s.dot((.32,.2),27,9,'202727',2)
        s.save('shadow'+str(i))
    s=Sheet(72,90,(36,45))
    s.pen.line((17,72,48,17),(200,207,192,4),7)
    s.save('tool0')
    for i in range(3):
        s=Sheet(192,225,(96,171))
        if i==0:
            s.block(-.49,-.09,0,.98,.18,2.2,'c58143')
            for z in [.24,1.19]:
                s.block(-.35,.09,z,.7,.04,.76,'905232')
            s.dot((.34,.16,1.1),5,5,'ffe89b',5)
        elif i==1:
            s.block(-.51,-.08,0,.12,1,2.2,'b87239')
        else:
            for j in range(3):
                s.line((-.79,.18,.42+j*.56),(.79,.18,.68+j*.46),'efc37a',12)
        s.save('door'+str(i))
    for i in range(2):
        s=Sheet(144,144,(72,90))
        s.dot((0,0),45,19,'513b2c')
        s.block(-.5,-.4,0,1,.8,.61,'c57831')
        s.slab(-.44,-.36,.62,.88,.72,'221f20')
        s.block(-.5,-.4,.62,1,.1,.69 if not i else .14,'f7b348')
        if i: s.block(-.5,-.4,.62,1,.81,.14,'efaa48')
        for x in [-.35,.27]:
            s.block(x,.39,0,.085,.05,.7,'503127')
        s.block(-.08,.43,.4,.18,.05,.22,'fff2ba')
        s.save('crate'+str(i))
    for i in range(3):
        s=Sheet(378,315,(183,189),i)
        car=['be5737','6c9596','bbad82'][i]
        s.dot((0,0),133,58,'273339')
        for x in [-1.34,1.3]:
            for y in [-.87,.87]:
                s.dot((x,y,.39),22,24,'1a232a',5)
                s.dot((x,y,.39),12,14,'838b80',5)
        s.block(-2,-.89,.44,4,1.78,.65,car)
        s.block(-1.06,-.72,1.08,1.85,1.44,.68,'273942',5)
        s.face([(.78,-.71,1.76),(.78,.71,1.76),(1.32,.82,1.09),(1.32,-.82,1.09)],'77a1a7',5)
        for x in [-.96,-.13,.77]: s.line((x,.73,1.06),(x,.73,1.76),car,6)
        s.block(-1.11,-.74,1.74,1.94,1.48,.08,car)
        for y in [-.79,.49]: s.block(2,y,.8,.07,.29,.2,'ffe0a2')
        s.block(2,-.86,.51,.08,1.72,.12,'b4b6a0')
        s.save('car'+str(i))
    for i in range(4):
        s=Sheet(420,477,(210,405),i)
        r=s.r
        for j in range(18):
            s.dot((r.uniform(-.33,1.14),r.uniform(-.4,.57)),r.randint(26,60),r.randint(13,30),r.choice(['354336','374538','404d3b']),1)
        for k in range(13):
            a=k*2.4
            x,y=cos(a)*r.uniform(.6,1.7),sin(a)*r.uniform(.5,1.72)
            z=r.uniform(3.21,5.25)
            s.line((0,0,1.55),(x*.4,y*.4,z*.68),'453d2c',10)
            s.line((x*.4,y*.4,z*.68),(x,y,z),'342d2a',6)
        s.line((0,0),(0,0,3.66),'39312d',21)
        s.line((-.07,.05),(-.07,.05,3.5),'97734b',6)
        clusters=[]
        for j in range(50):
            a=r.random()*6.28
            z=r.uniform(2.84,5.34)
            rad=r.random()**.5*(1.9-(z-3)*.46)
            x,y=cos(a)*rad,sin(a)*rad
            clusters.append((x*26+y*34-z*50,x,y,z))
        for _,x,y,z in sorted(clusters):
            c=['627d40','947f37','4b754b','995337'][i]
            s.dot((x,y,z),25,21,rgb(c,.43),1)
            for j in range(63):
                dx,dy=r.uniform(-.6,.6),r.uniform(-.6,.6)
                h=r.uniform(-.45,.65)
                s.dot((x+dx,y+dy,z+h),r.randrange(2,10),r.randrange(2,8),rgb(c,max(.33,.75+h*.97-dx*.31+(z-4)*.25)),1)
        s.save('tree'+str(i))
def people(n,zombie):
    s=Sheet(8*120,14*150,(0,0),n,(4,6))
    jacket=['d99340','618f90','984633','78804c','b1aa91','476985'][n]
    pants=['364357','453637','384947'][n%3]
    skin=('b6b492' if zombie else ['edb585','ae714e','db9667'][n%3])
    hair=['4f3328','302524','8e6541','282024','978477','523629'][n]
    for d in range(8):
        for frame in range(14):
            s.o=(d*120+60,frame*150+116)
            angle=d*pi/4
            f=np.array([cos(angle),sin(angle),0])
            right=np.array([-sin(angle),cos(angle),0])
            up=np.array([0,0,1.])
            stride=sin(frame*pi/4) if frame<8 else 0
            lean=.21+(.04*n% .12) if zombie else 0
            if frame==9: lean=-.26
            if frame==10: lean+=.18
            sit=frame==11
            down=frame==12
            if down:
                f=np.array([0,0,1.])
                right=np.array([0,.42,0])
                up=np.array([.58,-.54,0])
                s.o=(s.o[0]-51,s.o[1])
            hips=up*(.96-.38*sit-.05*abs(stride))
            neck=hips+up*(.71-.32*lean-.12*sit+.025*(frame==13))+f*lean
            width=.205+n%3*.018
            def limb(a,b,c,r):
                s.line(a,b,rgb(c,.68),r,4)
                s.dot(a,r//2,r//2,rgb(c,.75),4)
                s.line(a-.028*right,b-.028*right,c,max(2,int(r*.66)),4)
                s.dot(b,r//2,r//2,c,4)
            for k in [-1,1]:
                hip=hips+right*k*.15
                foot=right*k*.20+up*(.06+.16*max(0,k*cos(frame*pi/4))*(frame<8))+f*(k*stride*.34+.13*sit)
                knee=(hip+foot)*.5+f*(.08+.24*sit+.1*abs(stride))
                limb(hip,knee,pants,14)
                limb(knee,foot,rgb(pants,.85),11)
                limb(foot,foot+f*.16,'302824',10)
            limb(hips,neck-up*.18,jacket,32)
            limb(hips+up*.08,neck-up*.26,rgb(jacket,1.11),25)
            s.line(hips+f*.16,neck+f*.11,'423636',3)
            for k in [-1,1]:
                shoulder=neck+right*k*width-up*.12
                elbow=shoulder-up*.33-f*stride*k*.16
                hand=elbow-up*.28-f*stride*k*.16+f*.12
                if zombie or frame==10:
                    elbow=shoulder+f*.28-up*(.16+.1*k)
                    hand=elbow+f*.36+up*(.17+.11*k)
                if sit: hand=hips+f*.36
                limb(shoulder,elbow,rgb(jacket,.92),12)
                limb(elbow,hand,jacket,10)
                s.dot(hand,5,5,skin,4)
                if zombie: s.line(shoulder,elbow,'672e2c',5)
            head=neck+up*.15+f*(.055+lean*.49)
            s.dot(head,10,12,skin,4)
            s.dot(head+up*.135,12,8,hair,4)
            if f[0]*26+f[1]*34<0: s.dot(head,11,11,hair,4)
            else:
                s.line(head+f*.15-right*.095,head+f*.15+right*.095,'45372e',4)
            if n in [0,3]:
                s.dot(head+up*.18+f*.06,15,5,'5d5039',4)
                s.dot(head+up*.25,10,6,'81724d',4)
    # Deep cool outline follows each silhouette, including legs and sleeves.
    from PIL import ImageFilter
    mask=s.im.getchannel('A').point(lambda a: 255 if a else 0)
    border=Image.new('RGBA',s.im.size,(21,29,30,1))
    base=Image.new('RGBA',s.im.size)
    base.paste(border,mask=mask.filter(ImageFilter.MaxFilter(9)))
    base.paste(s.im,mask=mask)
    s.im=base
    s.save(('sick'  if zombie else 'human')+str(n))

if __name__=='__main__':
    atlas.save(OUT/'ink.png')
    for n in range(2): ground(n)
    for n in range(12): outside(n)
    for n in range(3): room(n)
    props()
    for n in range(6):
        for z in [False,True]: people(n,z)
