"""Briar Falls artwork, authored in local paper coordinates."""
from press import *
from math import cos,sin,pi,hypot
from random import Random

def colour(c,m): return rgb(c)+(names.index(m)+1,)
class Plate(Sheet):
    def path(self,points,c,m='steel'):
        self.pen.polygon(points,colour(c,m))
    def stroke(self,points,c,w=1,m='steel'):
        self.pen.line(points,colour(c,m),w,joint='curve')
    def oval(self,bounds,c,m='rubber'):
        self.pen.ellipse(bounds,colour(c,m))

def sedan(n):
    s=Plate(378,315,(183,189),n)
    p,l,e=s.path,s.stroke,s.oval
    base=['a9462f','34777a','b49b65'][n]
    c=lambda k:rgb(base,k)
    p([(23,134),(122,67),(345,176),(331,225),(254,266),(197,249),(39,175)],'101d24','shade')
    for x,y in [(98,146),(234,217)]:
        e((x-25,y-31,x+19,y+28),'131c21')
        e((x-32,y-27,x+8,y+28),'263036')
        e((x-28,y-22,x+5,y+22),'111c21')
        e((x-23,y-17,x+1,y+16),'999b8b')
        e((x-21,y-14,x-2,y+12),'475355')
        e((x-16,y-8,x-6,y+5),'bdc2af')
        l([(x-26,y+16),(x-21,y+22),(x-13,y+25)],'586262',2)
    p([(48,86),(127,31),(200,63),(249,119),(314,149),(321,170),(316,204),(255,245),(243,237),(242,210),(232,194),(215,186),(198,190),(191,212),(116,174),(109,143),(94,123),(79,117),(64,121),(59,136),(43,122)],c(.82))
    p([(244,200),(315,150),(321,174),(318,205),(256,244)],c(.52))
    p([(48,86),(126,38),(185,64),(211,122),(151,141)],c(1.22))
    p([(69,94),(99,55),(154,19),(203,43),(248,128),(183,154)],'182e37','glass')
    p([(81,93),(103,62),(135,77),(128,117)],'365a65','glass')
    p([(138,120),(145,81),(168,94),(187,143)],'506f77','glass')
    p([(82,92),(103,64),(129,78),(125,84),(104,79)],'78918e','glass')
    p([(100,54),(155,18),(218,48),(167,87)],c(1.28))
    l([(107,54),(154,24),(208,49)],'e0ba8e',2)
    p([(166,88),(218,48),(265,118),(198,162)],'182e35','glass')
    p([(173,90),(217,54),(256,117),(201,155)],'59818b','glass')
    p([(173,90),(217,54),(226,67),(188,114)],'95b3b0','glass')
    p([(194,126),(229,72),(237,85),(201,146)],'7da5a5','glass')
    l([(202,149),(218,131),(248,116)],'1b3238',3)
    p([(198,160),(265,115),(317,148),(249,198)],c(1.15))
    l([(211,161),(250,181),(300,148)],c(.82),2)
    l([(46,88),(191,160),(247,194)],'ffd6a0',2)
    l([(132,123),(127,169),(183,198),(192,157)],c(.43),2)
    l([(117,150),(189,184)],c(.56),3)
    l([(140,135),(150,140)],'dbd6bc',3)
    l([(68,99),(79,104)],'c9baa1',3)
    p([(184,142),(176,150),(185,157),(195,152)],'25363a')
    p([(252,203),(318,159),(317,183),(254,224)],'202e35')
    for i in range(3): l([(268,199+i*4),(305,175+i*4)],'869799',1)
    for x,y in [(254,204),(304,171)]:
        p([(x,y),(x+12,y-8),(x+12,y+4),(x,y+12)],'fff1bc','glass')
    l([(246,223),(257,233),(318,193)],'abbaaf',6)
    l([(249,221),(257,229),(318,189)],'ecddbf',2)
    l([(274,219),(286,211)],'ded49c',7)
    l([(112,52),(155,25),(197,43)],c(1.47),3)
    l([(118,53),(154,31),(182,41)],c(.88),2)
    l([(58,109),(84,123)],c(1.4),2)
    l([(138,154),(173,172)],c(1.33),2)
    l([(210,161),(250,180),(299,149)],c(1.44),2)
    for x,y in [(86,145),(222,216)]:
        for i in range(5):
            a=2*pi*i/5
            e((x+7*cos(a)-1,y+10*sin(a)-1,x+7*cos(a)+2,y+10*sin(a)+2),'222e30')
    if n==1: l([(214,87),(225,94),(214,106),(227,119)],'dce7d3',1)
    if n==2: p([(188,167),(201,170),(214,178),(202,181),(188,174)],'7c5039','rust')
    return s

