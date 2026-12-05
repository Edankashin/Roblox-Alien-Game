import numpy as np, os, sys
from PIL import Image, ImageDraw
from collections import deque
R='/Users/edankashin/Roblox-Alien-Game/media/models-v2/'
OUT=R+'checks-bake3/colour/'
IDS=['Otis','Sparkfox','Wisplet','Shimmerlynx','Gloomoth','Radish']
COLS=['front','right','back','left','hero']
S=256
def rgb2lab(a):
    a=a/255.0
    a=np.where(a>0.04045,((a+0.055)/1.055)**2.4,a/12.92)
    M=np.array([[0.4124,0.3576,0.1805],[0.2126,0.7152,0.0722],[0.0193,0.1192,0.9505]])
    xyz=a@M.T/np.array([0.95047,1,1.08883])
    f=np.where(xyz>0.008856,np.cbrt(xyz),7.787*xyz+16/116)
    return np.stack([116*f[...,1]-16,500*(f[...,0]-f[...,1]),200*(f[...,1]-f[...,2])],-1)
def fgmask(im):
    a=np.asarray(im).astype(int); h,w=a.shape[:2]
    near=(a.min(2)>=236)
    bg=np.zeros((h,w),bool); q=deque()
    for x in range(w):
        for y in (0,h-1):
            if near[y,x] and not bg[y,x]: bg[y,x]=1;q.append((y,x))
    for y in range(h):
        for x in (0,w-1):
            if near[y,x] and not bg[y,x]: bg[y,x]=1;q.append((y,x))
    while q:
        y,x=q.popleft()
        for dy,dx in((1,0),(-1,0),(0,1),(0,-1)):
            ny,nx=y+dy,x+dx
            if 0<=ny<h and 0<=nx<w and near[ny,nx] and not bg[ny,nx]:
                bg[ny,nx]=1;q.append((ny,nx))
    return ~bg
def crop(im):
    m=fgmask(im); ys,xs=np.where(m)
    if len(ys)==0: return Image.new('RGB',(S,S),'white'),np.zeros((S,S),bool)
    box=(xs.min(),ys.min(),xs.max()+1,ys.max()+1)
    c=im.crop(box).resize((S,S),Image.BILINEAR)
    mm=Image.fromarray((m[box[1]:box[3],box[0]:box[2]]*255).astype(np.uint8)).resize((S,S),Image.NEAREST)
    return c,np.asarray(mm)>127
def kmeans(X,k=10,it=25):
    rng=np.random.default_rng(0)
    if len(X)>20000: X=X[rng.choice(len(X),20000,replace=False)]
    C=X[rng.choice(len(X),k,replace=False)]
    for _ in range(it):
        d=((X[:,None]-C[None])**2).sum(2); l=d.argmin(1)
        for i in range(k):
            if (l==i).any(): C[i]=X[l==i].mean(0)
    return C
def lab2rgb(L):
    fy=(L[0]+16)/116;fx=fy+L[1]/500;fz=fy-L[2]/200
    f=np.array([fx,fy,fz]);xyz=np.where(f**3>0.008856,f**3,(f-16/116)/7.787)*np.array([0.95047,1,1.08883])
    M=np.array([[0.4124,0.3576,0.1805],[0.2126,0.7152,0.0722],[0.0193,0.1192,0.9505]])
    c=np.linalg.inv(M)@xyz;c=np.clip(c,0,1)
    c=np.where(c>0.0031308,1.055*c**(1/2.4)-0.055,12.92*c)
    return tuple(int(round(v*255)) for v in c)
