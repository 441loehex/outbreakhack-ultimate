"""Art plates. Materials, shape matching, ink masks and straight-alpha output."""
from pathlib import Path
from functools import lru_cache
import hashlib,json
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from bake import ROOT,FONT,Sheet,rgb

OUT=ROOT/'assets/plates'
PROOF=ROOT/'evidence/fidelity'
# Candidate marks, flat area occupancy, ink gain, relief, highlight warmth.
STOCK={
'asphalt':('.,:·-~',.08,24,.035,0),
'leaf':('Yvy;:/\\rx*+',.87,74,.15,.4),
'wood':(',-:_.=/\\i',.27,37,.055,.5),
'siding':(',-|=+_:;',.21,41,.08,.28),
'fabric':('><:/\\i|v+;',.36,51,.1,.35),
'glass':('/\\=.-',.17,55,.04,-.6),
'concrete':('.,;:-_',.12,26,.04,0),
'roof':('=:-/~\\+^',.46,39,.14,.12),
'brick':('_-=+:;',.24,39,.09,.75),
'steel':('i_=\\/:',.28,56,.11,-.2),
'skin':(':.\\,;/',.09,36,.07,.45),
'hair':('Yiv/\\|',.51,47,.09,.54),
'rubber':('-.,:_',.12,21,.07,-.2),
'grass':('vY|/\\;,:',.6,56,.06,.65),
'bark':('Yij|/\\;',.48,38,.14,.2),
'rust':('x+*;,.',.44,49,.09,.8),
'blood':(',;:.',.32,28,.04,.65),
'paper':('-_.,',.04,18,.025,0),
'soil':('.,:;-',.22,29,.06,.5),
'shade':(' .',0,0,0,0)}
names=list(STOCK)
alphabet=''.join(chr(i) for i in range(32,127))+'·'
# Hinted terminal-scale marks. Rows represent actual stroke placement at 1x.
design={
'/':'00001 00010 00010 00100 01000 01000 10000',
'\\':'10000 01000 01000 00100 00010 00010 00001',
'Y':'10001 10001 01010 00100 00100 00100 00100',
'y':'00000 10001 01010 01010 00100 01000 10000',
'v':'00000 00000 10001 10001 01010 01010 00100',
'|':'00100 00100 00100 00100 00100 00100 00100',
'r':'00000 00000 10110 11001 10000 10000 10000',
'=':'00000 00000 11111 00000 11111 00000 00000',
'+':'00000 00100 00100 11111 00100 00100 00000',
'x':'00000 00000 10001 01010 00100 01010 10001',
'i':'00100 00000 01100 00100 00100 00100 01110',
';':'00000 00100 00000 00000 00100 00100 01000',
':':'00000 00100 00000 00000 00000 00100 00000',
',':'00000 00000 00000 00000 00100 00100 01000',
'.':'00000 00000 00000 00000 00000 00100 00000',
'-':'00000 00000 00000 11110 00000 00000 00000',
'_':'00000 00000 00000 00000 00000 00000 11111',
'^':'00100 01010 10001 00000 00000 00000 00000',
'~':'00000 00000 01001 10110 00000 00000 00000'}
@lru_cache(None)
def stamps(w,h):
    font=ImageFont.truetype(FONT,36)
    masks=[]
    for ch in alphabet:
        im=Image.new('L',(24,42))
        ImageDraw.Draw(im).text((1,-3),ch,255,font=font)
        if ch in design:
            im=Image.new('L',(6,9))
            im.paste(Image.fromarray(np.array([[int(v)*255 for v in row] for row in design[ch].split()],np.uint8)),(0,1))
        if w==6 and h==9 and ch in design: dest=im
        else:
            dest=im.resize((w,h),Image.Resampling.LANCZOS)
            dest=dest.point(lambda x:min(255,max(0,int((x-21)*1.75))))
        masks.append(np.asarray(dest))
    a=np.stack(masks).astype('float32')/255
    return a

@lru_cache(None)
def candidates(w,h):
    a=stamps(w,h)
    coverage=a.mean((1,2))
    basis=a.reshape(len(a),-1)
    basis=(basis-basis.mean(1)[:,None])/(basis.std(1)[:,None]+.025)
    return [(np.array(sorted([alphabet.index(c) for c in chars],key=coverage.item)),p,g,r,t)
            for chars,p,g,r,t in STOCK.values()],basis,coverage

