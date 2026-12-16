"""Offline corridor illustrations. Reuse the same projection, ink and material palette."""
from town import *

for n,(kind,left,back,right,height,wall,divider) in enumerate([
    ('Cottage',4,5,10,3,'d3ac76',(8,6,1,2)),
    ('Shop',4,2,11,5.7,'b76950',(8,5,3,1)),
    ('Factory',2,1,13,4,'859699',(9,3,1,5)),
    ('Barn',3,4,11,3.8,'ac4d37',(4,6,3,1))]):
    for indoor in [True,False]:
        s=Plate(1104,1260,(480,450),n)
        w=right+1-left
        if indoor:
            s.slab(left,back,0,w,12-back,'ae865e' if n!=2 else '818783',2)
            for i in range(back,12):
                s.line((left,i),(right+1,i),'695645',2)
            s.block(left,back,0,w,1,2.7,wall)
            s.block(left,back,0,1,12-back,2.7,wall)
            for x in range(left+1,right-1,3): window(s,x,back+1)
            s.block(right,back,0,1,12-back,.55,wall)
            for x,u in [(left,7-left),(8,right-7)]: s.block(x,11,0,u,1,.55,wall)
            x,y,u,v=divider
            s.block(x,y,0,u,v,1.35,'6b5240')
            for j in range(5): s.block(x+j*u/5,y+j*v/5,1.35,.17,.18,.23,['afb670','e0b151','92bbaa'][j%3])
        else:
            s.block(left,back,0,w,12-back,height,wall,8 if n==1 else 3)
            for k in range(int(height*4)):
                s.line((left,12,k*.25),(right+1,12,k*.25),rgb(wall,.51),2)
                if n==2: s.line((right+1,back+k*.65,0),(right+1,back+k*.65,height),'425254',3)
            for x in [left+.5,right-1.6]: window(s,x,12,width=1.5)
            if n==1:
                for x in [4.5,7.1,9.7]:
                    s.block(x,12,3.3,1.5,.1,1.7,'ebd4a9')
                    s.block(x+.1,12.12,3.4,1.3,.1,1.5,'365664',5)
                    s.line((x+.75,12.25,3.4),(x+.75,12.25,4.9),'ebd4a9',3)
                for k in range(16): s.block(4+k*.5,12,2.55,.5,1,.18,'f2d594' if k%2 else '974135')
            if n in [0,3]:
                for a in [left,right+1]:
                    s.face([(a,back,height),(a,12,height),(left+w/2,12,height+1.6),(left+w/2,back,height+1.6)],'4b6061' if n==0 else '673f36',7)
                    for i in range(back,12): s.line((a,i,height),(left+w/2,i,height+1.6),'293838',3)
                s.face([(left,12,height),(right+1,12,height),(left+w/2,12,height+1.6)],wall,3)
            else:
                s.block(left-.1,back-.1,height,w+.2,12.2-back,.22,'485659')
                if n==2:
                    for x in [4,7,10]:
                        s.block(x,6,height,.75,.75,2.5,'934e3b',8)
                        s.block(x-.1,5.9,height+2.5,.95,.95,.2,'cfb986')
            s.block(6.88,12,0,1.24,.1,2.34,'29292a')
        save(s,kind+('Inside' if indoor else 'Outside'))

for n,kind in enumerate(['Meadow','Forest','Field','River','Square']):
    s=Plate(1488,972,(648,6),n)
    r=s.r
    s.slab(0,0,0,16,16,['80864d','455d41','94713b','577f64','af987b'][n],1)
    for i in range(1100):
        x,y=r.uniform(.2,15.8),r.uniform(.2,15.8)
        s.dot((x,y),r.randrange(2,12),3,r.choice(['637243','adab60','536542','877c4e']),1)
    if n==2:
        for i in range(23):
            x=.24+i*.69
            s.slab(x,.25,0,.49,15.5,'cba850',13)
            for j in range(50):
                y=r.uniform(.5,15.5)
                s.line((x,y),(x+.11,y,.29),'edde88',3,13)
    if n==3:
        s.slab(4,0,0,8,16,'305965',5)
        for i in range(350):
            x,y=r.uniform(4.1,11.8),r.uniform(.1,15.3)
            s.line((x,y),(x,y+.6),r.choice(['457782','598991','214556']),2,5)
    if n==4:
        s.slab(2,2,0,12,12,'b59e82',6)
        for i in range(2,15):
            s.line((2,i),(14,i),'958772',2)
            s.line((i,2),(i,14),'958772',2)
        s.block(6,6,0,4,4,.48,'d7bc93')
        s.slab(6.2,6.2,.5,3.6,3.6,'4b8693',5)
        s.block(7.5,7.5,.5,1,1,1.4,'dbca9f')
    save(s,kind)
(ROOT/'src/map/art.gd').write_text('extends RefCounted\nconst ART = '+json.dumps({k:v['offset'] for k,v in catalog.items()})+'\n')
