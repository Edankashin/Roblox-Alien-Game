"""Complete a pose json with the framing (cx, cy, s in 1024 reference pixels) by bbox alignment to the mask, then refine s, cx, cy by silhouette IoU.
python3 -I zap_pose.py clean.npz ref_mask.png pose.json OUT_pose_full.json"""
import sys, json, os, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, splat
from PIL import Image
from scipy import ndimage as ndi
d = np.load(sys.argv[1]); P = d["P"].astype(float)
Ps = P[np.random.default_rng(0).choice(len(P), 400000, replace=False)]
R = np.array(Image.open(sys.argv[2]).convert("L")) > 127
pose = json.load(open(sys.argv[3]))
az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]
x, y, z = project(Ps, az, el, dist, roll)
ys, xs = np.where(R); rb = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
s = min((rb[2] - rb[0]) / (x.max() - x.min()), (rb[3] - rb[1]) / (y.max() - y.min()))
cx = (rb[0] + rb[2]) / 2 - (x.min() + x.max()) / 2 * s; cy = (rb[1] + rb[3]) / 2 + (y.min() + y.max()) / 2 * s
def iou(s, cx, cy):
    img, m = splat(x, y, z, np.zeros((len(x), 3), np.uint8), 1024, (cx, cy, s), pt=1)
    m = ndi.binary_closing(m, iterations=2)
    return (m & R).sum() / (m | R).sum()
v = iou(s, cx, cy); print("start", v)
for step in (0.04, 0.02, 0.01, 0.005):
    imp = True
    while imp:
        imp = False
        for ds in (-step, 0, step):
            for dx in (-step * 200, 0, step * 200):
                for dy in (-step * 200, 0, step * 200):
                    if ds == dx == dy == 0: continue
                    ss, xx, yy = s * (1 + ds), cx + dx, cy + dy
                    t = iou(ss, xx, yy)
                    if t > v + 1e-5: v, s, cx, cy = t, ss, xx, yy; imp = True
print("refined", v, s, cx, cy)
pose.update({"cx": cx, "cy": cy, "s": s, "iou_hires": v}); json.dump(pose, open(sys.argv[4], "w"), indent=1)