def tree(n):
    s=Plate(420,477,(210,405),n+3)
    r=s.r
    p,l=s.path,s.stroke
    # Splayed root fans, a split leader and boughs tapering into light.
    p([(130,397),(192,379),(299,378),(375,408),(356,429),(277,450),(196,434)],'192a2d','shade')
    p([(159,413),(192,383),(201,316),(185,269),(134,226),(96,157),(147,207),(193,249),(213,175),(215,108),(225,187),(214,257),(273,214),(319,144),(288,221),(227,284),(221,345),(225,389),(261,423),(215,402),(201,426),(202,399)],'342e28','bark')
    p([(178,402),(199,381),(207,319),(196,270),(211,283),(215,334),(207,393)],'98724a','bark')
    l([(204,387),(213,344),(216,303),(210,274),(213,213)],'624b36',4,'bark')
    l([(156,232),(191,255),(202,274)],'b28854',4,'bark')
    for pts in [[(193,253),(174,184),(145,134)],[(215,252),(251,148),(296,96)],[(122,198),(70,209),(33,173)],[(264,223),(335,201),(363,157)],[(209,301),(256,268),(295,256),(335,219)]]:
        l(pts,'463e2f',5,'bark')
        l(pts[-2:],'655138',2,'bark')
    base=['79964a','c59538','407b64','bd6032'][n]
    def spray(x,y,w,h,lum):
        # Deliberately serrated leaf fans, illuminated along their upper-left edge.
        for k in range(45):
            a=2.4*k
            radius=r.uniform(.12,1)
            u,v=x+w*cos(a)*radius,y+h*sin(a)*radius
            b=r.uniform(4,14)
            d=r.uniform(-9,6)
            shade=lum*(1-.35*(v-y)/h-.12*(u-x)/w)*r.uniform(.81,1.1)
            p([(u-b,v+3),(u-b*.4,v-3),(u+d,v-12),(u+d+3,v-4),(u+b,v-8),(u+b*.65,v),(u+b*.94,v+3),(u,v+8)],rgb(base,shade),'leaf')
            if k%4==0: l([(u-b*.4,v),(u+d,v-9)],rgb(base,shade*1.35),2,'leaf')
    if n==2:
        for i in range(10):
            y=300-i*27
            width=148-i*14
            for sign in (-1,1):
                p([(211,y-77),(211+sign*width,y),(211+sign*width*.66,y-4),(211+sign*width*.87,y+14),(210,y-3)],rgb(base,.52),'leaf')
                spray(210+sign*width*.42,y-23,width*.52,22,.86 if sign<0 else .58)
    else:
        for x,y,w,h,level in [(138,164,92,55,.52),(249,146,101,65,.58),(70,171,47,37,.83),(311,198,62,47,.54),(158,204,62,41,.65),(274,260,52,21,.66),(319,137,47,43,.76),(132,106,65,41,.95),(219,77,69,44,1.01),(284,107,48,32,.87),(100,242,65,29,.83),(214,177,49,32,.84),(186,128,41,20,1.13),(239,234,37,19,.78),(83,137,50,24,1.19),(189,57,38,19,1.22)]:
            spray(x+r.randint(-18,17),y+r.randint(-14,14),w,h,level)
    for branch in [[(206,290),(162,248),(137,219),(136,196)],[(221,273),(257,237),(274,205),(303,177)],[(207,246),(194,188),(166,164)],[(209,317),(249,271),(283,259)]]:
        l(branch,'473828',5,'bark')
        l(branch[:-1],'9c784a',2,'bark')
        x,y=branch[-2]
        l([(x,y),(x-12,y-20),(x-11,y-34)],'53432c',2,'bark')
    for x in [147,163,223,246]:
        for _ in range(11):
            a=r.randrange(-19,18)
            l([(x+a,407),(x+a*1.4,403-r.randrange(5,29))],rgb(base,r.uniform(.5,1.35)),3,'grass')
    return s

def bed(s,x=10.14,y=7.94,clinic=False):
    quilt='5c938e' if not clinic else 'a7c7c0'
    s.slab(x-.02,y,0,1.94,2.95,'392e29')
    s.block(x,y,0,1.68,2.67,.41,'684a37')
    s.block(x+.03,y+.05,.41,1.61,2.57,.29,'e8d8ae',4)
    s.block(x,y,0,1.68,.14,1.29,'895539')
    s.block(x-.03,y-.03,1.29,1.74,.2,.08,'c0905a')
    for k in range(2):
        a=x+.12+k*.74
        s.block(a,y+.2,.72,.69,.49,.16,'faecca',4)
        s.line((a,y+.68,.83),(a+.67,y+.68,.83),'c7af90',2)
    s.block(x-.01,y+.92,.67,1.74,1.72,.14,quilt,4)
    s.block(x-.02,y+.87,.82,1.76,.28,.08,'e6c691',4)
    for k in range(5):
        a=x+.13+k*.34
        s.line((a,y+1.16,.83),(a,y+2.63,.83),rgb(quilt,.75),2)
    for i in range(3):
        a,b=x+.38+i*.48,y+1.79
        s.face([(a-.18,b,.85),(a,b-.19,.85),(a+.18,b,.85),(a,b+.19,.85)],"e4c384",4)
        s.dot((a,b,.85),4,3,"804e38",4)
    for j in [1.32,2.24,2.35]:
        s.line((x,y+j,.84),(x+1.7,y+j,.84),'b4c29f',2)
    for a in [x,x+1.6]:
        s.block(a,y+2.61,0,.13,.14,.87,'674330')
        s.dot((a+.07,y+2.68,.91),5,5,'cf9959',9)

