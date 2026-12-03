"""pose_scan.py: silhouette IoU of the model against the reference over azimuth/elevation (2 degree steps) and perspective, bbox+small-shift alignment"""
import sys, os, json, time, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from common import *
from raster import render
d = np.load(R1+"cubes_c8.npz"); cu = d["cubes"]
ref = np.array(Image.open(R1+"benchmark_clean.png").convert("RGBA"))[..., 3] > 128
ys, xs = np.where(ref); rb = (xs.min(), ys.min(), xs.max()+1, ys.max()+1); rh = ref[rb[1]:rb[3], rb[0]:rb[2]]
def score(img):
    a = np.array(img)[..., 3] > 40; ys, xs = np.where(a); a = a[ys.min():ys.max()+1, xs.min():xs.max()+1]
    best = 0
    for sf in (0.97, 1.0, 1.03):
        h = int(rh.shape[0]*sf); w = int(a.shape[1]*h/a.shape[0])
        m = np.array(Image.fromarray((a*255).astype(np.uint8)).resize((w, h), Image.BILINEAR)) > 100
        for dx in range(-8, 9, 2):
            for dy in range(-8, 9, 2):
                can = np.zeros((rh.shape[0]+40, rh.shape[1]+40), bool)
                x0 = 20+(rh.shape[1]-w)//2+dx; y0 = 20+(rh.shape[0]-h)//2+dy
                if x0 < 0 or y0 < 0: continue
                sub = can[y0:y0+h, x0:x0+w]; mm = m[:sub.shape[0], :sub.shape[1]]; sub[:mm.shape[0], :mm.shape[1]] = mm
                r2 = np.zeros_like(can); r2[20:20+rh.shape[0], 20:20+rh.shape[1]] = rh
                v = (can & r2).sum()/max(1, (can | r2).sum()); best = max(best, v)
    return best
res = []
t = time.time()
for p in (0, 3):
    for az in (-4, -2, 0, 2, 4):
        for el in (0, 2, 4, 6, 8, 10):
            img, _ = render(cu, PAL, az, el, p, size=512, ss=1)
            res.append((round(float(score(img)), 4), az, el, p)); print(res[-1], round(time.time()-t), flush=True)
json.dump(sorted(res, reverse=True), open(R1+"pose_scan.json", "w"))
