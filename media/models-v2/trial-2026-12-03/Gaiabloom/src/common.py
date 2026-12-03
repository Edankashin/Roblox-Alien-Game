import sys, json, glob, os, numpy as np
sys.path.insert(0,"/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from PIL import Image
import preview
def model(W, az, el, only=None):
    cells=[]
    for p in sorted(glob.glob(W+"/parts/*.json")):
        d=json.load(open(p))
        if only and d["name"] not in only: continue
        cells+=d["cells"]
    P=np.array([c[:3] for c in cells],float); RGB=np.array([[int(c[3][i:i+2],16) for i in (0,2,4)] for c in cells],float)
    return preview.render(P,RGB,az,el)
def crop(rgba):
    m=rgba[...,3]>128; ys,xs=np.nonzero(m)
    return rgba[ys.min():ys.max()+1,xs.min():xs.max()+1]
def norm(rgba,H=400):
    c=crop(rgba); W=round(c.shape[1]*H/c.shape[0])
    return np.asarray(Image.fromarray(c).resize((W,H),Image.NEAREST))
def pair(W,az,el,only=None):
    r=norm(np.asarray(Image.open(W+"/ref/benchmark.png").convert("RGBA")))
    m=norm(model(W,az,el,only))
    Wd=max(r.shape[1],m.shape[1])
    def pad(x):
        o=np.zeros((x.shape[0],Wd,4),np.uint8); o[:,Wd-x.shape[1]:]=x; return o
    return pad(r),pad(m)
