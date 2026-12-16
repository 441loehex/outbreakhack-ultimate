"""Layered building, terrain and kit artwork, all dimensions in simulation units."""
from illustrate import *
import math

def window(s,x,y,side=False,width=1.6):
    pane(s,x,y,side,width)
    # Apron shadows and projecting weather boards.
    if not side:
        s.block(x-.2,y,.4,width+.4,.18,.1,'534537')
        s.block(x-.22,y,2.52,width+.44,.2,.08,'ebc98d')
        for a in (x-.41,x+width+.17):
            s.block(a,y,.68,.24,.14,1.71,'41605d')
            for i in range(7):
                s.line((a,y+.15,.81+i*.21),(a+.22,y+.15,.81+i*.21),'769386',2)

def ground(n):
    s=Plate(1488,972,(648,6),n)
    r=s.r
    s.slab(0,0,0,16,16,'475253')
    for _ in range(410):
        x,y=r.uniform(.05,15.9),r.uniform(.05,15.9)
        s.dot((x,y),r.randrange(1,4),r.randrange(1,4),r.choice(['343f42','58615e','606660']),0)
    for i in range(2,15,4):
        s.slab(i,.08,0,1.96,.092,'d5b56d')
        s.slab(.08,i,0,.092,1.96,'d5b56d')
    for i in range(4):
        s.slab(1.85,14.48+i*.39,0,.84,.21,'cac1a6',6)
        s.slab(1.85,.12+i*.39,0,.84,.21,'cac1a6',6)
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
                s.slab(1.86+i*1.23,1.86+j*1.22,0,1.19,1.18,rgb('979783',r.uniform(.95,1.05)),6)
    curb(s)
    s.slab(2.6,2.6,0,10.8,10.75,'656f42',1)
    for _ in range(370):
        x,y=r.uniform(2.65,13.3),r.uniform(2.65,13.3)
        s.dot((x,y),r.randrange(2,16),r.randrange(2,9),r.choice(['475b3a','758549','a99e51','3b523c']),1)
    for i in range(6):
        s.slab(6.76,11.67+i*.39,0,1.57,.35,rgb('b29e7b',r.uniform(.84,1.15)),6)
    s.face([(3,3),(13,3),(14.6,5),(14.5,12.9),(8.4,12.9),(8.4,12),(3,12)],'354439',18)
    for x,y in [(2.86,5),(2.87,10.6),(10,12.73),(5.5,12.79),(13,8)]:
        for _ in range(44):
            u,v=x+r.uniform(-.45,.45),y+r.uniform(-.51,.51)
            h=r.uniform(.09,.43)
            s.line((u,v),(u-.04,v,h),'395137',3,13)
            s.dot((u-.04,v,h),2,2,r.choice(['f4bd65','ead8a0','97a452']),1)
    for _ in range(120):
        x=r.uniform(2.7,13.4)
        y=r.choice([r.uniform(2.4,3.2),r.uniform(12.1,13.45)])
        if abs(x-7.5)<.92: continue
        for j in range(6):
            s.line((x,y),(x+r.uniform(-.14,.14),y,r.random()*.38),r.choice(['acb65c','596637','384e36','e3b467']),3,1)
    save(s,'lot'+str(n))

