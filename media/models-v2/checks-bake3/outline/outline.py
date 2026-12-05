import numpy as np, json
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
R='/Users/edankashin/Roblox-Alien-Game/media/models-v2/'
names=['Otis','Sparkfox','Wisplet','Shimmerlynx','Gloomoth','Radish']
views=['front','right','back','left','hero']
def mask(a):
    nw=(a.min(axis=2)<235)
    bg=~nw
    lab,n=ndi.label(bg)
    border=set(np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]])))-{0}
    m=~np.isin(lab,list(border))
    m=ndi.binary_opening(m,iterations=1)
    if CLEAN:
        mo=ndi.binary_opening(m,structure=np.ones((7,7),bool))
        m=ndi.binary_propagation(mo,mask=m)
    return m
def norm(m,H=400):
    ys,xs=np.where(m); m=m[ys.min():ys.max()+1,xs.min():xs.max()+1]
    s=H/m.shape[0]
    im=Image.fromarray((m*255).astype(np.uint8)).resize((max(1,int(m.shape[1]*s)),H))
    return np.array(im)>127
def place(m,W,H,dx,dy,sc):
    im=Image.fromarray((m*255).astype(np.uint8))
    im=im.resize((max(1,int(m.shape[1]*sc)),max(1,int(m.shape[0]*sc))))
    a=np.array(im)>127
    out=np.zeros((H,W),bool)
    cy,cx=ndi.center_of_mass(a)
    ox=int(W/2-cx+dx); oy=int(H/2-cy+dy)
    y0=max(0,oy);x0=max(0,ox);y1=min(H,oy+a.shape[0]);x1=min(W,ox+a.shape[1])
    if y1>y0 and x1>x0: out[y0:y1,x0:x1]=a[y0-oy:y1-oy,x0-ox:x1-ox]
    return out
res={};rep={}
CLEAN=False
for n in names:
    CLEAN=n in ('Shimmerlynx','Gloomoth')
    img=np.array(Image.open(f'{R}{n}/bake3/{n}_bake_views.jpg').convert('RGB'))
    panels=[];res[n]={}
    for i,v in enumerate(views):
        t=mask(img[:520,i*520:(i+1)*520]);b=mask(img[520:1040,i*520:(i+1)*520])
        if t.sum()<50 or b.sum()<50: res[n][v]={'iou':0};panels.append(Image.new('RGB',(400,420),'white'));continue
        T=norm(t);B=norm(b);W=600;H=500
        Tp=place(T,W,H,0,0,1.0)
        best=(-1,)
        for sc in np.arange(0.9,1.101,0.02):
            for dx in range(-24,25,6):
                for dy in range(-24,25,6):
                    Bp=place(B,W,H,dx,dy,sc);iou=(Tp&Bp).sum()/max((Tp|Bp).sum(),1)
                    if iou>best[0]:best=(iou,sc,dx,dy)
        for sc in np.arange(best[1]-.02,best[1]+.021,.01):
            for dx in range(best[2]-6,best[2]+7,2):
                for dy in range(best[3]-6,best[3]+7,2):
                    Bp=place(B,W,H,dx,dy,sc);iou=(Tp&Bp).sum()/max((Tp|Bp).sum(),1)
                    if iou>best[0]:best=(iou,sc,dx,dy)
        Bp=place(B,W,H,best[2],best[3],best[1])
        red=Tp&~Bp;blue=Bp&~Tp
        ys,xs=np.where(Tp|Bp);y0,y1,x0,x1=ys.min(),ys.max(),xs.min(),xs.max();fh=y1-y0+1;fw=x1-x0+1;fa=(Tp|Bp).sum()
        def comps(M):
            l,k=ndi.label(M);o=[]
            for j in range(1,k+1):
                yy,xx=np.where(l==j);o.append((len(yy)/fa,(xx.mean()-x0)/fw,(yy.mean()-y0)/fh))
            o.sort(reverse=True);return [(round(a,3),round(x,2),round(y,2)) for a,x,y in o[:3]]
        # holes in model
        hl,hk=ndi.label(~B&~ndi.binary_fill_holes(~B) if False else ndi.binary_fill_holes(B)&~B)
        res[n][v]={'iou':round(float(best[0]),3),'red':comps(red),'blue':comps(blue),'holes':int(hk),'holefrac':round(float((ndi.binary_fill_holes(B)&~B).sum()/B.sum()),3),'redtot':round(red.sum()/fa,3),'bluetot':round(blue.sum()/fa,3)}
        o=np.full((H,W,3),255,np.uint8);o[Tp&Bp]=(150,150,150);o[red]=(230,40,40);o[blue]=(40,80,240)
        p=Image.fromarray(o).crop((x0-10,y0-10,x1+10,y1+25));d=ImageDraw.Draw(p);d.text((6,p.height-16),f'{v} IoU {best[0]:.3f}',fill=(0,0,0))
        panels.append(p)
    Ht=max(p.height for p in panels);Wt=sum(p.width for p in panels)
    s=Image.new('RGB',(Wt,Ht),'white');x=0
    for p in panels:s.paste(p,(x,0));x+=p.width
    s.save(f'{n}_outline.jpg',quality=88)
    print(n,json.dumps(res[n]))
json.dump(res,open('results.json','w'),indent=1)