def pane(s,x,y,side=False,width=1.6):
    def pt(t,z,depth=0):
        return (x+depth,y+t,z) if side else (x+t,y+depth,z)
    def rect(t,z,u,v,c,m=5):
        s.face([pt(t,z),pt(t+u,z),pt(t+u,z+v),pt(t,z+v)],c,m)
    rect(-.15,.49,width+.3,1.98,'293437')
    rect(-.12,.62,width+.24,1.92,'f3deb3',2)
    rect(0,.71,width,1.72,'22343e')
    for i in range(2):
        a=i*width/2
        for j in range(2):
            z=.79+j*.81
            rect(a+.05,z,width/2-.1,.72,'4a747e' if j else '35505a')
            s.face([pt(a+.06,z+.1),pt(a+.06,z+.52),pt(a+.38,z+.71),pt(a+.53,z+.71)],'8ab0ac',5)
        rect(a-.027,.72,.054,1.7,'dedac0',2)
    rect(-.08,1.54,width+.16,.069,'e8d5b1',2)
    rect(-.18,.55,width+.36,.12,'b28658',2)
    s.line(pt(-.18,.69),pt(width+.18,.69),'fff3ce',4)

def curb(s):
    # Worn corner, storm grate and inset stone joints.
    for i in range(10):
        y=1.93+1.2*i
        s.slab(1.79,y,0,.115,1.16,'dfd6ae',6)
    s.slab(1.38,6.51,0,.38,1.21,'17272b',9)
    for i in range(8):
        s.line((1.39,6.54+i*.15),(1.72,6.54+i*.15),'78807b',3,9)