def outside(n):
    s=Plate(1008,1080,(408,324),n)
    colors=['cbb892','cb7554','c8d8c9','b39462','9e5746','86ada4','9b846c','b6ada3','74807b','b96348','aa815c','95734d']
    wall=colors[n]
    roof=['4d6061','70473b','657779','525955','613e37','36595b'][n%6]
    s.block(3,3,0,10,9,3.1,wall,8 if n in [3,4,6,10] else 3)
    s.block(3,12,0,10,.08,.28,'736658',8)
    s.block(13,3,0,.1,9,.28,'59534d',8)
    s.block(3,12,2.6,10,.06,.42,rgb(wall,.51))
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
    save(s,'house'+str(n))
    s=Plate(1008,1080,(408,324),n)
    for x in [6.15,8.68]:
        s.block(x,12.92,0,.18,.18,2.55,'e4d6aa')
        s.block(x-.06,12.86,0,.3,.3,.65,wall)
    save(s,'porch'+str(n))
    s=Plate(1008,1080,(408,324),n)
    if n in [0,1,6,10,11]:
        for y,z in [(2.6,3.1),(12.48,3.1)]:
            s.face([(2.56,y,z),(13.48,y,z),(13.48,7.5,5.25),(2.56,7.5,5.25)],roof,7)
        s.face([(13,3,3),(13,12,3),(13,7.5,5.17)],rgb(wall,.64),3)
        for j in range(17):
            t=j/17
            y,z=7.5+4.98*t,5.25-2.15*t
            s.line((2.56,y,z),(13.48,y,z),rgb(roof,.42),4)
            s.line((2.56,y+.06,z-.03),(13.48,y+.06,z-.03),rgb(roof,1.55),2)
            for k in range(20):
                x=2.56+(k+j%2*.5)*.54
                kshade=s.r.uniform(.77,1.36)
                s.face([(x,y+.07,z),(x+.52,y+.07,z),(x+.52,y+.26,z-.11),(x,y+.26,z-.11)],rgb(roof,kshade),7)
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
    if n not in [1,3,9]:
        for i in range(13):
            x=5.8+i*.28
            s.line((x,12,2.93),(x,13.4,2.54),rgb(roof,.56),4)
            s.line((x+.03,12,2.93),(x+.03,13.4,2.54),rgb(roof,1.56),2)
    s.line((5.8,13.4,2.48),(9.16,13.4,2.48),'463b31',7)
    s.line((5.8,13.4,2.54),(9.16,13.4,2.54),'eedcb8',4)
    if n==7:
        for x in (4.0,11.0):
            s.block(x,13,0,.32,.32,2.77,'d4c698')
            s.block(x-.2,12.85,0,.65,.49,1.38,'ae4a37')
            s.block(x-.1,13.33,.75,.49,.08,.54,'1e353c')
        s.block(3,12,2.66,10,1.68,.37,'c0b780')
    if n==9:
        for j in range(3): s.line((3,12.4,3+j*.16),(13,12.4,3+j*.16),'ffd18a',5)
    details(s,n,wall)
    save(s,'roof'+str(n))

def room(n):
    s=Plate(1008,1080,(408,324),n)
    clinical=n==2
    wood='bc9667' if n==0 else ('93ada5' if clinical else 'ac825a')
    s.slab(3,3,0,10,9,'816948' if not clinical else '798e8a')
    for j in range(23):
        y=3.87+j*.315
        for i in range(5):
            x=3.66+i*1.72
            s.slab(x,y,0,1.71,.31,rgb(wood,s.r.uniform(.94,1.04)),2)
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
    # Faucet and recessed bowl.
    s.slab(8.82,4.14,1.06,.87,.38,'799593',9)
    s.line((9.18,4.13,1.04),(9.18,4.13,1.45),'425961',5)
    s.line((9.18,4.13,1.45),(9.18,4.41,1.45),'b2c7bf',5)
    s.slab(4,4.68,0,7.99,.23,'866c53',2)
    s.slab(4,4.7,0,1.36,2.98,'715a43',2)
    # Rugs and furniture contact shadows.
    if not clinical:
        for i,c in enumerate(['443636','864534','c08b57','743d34','8b4e3a','583836']):
            s.slab(5.96+i*.089,7.28+i*.089,0,3.98-i*.178,2.9-i*.178,c,4)
        for i in range(4):
            for j in range(2):
                x,y=6.86+i*.73,8.24+j*.88
                s.face([(x-.32,y),(x,y+.39),(x+.32,y),(x,y-.39)],'804638',4)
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
    bed(s,clinic=clinical)
    s.block(11.13,7.28,0,.63,.61,.8,'b38358')
    s.line((11.44,7.56,.8),(11.44,7.56,1.55),'553430',5)
    tx,ty=s.xy(11.44,7.56,1.53)
    s.path([(tx-9,ty-13),(tx+9,ty-13),(tx+16,ty+10),(tx-16,ty+10)],'ffce77','paper')
    s.oval((tx-16,ty+6,tx+16,ty+13),'fff1ac','paper')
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
    if n==1:
        s.block(5.58,4.25,0,.71,.4,1.82,'6f5437')
        s.block(5.61,4.67,.88,.62,.09,.91,'77a4a8',5)
    for x,u in [(3,4),(8,5)]:
        s.block(x,11.15,0,u,.85,.39,'caa574')
    s.block(12,4,0,1,7.28,.39,'a4805a')
    s.slab(7,11,0,1,1,'e0b56d')
    save(s,'room'+str(n))