hexs=lambda L:'#%02x%02x%02x'%lab2rgb(L)
def de(a,b): return np.sqrt(((a-b)**2).sum(-1))
rep=[]
for I in IDS:
    sh=Image.open(f'{R}{I}/bake3/{I}_bake_views.jpg').convert('RGB')
    W,H=sh.size; cw=W//5; ch=H//2
    T=[];M=[];TM=[];MM=[]
    for c in range(5):
        t,tm=crop(sh.crop((c*cw,0,(c+1)*cw,ch))); m,mm=crop(sh.crop((c*cw,ch,(c+1)*cw,H)))
        T.append(t);M.append(m);TM.append(tm);MM.append(mm)
    tl=[rgb2lab(np.asarray(t).astype(float))[tm] for t,tm in zip(T,TM)]
    ml=[rgb2lab(np.asarray(t).astype(float))[tm] for t,tm in zip(M,MM)]
    tp=np.concatenate(tl);mp=np.concatenate(ml)
    CT=kmeans(tp.copy());CM=kmeans(mp.copy())
    def shares(C,X):
        l=((X[:,None]-C[None])**2).sum(2).argmin(1); return np.bincount(l,minlength=len(C))/len(X)
    sT=shares(CT,tp[::7]); sM=shares(CM,mp[::7])
    # share of model pixels nearest to each target colour (common palette comparison)
    allC=CT
    sM_on_T=np.bincount(((mp[::7][:,None]-CT[None])**2).sum(2).argmin(1),minlength=len(CT))/len(mp[::7])
    rows=[]
    for i in np.argsort(-sT):
        j=((CM-CT[i])**2).sum(1).argmin(); d=de(CT[i],CM[j])
        rows.append((hexs(CT[i]),sT[i],hexs(CM[j]),sM[j],d,sM_on_T[i]))
    extra=[]
    for j in np.argsort(-sM):
        d=de(CT,CM[j]).min()
        if d>15 and sM[j]>0.02: extra.append((hexs(CM[j]),sM[j],d))
    # heat
    G=12;g=S//G
    heat=[];colde=[]
    for c in range(5):
        a=rgb2lab(np.asarray(T[c]).astype(float));b=rgb2lab(np.asarray(M[c]).astype(float))
        # blur a bit to absorb shifts: compare to 5x5 box means
        d=de(a,b); ov=TM[c]&MM[c]
        H_=np.zeros((G,G))
        for y in range(G):
            for x in range(G):
                o=ov[y*g:(y+1)*g,x*g:(x+1)*g]
                H_[y,x]=d[y*g:(y+1)*g,x*g:(x+1)*g][o].mean() if o.sum()>20 else np.nan
        heat.append(H_); colde.append(np.nanmean(d[ov]) if ov.any() else np.nan)
        # mean lab per view
    img=Image.new('RGB',(5*S,3*S+20),'white');dr=ImageDraw.Draw(img)
    for c in range(5):
        img.paste(T[c],(c*S,0));img.paste(M[c],(c*S,S))
        h=np.nan_to_num(heat[c],nan=-1)
        hm=Image.new('RGB',(S,S),(255,255,255))
        px=hm.load()
        for y in range(G):
            for x in range(G):
                v=h[y,x]
                col=(230,230,230) if v<0 else (int(min(255,v*8)),int(max(0,255-v*8)),40)
                for yy in range(y*g,(y+1)*g):
                    for xx in range(x*g,(x+1)*g): px[xx,yy]=col
        hm=Image.blend(hm,T[c],0.25)
        img.paste(hm,(c*S,2*S))
        dr.text((c*S+4,3*S+4),f'{COLS[c]} meanΔE {colde[c]:.1f}',fill='black')
    img.convert('RGB').save(OUT+f'{I}_colour.jpg',quality=90)
    rep.append((I,rows,extra,colde,heat))
    print(I,[round(x,1) for x in colde])
import pickle;pickle.dump(rep,open(OUT+'rep.pkl','wb'))
with open(OUT+'tables.md','w') as f:
    for I,rows,extra,colde,heat in rep:
        f.write(f'\n## {I}\nper-view mean dE: '+', '.join(f'{n} {v:.1f}' for n,v in zip(COLS,colde))+'\n\n| target | share | nearest model | model share | dE | model share on target colour |\n|---|---|---|---|---|---|\n')
        for r in rows: f.write(f'| {r[0]} | {r[1]*100:.1f}% | {r[2]} | {r[3]*100:.1f}% | {r[4]:.1f} | {r[5]*100:.1f}% |\n')
        f.write('extra model colours: '+(', '.join(f'{h} {s*100:.0f}% (dE {d:.0f} from any target)' for h,s,d in extra) or 'none')+'\n')
