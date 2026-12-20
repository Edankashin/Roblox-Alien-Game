import numpy as np, sys, json
from PIL import Image
from scipy import ndimage as ndi
B=Image.open('/Users/edankashin/Roblox-Alien-Game/media/alien-production-v4/aliens/Tundra/candidate_board.png').convert('RGB')
BOX={'front':(655,70,795,236),'right':(815,70,1030,236),'back':(1050,70,1180,236)}
def metric(rgb,mask,H=144):
    ys,xs=np.where(mask); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
    s=H/(y1-y0)
    im=Image.fromarray(rgb[y0:y1,x0:x1]).resize((max(1,round((x1-x0)*s)),H),Image.BOX)
    mk=np.array(Image.fromarray((mask[y0:y1,x0:x1]*255).astype(np.uint8)).resize(im.size,Image.BOX))>250
    a=np.array(im).astype(float).sum(2)/3
    mk=ndi.binary_erosion(mk,iterations=2)
    gx=np.abs(np.diff(a,axis=1))[:,:]; gy=np.abs(np.diff(a,axis=0))
    mx=mk[:,1:]&mk[:,:-1]; my=mk[1:,:]&mk[:-1,:]
    GX=gx[mx].mean(); GY=gy[my].mean()
    return dict(grad_x=round(GX,2),grad_y=round(GY,2),streak_ratio_x_over_y=round(GX/GY,3),noise=round((GX+GY)/2,2))
def ref(view):
    a=np.array(B.crop(BOX[view])); m=np.load(f'refmask_{view}.npy'); return metric(a,m)
def cand(path):
    a=np.array(Image.open(path).convert('RGBA')); return metric(a[:,:,:3],a[:,:,3]>128)
if __name__=='__main__':
    for v in ('front','right','back'):
        print(v,'REF',ref(v))
        for p in sys.argv[1:]:
            print(v,p,cand(f'renders/{p}_{v}.png'))