def props():
    # Closed section for roofs between the viewer and the sidewalk.
    s=Plate(1008,1080,(408,324))
    s.block(3,3,0,10,9,.36,'5c5144',8)
    s.slab(3,3,.37,10,9,'b6a384',6)
    s.slab(3.24,3.24,.38,9.52,8.52,'263637',18)
    for i in range(10):
        s.line((3+i,3,.39),(3+i,3.24,.39),'6d6452',2)
        s.line((3,3+i*.9,.39),(3.24,3+i*.9,.39),'6d6452',2)
    save(s,'section0')
    # A low cut through the trunk leaves a visible landmark in section views.
    s=Plate(420,477,(210,405))
    s.dot((.26,.1),54,16,'172933',19)
    for i in range(7):
        a=i*.89
        s.line((0,0,.37),(.65*cos(a),.65*sin(a),0),'493526',10,14)
    s.dot((0,0,.19),17,20,'563a2b',14)
    s.dot((0,0,.44),18,10,'382e25',14)
    s.dot((0,0,.46),14,7,'be905a',2)
    s.dot((0,0,.47),8,4,'845438',2)
    save(s,'root0')
    for i in range(1):
        s=Plate(144,72,(72,36))
        s.dot((.1,.04),27,11,'121f24',19)
        s.dot((.32,.2),30,8,'202727',19)
        save(s,'shadow'+str(i))
    for i in range(3):
        s=Plate(192,225,(96,171))
        if i==0:
            s.block(-.49,-.09,0,.98,.18,2.2,'c58143')
            for z in [.24,1.19]:
                s.block(-.35,.09,z,.7,.04,.76,'905232')
            s.block(-.28,.14,1.28,.54,.04,.62,'41606a',5)
            s.line((0,.19,1.28),(0,.19,1.9),'dab67c',3)
            s.line((-.28,.19,1.56),(.27,.19,1.56),'dab67c',3)
            s.dot((.34,.16,1.1),5,5,'ffe89b',5)
        elif i==1:
            s.block(-.51,-.08,0,.12,1,2.2,'b87239')
        else:
            for j in range(3):
                s.line((-.79,.18,.42+j*.56),(.79,.18,.68+j*.46),'663b23',16)
                s.line((-.79,.18,.42+j*.56),(.79,.18,.68+j*.46),'dfba76',11)
                s.dot((-.63,.18,.44+j*.55),2,2,'533629',9)
        save(s,'door'+str(i))
    for i in range(2):
        s=Plate(144,144,(72,90))
        s.dot((0,0),45,19,'513b2c')
        s.block(-.5,-.4,0,1,.8,.61,'c57831')
        s.slab(-.44,-.36,.62,.88,.72,'221f20')
        s.block(-.5,-.4,.62,1,.1,.69 if not i else .14,'f7b348')
        if i: s.block(-.5,-.4,.62,1,.81,.14,'efaa48')
        for x in [-.35,.27]:
            s.block(x,.39,0,.085,.05,.7,'503127')
        s.block(-.08,.43,.4,.18,.05,.22,'fff2ba')
        s.dot((0,.51,.51),3,3,'271d18',9)
        s.line((-.48,.45,.61),(.48,.45,.61),'ecd18a',2)
        save(s,'crate'+str(i))
def details(s,n,wall):
    # Gable vent, motel blade, civic pediment, roof parapets and shop fascia.
    if n in [0,1,6,10,11]:
        s.face([(13.1,6.86,3.54),(13.1,8.14,3.54),(13.1,7.5,4.43)],'374447',2)
        for j in range(4):
            span=.61-j*.12
            s.line((13.1,7.5-span,3.59+j*.16),(13.1,7.5+span,3.59+j*.16),'cfaf81',3)
    if n==0:
        for i in range(4):
            s.line((9.84,8.74,5+i*.23),(10.56,8.74,5+i*.23),'82412d',2)
    if n==1:
        s.block(12.13,11.8,2.38,.22,.33,3.4,'384341')
        s.block(11.13,12.12,3,2.04,.24,1.3,'95503b')
    if n==3:
        for i in range(24):
            x=3+i*.417
            s.face([(x,12,2.99),(x+.42,12,2.99),(x+.42,12.68,2.57),(x,12.68,2.57)],'ead9a6' if i%2 else '476953',4)
    if n==4:
        s.block(10.43,5.2,3.1,1.42,1.63,2.13,'a9553c',8)
        s.block(10.3,5.08,5.23,1.69,1.89,.23,'c7c6a9')
        s.block(10.62,6.87,4,1.06,.08,.82,'283b3e',9)
    if n==5:
        s.block(3,12.15,2.81,10,.18,.65,'326e67')
    if n==6:
        for y in [4.1,6.9]:
            s.block(13,y,1.08,.62,.97,.56,'969d93',9)
            for i in range(5): s.line((13.64,y+.11+i*.16,1.17),(13.64,y+.11+i*.16,1.54),'34434a',3)
    if n==8:
        for i in range(6):
            s.block(4.1+i*1.25,8.2,3.28,.82,1.66,.25,'60818b',5)
    if n==10:
        s.face([(5,12.8,2.87),(10,12.8,2.87),(7.5,12.8,4.25)],'d2bd92',6)
        for x in [5,10]: s.line((x,12.8,2.87),(7.5,12.8,4.25),'f4dfbb',7)
    if n==11:
        s.block(4,8.4,4.79,.83,.8,.93,'757468',8)
    signs=['','MOTOR INN','CLINIC','MARKET','FIRE   08','PHARMACY','BEACON COURT','FUEL','FREIGHT','DINER','LIBRARY','']
    if signs[n]:
        x,y=s.xy(8,12.45,3.25 if n!=1 else 3.93)
        sign=Image.new('RGBA',(154,26),colour('233a3d','steel'))
        ImageDraw.Draw(sign).text((77,12),signs[n],anchor='mm',font=ImageFont.truetype(FONT,17),fill=colour('ffdfa0','paper'))
        sign=sign.transform((154,105),Image.Transform.AFFINE,(1,0,0,-.5,1,0))
        s.im.paste(sign,(x-77,y-50),sign.getchannel('A').point(lambda a:255 if a else 0))

