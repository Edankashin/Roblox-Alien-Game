"""Fit az, el, roll and perspective distance of a point cloud to a reference mask (silhouette IoU).
python3 -I zap_fitcam.py clean.npz ref_mask.png pose.json"""
import sys, os, json, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, splat
from PIL import Image
from scipy import ndimage as ndi
d = np.load(sys.argv[1]); P = d["P"].astype(float)
rng = np.random.default_rng(0); Ps = P[rng.choice(len(P), 40000, replace=False)]
R = np.array(Image.open(sys.argv[2]).convert("L")) > 127
S = 128; k = 1024 // S
Rs = R.reshape(S, k, S, k).mean((1, 3)) > 0.3
ys, xs = np.where(Rs); rb = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
def sil(az, el, roll, dist, pts=Ps, pt=1):
    x, y, z = project(pts, az, el, dist, roll)
    x0, x1, y0, y1 = x.min(), x.max(), y.min(), y.max()
    s = min((rb[2] - rb[0]) / (x1 - x0), (rb[3] - rb[1]) / (y1 - y0))   # fit bbox inside ref bbox, then centre
    cx = (rb[0] + rb[2]) / 2 - (x0 + x1) / 2 * s; cy = (rb[1] + rb[3]) / 2 + (y0 + y1) / 2 * s
    img, m = splat(x, y, z, np.zeros((len(x), 3), np.uint8), S, (cx, cy, s), pt=0)
    m = ndi.binary_closing(ndi.binary_dilation(m, iterations=1), iterations=1)
    return m
def iou(m): return (m & Rs).sum() / (m | Rs).sum()
def score(az, el, roll, dist):
    if el < 0 or el > 25 or abs(roll) > 4 or az < 280 or az > 340: return -1
    return iou(sil(az, el, roll, dist))
best = (-1,)
AZR = range(int(os.environ.get('AZ0', 270)), int(os.environ.get('AZ1', 360)), 6)
for el in range(int(os.environ.get('EL0', 8)), int(os.environ.get('EL1', 46)), 4):
    for az in AZR:
        v = score(az, el, 0, None)
        if v > best[0]: best = (v, az, el, 0, None)
print("coarse", best, flush=True)
v, az, el, roll, dist = best
for step in (4, 2, 1):
    improved = True
    while improved:
        improved = False
        for daz in (-step, 0, step):
            for de in (-step, 0, step):
                for dr in (-step, 0, step):
                    if daz == de == dr == 0: continue
                    s = score(az + daz, el + de, roll + dr, dist)
                    if s > v + 1e-5: v, az, el, roll = s, az + daz, el + de, roll + dr; improved = True
print("ortho", v, az, el, roll, flush=True)
res = {"ortho": [v, az, el, roll]}
bestp = (v, az, el, roll, None)
for dist in (1.0, 1.5, 2.0, 3.0, 5.0):
    cur = (score(az, el, roll, dist), az, el, roll)
    a_, e_, r_ = az, el, roll; vv = cur[0]
    for step in (4, 2, 1):
        improved = True
        while improved:
            improved = False
            for daz in (-step, 0, step):
                for de in (-step, 0, step):
                    for dr in (-step, 0, step):
                        if daz == de == dr == 0: continue
                        s = score(a_ + daz, e_ + de, r_ + dr, dist)
                        if s > vv + 1e-5: vv, a_, e_, r_ = s, a_ + daz, e_ + de, r_ + dr; improved = True
    print("persp dist", dist, vv, a_, e_, r_, flush=True)
    res["persp_%.1f" % dist] = [vv, a_, e_, r_]
    if vv > bestp[0]: bestp = (vv, a_, e_, r_, dist)
print("BEST", bestp)
json.dump({"iou": bestp[0], "az": bestp[1], "el": bestp[2], "roll": bestp[3], "dist": bestp[4], "all": res}, open(sys.argv[3], "w"), indent=1)
