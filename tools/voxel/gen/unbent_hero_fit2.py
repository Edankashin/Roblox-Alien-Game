"""round 15 step 2b: refine the hero camera with the exact triangle raster (silhouette IoU + colour-class IoU incl. green/black). Writes round15/hero_pose.json"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, time
from unbent_common import *
V, UV = load_mesh(); tex = np.array(Image.open(SCR + "/tex2048.png")); tcl = classify(tex)
pic = load_hero(); H0, W0 = pic.shape[:2]; F = 0.5; W, H = int(W0 * F), int(H0 * F)
rgb = np.array(Image.fromarray(pic[..., :3] * (pic[..., 3:] > 127)).resize((W, H), Image.BOX)); am = np.array(Image.fromarray(pic[..., 3]).resize((W, H), Image.BOX)) > 127; pcl = classify(rgb)
def score(p, ret=False):
    cam = dict(az=p[0], el=p[1], roll=p[2], dist=p[3], s=p[4], cx=p[5], cy=p[6]); zb, tid, B0, B1 = raster(V, cam, W, H, F); m = tid >= 0
    iou = (m & am).sum() / max((m | am).sum(), 1); sh = shade(tid, B0, B1, UV, tcl[..., None].repeat(3, 2).astype(np.uint8))[..., 0].astype(np.int8); sh[~m] = -1
    ci = []
    for c, w in ((0, 1), (1, 1), (2, 1), (3, 0.5), (4, 0.3)):
        a = sh == c; b = (pcl == c) & am; ci.append((a & b).sum() / max((a | b).sum(), 1))
    sc = iou + 0.5 * np.mean(ci[:3]) + 0.15 * ci[3]
    return (sc, iou, ci) if ret else sc
j = json.load(open(R15 + "/hero_pose.json")); p = [j[k] for k in ("az", "el", "roll", "dist", "s", "cx", "cy")]; cur = score(p); print("start", round(cur, 4)); t0 = time.time()
steps = np.array([3, 3, 1.5, 0.3, 0.02 * p[4], 8, 8], float)
for rnd in range(5):
    for it in range(3):
        imp = False
        for k in range(7):
            for sg in (1, -1):
                q = list(p); q[k] += sg * steps[k]
                if k == 3 and q[3] < 1.0: continue
                sc = score(q)
                if sc > cur + 1e-5: p, cur, imp = q, sc, True
        if not imp: break
    steps *= 0.5; print("round", rnd, round(cur, 4), np.round(p, 2).tolist(), round(time.time() - t0), flush=True)
sc, iou, ci = score(p, True); print("final", round(sc, 4), "iou", round(iou, 3), "class iou", dict(zip(CLS, np.round(ci, 3))))
json.dump(dict(az=p[0], el=p[1], roll=p[2], dist=p[3], s=p[4], cx=p[5], cy=p[6], iou=float(iou), class_iou=dict(zip(CLS, [float(c) for c in ci]))), open(R15 + "/hero_pose.json", "w"), indent=1)