def tool(i):
    s=Plate(48,72,(24,48),cell=(4,6))
    p,l=s.path,s.stroke
    finish='ae7447' if i in (0,2,5,6,7) else '99a8a6'
    l([(24,61),(24,13)],'15232c',7)
    l([(24,60),(24,12)],finish,4)
    l([(23,56),(23,11)],'ebd9aa',1)
    if i==0: p([(10,8),(32,8),(39,16),(28,13),(10,19)],'6c7d80')
    if i==1: l([(24,20),(24,10),(33,10)],'aec3bf',6)
    if i==2: l([(24,29),(24,7)],'ca9250',10,'wood')
    if i==3: l([(24,46),(24,10),(31,6),(37,14)],'b44938',5)
    if i==4: p([(15,4),(21,13),(26,13),(31,4),(34,15),(24,24),(15,17)],'a6babb')
    if i==5: p([(19,7),(30,10),(29,27),(24,38),(19,30)],'634021','wood')
    if i==6:
        p([(16,7),(38,5),(43,23),(24,15),(16,17)],'81453b')
        l([(38,5),(43,23)],'e6dbc5',4)
    if i==7: p([(12,9),(24,2),(36,9),(34,24),(14,24)],'97a5a1')
    l([(21,46),(27,46)],'302931',5)
    return s

catalog={}
hands=[]
def save(s,name):
    actor_sheet=name.startswith(('human','sick'))
    full=s.im
    if actor_sheet:
        plate=Image.new('RGBA',full.size)
        for j in range(14):
            box=(0,j*150,960,(j+1)*150)
            plate.paste(print_plate(full.crop(box),s.cell),(0,j*150))
        start=(0,0)
    else:
        plate=print_plate(full,s.cell)
        bounds=plate.getbbox()
        start=bounds[:2]
        plate=plate.crop(bounds)
    catalog[name]={'offset':list(start),'size':list(plate.size),'source':hashlib.sha256(full.tobytes()).hexdigest(),'materials':[names[i-1] for i in np.unique(np.array(full)[:,:,3]) if i]}
    plate.save(OUT/(name+'.png'))

def population(n,z):
    s=Plate(960,2100,(0,0),cell=(4,6))
    sockets=[]
    for f in range(14):
        for d in range(8):
            body,pos=actor(n,z,d,f)
            s.im.paste(body.im,(d*120,f*150))
            sockets.append(pos)
    if not z: hands.append(sockets)
    save(s,('sick' if z else 'human')+str(n))

def build():
    calibration()
    props()
    for i in range(8): save(tool(i),'kit'+str(i))
    for i in range(4): save(tree(i),'tree'+str(i))
    for i in range(3): save(sedan(i),'car'+str(i)); room(i)
    for i in range(2): ground(i)
    for i in range(12): outside(i)
    for i in range(6):
        population(i,False)
        population(i,True)
    (ROOT/'src/plates.gd').write_text('extends RefCounted\n# Generated by tools/visual/town.py.\nconst ART = '+json.dumps({k:v['offset'] for k,v in catalog.items()})+'\nconst WRIST = '+json.dumps(hands)+'\n')
    (PROOF/'assets'/'catalog.json').write_text(json.dumps(catalog,indent=2))
if __name__=='__main__': build()
