import numpy as np, json
from PIL import Image
from scipy import ndimage as ndi
B=Image.open('/Users/edankashin/Roblox-Alien-Game/media/alien-production-v4/aliens/Tundra/candidate_board.png').convert('RGB')
BOX={'front':(655,70,795,236),'right':(815,70,1030,236),'back':(1050,70,1180,236),'left':(1205,70,1437,236),
     'top':(660,265,790,432),'bottom':(810,275,1025,412),'q_front':(1030+0,265,1205,432),'q_back':(1210,265,1440,432)}
def seg(a,thr=22,shadow=True):
    d=(255-a.astype(int)).max(2)
    m=d>thr
    m=ndi.binary_closing(m,iterations=1)
    m=ndi.binary_fill_holes(m)
    if shadow:
        ys=np.where(m.any(1))[0]; y1=ys.max()
        m[max(0,y1-13):y1+1]&=(d>48)[max(0,y1-13):y1+1]
        m=ndi.binary_opening(m,iterations=1)
    lab,n=ndi.label(m)
    if n==0: return m
    sizes=ndi.sum(m,lab,range(1,n+1))
    keep=np.zeros_like(m)
    for i,s in enumerate(sizes):
        if s>0.02*sizes.max(): keep|=lab==i+1
    return keep
if __name__=='__main__':
    out={}
    for k,bx in BOX.items():
        a=np.array(B.crop(bx)); m=seg(a)
        ys,xs=np.where(m)
        out[k]=dict(box=bx,bbox=[int(xs.min()),int(ys.min()),int(xs.max()+1),int(ys.max()+1)],area=int(m.sum()))
        im=Image.fromarray(a).resize((a.shape[1]*3,a.shape[0]*3),Image.NEAREST)
        mm=Image.fromarray((m*255).astype(np.uint8)).resize(im.size,Image.NEAREST)
        ov=Image.new('RGB',im.size,(255,0,255)); 
        res=Image.composite(im,Image.blend(im,ov,0.0),mm)
        # side by side image & mask
        w=Image.new('RGB',(im.width*2,im.height)); w.paste(im,(0,0)); w.paste(mm.convert('RGB'),(im.width,0)); w.save(f'seg_{k}.png')
        np.save(f'refmask_{k}.npy',m)
    json.dump(out,open('refbounds.json','w'),indent=1); print(json.dumps(out))
