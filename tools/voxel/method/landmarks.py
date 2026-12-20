import numpy as np, sys, json
from PIL import Image
from scipy import ndimage as ndi
def lm(rgb, mask, label):
    ys,xs=np.where(mask); x0,y0,x1,y1=xs.min(),ys.min(),xs.max()+1,ys.max()+1
    H=y1-y0; W=x1-x0; cx=(x0+x1)/2
    r,g,b=[rgb[:,:,i].astype(int) for i in range(3)]
    out={}
    cream=(r>200)&(g>170)&(b<175)&(r-b>45)&mask
    dark=(r+g+b<190)&mask
    for nm,m in (('fang',cream),('dark',dark)):
        l,n=ndi.label(ndi.binary_opening(m) if nm=='dark' else m)
        comps=[]
        for i in range(1,n+1):
            yy,xx=np.where(l==i)
            if len(yy)<max(6,0.0004*mask.sum()): continue
            comps.append(dict(cx=round(float((xx.mean()-cx)/W),3),cy_from_bottom=round(float((y1-yy.mean())/H),3),bottom=round(float((y1-yy.max())/H),3),n=int(len(yy))))
        out[nm]=sorted(comps,key=lambda c:-c['cy_from_bottom'])
    return out
if __name__=='__main__':
    B=Image.open('/Users/edankashin/Roblox-Alien-Game/media/alien-production-v4/aliens/Tundra/candidate_board.png').convert('RGB').crop((655,70,795,236))
    m=np.load('refmask_front.npy')
    print('REF'); print(json.dumps(lm(np.array(B),m,'ref'),indent=0))
    for p in sys.argv[1:]:
        im=Image.open(p).convert('RGBA'); a=np.array(im); m=a[:,:,3]>128
        print(p); print(json.dumps(lm(a[:,:,:3],m,p),indent=0))