def actor(n,zombie,d,frame):
    s=Plate(120,150,(60,120),cell=(4,6))
    p,l,e=s.path,s.stroke,s.oval
    shirt=['c98334','3f887c','99494b','607844','ceb88f','386287'][n]
    pants=['344258','514038','353f40'][n%3]
    skin=('a3b09a' if zombie else ['efb37d','c38964','9b6548','edbd96'][n%4])
    hair=['4b3327','36242b','342723','864627','372c24','b28756'][n]
    forward=np.array([cos(d*pi/4+.66),sin(d*pi/4+.66)*.62])
    side=np.array([-sin(d*pi/4+.66),cos(d*pi/4+.66)*.62])
    rise=np.array([0.,-1])
    stride=sin(frame*pi/4) if frame<8 else 0
    lift=cos(frame*pi/4) if frame<8 else 0
    bend=9+n%3*3 if zombie else 0
    if frame==9: bend=-11
    if frame==10: bend=13
    rest=frame==11
    if frame==12:
        forward=np.array([0.,-.5])
        rise=np.array([.89,-.29])
        side=np.array([.36,.45])
    hip=np.array([60.,116.] if frame!=12 else [11.,128.])+rise*(51-3*abs(stride)-17*rest)
    neck=hip+rise*(34-abs(bend)*.42-7*rest+(frame==13))+forward*bend
    def point(a): return tuple(map(round,a))
    def tube(a,b,w,v,c,m='fabric'):
        dx,dy=b-a
        u=np.array([-dy,dx])/max(.01,hypot(dx,dy))
        if u[0]<0:u=-u
        p([point(a-u*w),point(a+u*w),point(b+u*v),point(b-u*v)],rgb(c,.64),m)
        p([point(a-u*w),point(a+u*w*.34),point(b+u*v*.17),point(b-u*v)],c,m)
        l([point(a-u*w*.8),point(b-u*v*.78)],rgb(c,1.31),1,m)
    def joint(a,r,c,m='fabric'):
        x,y=point(a)
        e((x-r,y-r,x+r,y+r),c,m)
    hand=None
    order=[-1,1] if side[1]>0 else [1,-1]
    for k in order:
        top=hip+side*k*7
        foot=hip-rise*(51-3*abs(stride)-17*rest)+side*k*11+forward*(k*stride*19-3*k+6*rest)+rise*(max(0,k*lift)*9+2)
        knee=(top+foot)*.5+forward*(4+abs(stride)*4+12*rest)
        joint(top,6,pants)
        tube(top,knee,6.8,5.3,pants)
        joint(knee,5,pants)
        tube(knee,foot,5.4,4.4,rgb(pants,.87))
        tube(foot+rise*6,foot-rise*2,5,5,'382d26','rubber')
        toe=foot+forward*8
        joint(toe,4,'241f20','rubber')
        tube(foot,toe,5,4,'48362a','rubber')
        l([point(foot+rise*3),point(toe+rise*3)],'ad8057',2)
    def arm(k):
        nonlocal hand
        sh=neck+side*k*(14+n%3)-rise*6
        elbow=sh-rise*16+side*k*4-forward*(stride*k*9)
        wrist=elbow-rise*13+forward*(9-stride*k*9)+side*k
        if zombie or frame==10:
            elbow=sh+forward*15-rise*(7+k*7)
            wrist=elbow+forward*15+rise*(k*7+6)
        if rest: wrist=hip+forward*14+side*k*5
        if k==1: hand=point(wrist)
        joint(sh,6,shirt)
        tube(sh,elbow,6.3,4.8,shirt)
        joint(elbow,5,rgb(shirt,.8))
        tube(elbow,wrist,5.3,3.8,shirt if n%2==0 else skin)
        joint(wrist,3,skin,'skin')
        tube(wrist+rise*3,wrist+rise*1,4,4,'443733')
        if zombie: tube(elbow,elbow+rise*6,3,1,'782e2a','blood')
    arm(order[0])
    joint(hip,10,pants)
    tube(hip-rise*3,neck-rise*5,12,14,shirt)
    tube(hip+rise*1,hip+rise*5,12,12,rgb(shirt,.45))
    if forward[1]>0:
        l([point(neck-rise*4),point(hip+forward*6)],'48372d',2)
        for k in [-1,1]:
            p([point(neck+side*k*10-rise*2),point(neck-rise*13),point(neck-rise*3)],rgb(shirt,1.36),'fabric')
        if n%2==0: l([point(neck-rise*8+side*9),point(hip-side*8)],'49362b',3)
    else:
        tube(hip+rise*17,hip+rise*21,12,13,rgb(shirt,1.22))
    if zombie:
        for i in range(3):
            l([point(hip+rise*(9+i*4)-side*10),point(hip+rise*(17+i*3)+side*1)],'582728',2,'blood')
    arm(order[1])
    joint(neck,5,rgb(skin,.7),'skin')
    head=neck+rise*10+forward*(6 if zombie else 1)
    x,y=point(head)
    e((x-8,y-10,x+8,y+8),hair,'hair')
    if forward[1]>-.23:
        f=1 if forward[0]>0 else -1
        e((x-6+2*f,y-5,x+6+2*f,y+9),skin,'skin')
        l([(x-f*3,y),(x+f*6,y+1)],'4e3632',2,'hair')
        l([(x+f*6,y+1),(x+f*8,y+4)],rgb(skin,1.17),2,'skin')
        l([(x+f*3,y+6),(x+f*6,y+6)],'733f2b',1)
        if n in [0,2,4]: l([(x-f*4,y+2),(x,y+8),(x+f*5,y+8)],hair,3,'hair')
    if n in [0,3]:
        e((x-9,y-12,x+9,y-2),'394544' if n==0 else '84432b','fabric')
        l([(x-8,y-6),point(head+forward*14+rise*5),(x+8,y-5)],'192a31',3)
        l([(x-6,y-9),(x,y-11),(x+4,y-10)],'ab9a6f',2)
    elif n in [1,5]:
        joint(head-forward*8+rise*5,6,hair,'hair')
        l([(x-5,y-7),(x-2,y-9),(x+3,y-9)],rgb(hair,1.7),2,'hair')
    return s,hand

def samples():
    sheet=Image.new('RGB',(1280,950),'#17262a')
    for i,asset in enumerate([tree(0),sedan(0),actor(0,False,0,8)[0],Plate(216,225,(52,150)),Plate(252,234,(119,67)),Plate(294,198,(74,-232))]):
        if i==3: pane(asset,0,0)
        if i==4: bed(asset,0,0)
        if i==5:
            asset.o=(292,-186)
            asset.slab(0,4,0,4,6,'414e50')
            asset.slab(1.76,4,0,1.2,6,'9e9d8a',6)
            curb(asset)
        full=raw(asset)
        final=print_plate(asset.im,asset.cell)
        x,y=[(0,0),(420,0),(823,24),(973,0),(817,212),(515,253)][i]
        for j,image in enumerate([full,final]):
            sheet.paste(image,(x,y+466*j),image)
    sheet.save(PROOF/'assets'/'second.png')
if __name__=='__main__': samples()