def split(a,w,h):
    rows,cols=a.shape[:2]
    return a.reshape(rows//h,h,cols//w,w).transpose(0,2,1,3).reshape(-1,h*w)

def print_plate(im,cell=(6,9),proof=False):
    """Select by continuous masked correlation and retain sharp relief at boundaries."""
    w,h=cell
    width,height=im.size
    assert width%w==height%h==0
    data=np.asarray(im)
    mat=data[:,:,3]
    alpha=mat>0
    colors=data[:,:,:3].astype('float32')
    y=colors[:,:,0]*.245+colors[:,:,1]*.67+colors[:,:,2]*.085
    sample=split(y,w,h)
    mask=split(alpha,w,h)
    mids=split(mat,w,h)
    # Vote over the entire cell. Give a narrow edge a chance even at a blank center.
    categorical=np.zeros((len(mask),len(names)+1),np.uint8)
    np.add.at(categorical,(np.arange(len(mask))[:,None],mids),1)
    label=categorical[:,1:].argmax(1)
    mean=(sample*mask).sum(1)/mask.sum(1).clip(1)
    profile=sample-mean[:,None]
    profile[~mask]=-80.
    deviation=profile.std(1)
    sig=(profile-profile.mean(1)[:,None])/(deviation[:,None]+6)
    ygrid,xgrid=np.indices((height//h,width//w))
    x=xgrid.flatten()
    j=ygrid.flatten()
    # Correlated marks trace the oblique axes. No stochastic density term.
    phase=(np.sin(x*.71+j*1.73)+np.cos(x*.23-j*.67)+np.sin(x*2.35-j*1.2))/6+.5
    stock,basis,density=candidates(w,h)
    ids=np.zeros(len(mask),np.uint8)
    for k,(options,p,g,relief,t) in enumerate(stock):
        if not p: continue
        take=np.where((label==k)&(mask.sum(1)>2)&((phase>1-p*.93)|(deviation>11)))[0]
        if not len(take): continue
        target=.035+mean[take]*.00052+phase[take]*.062
        score=sig[take]@basis[options].T/(w*h)-abs(target[:,None]-density[options])*1.15
        score+=.069*np.cos(x[take,None]*.81+j[take,None]*.49+np.arange(len(options))*2.4)
        ids[take]=options[np.argmax(score,axis=1)]
    ink=stamps(w,h)[ids].reshape(height//h,width//w,h,w).transpose(0,2,1,3).reshape(height,width)
    gain=np.array([0]+[v[2] for v in stock],np.float32)[mat]
    warmth=np.array([0]+[v[4] for v in stock],np.float32)[mat]
    relief=np.array([0]+[v[3] for v in stock],np.float32)[mat]
    # Simulated surface normals from value relief plus explicitly shaded source planes.
    dy,dx=np.gradient(y)
    shade=(dx*.53+dy*.82).clip(-45,45)*relief
    shift=gain*(ink-.073)*np.where(y>168,-1.,1.)+shade
    colors+=shift[:,:,None]*np.stack((1+warmth*.23,np.ones_like(y),1-warmth*.34),2)
    result=np.empty_like(data)
    result[:,:,:3]=colors.clip(0,255)
    result[:,:,3]=alpha*255
    result[mat==len(names),3]=114
    result[~alpha]=0
    if proof: return Image.fromarray(result),ids,ink
    return Image.fromarray(result)

def raw(s):
    data=np.array(s.im)
    data[:,:,3]=(data[:,:,3]>0)*255
    return Image.fromarray(data)

def calibration():
    comparison=Image.new('RGB',(960,344),'#141f24')
    ImageDraw.Draw(comparison).rectangle((0,120,959,254),fill="#eddfc5")
    for idx,(w,h) in enumerate([(6,9),(7,11),(8,12),(4,6)]):
        a=stamps(w,h)
        table=Image.fromarray((a.reshape(4,24,h,w).transpose(0,2,1,3).reshape(h*4,w*24)*255).astype('uint8'))
        assert a[0].sum()==0
        for line in range(2):
            comparison.paste('#f5dfb2' if not line else '#172327',(30+idx*230,42+line*120,30+idx*230+24*w,42+line*120+4*h),table)
        ImageDraw.Draw(comparison).text((30+idx*230,15),f'{w} x {h}',font=ImageFont.truetype(FONT,14))
    comparison.save(PROOF/'calibration'/'type.png')

if __name__=='__main__': calibration()
