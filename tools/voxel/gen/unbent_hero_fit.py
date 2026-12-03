"""round 15 step 2a: fit the hero camera to the UNBENT mesh (silhouette IoU + colour-class IoU), writes round15/hero_pose.json."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, time
from unbent_common import *
tb = texel_table(); tex = np.array(Image.open(SCR + "/tex2048.png")); sub = np.arange(0, len(tb["ty"]), 5)
P = tb["P"][sub].astype(np.float64); C = tex[tb["ty"][sub], tb["tx"][sub]]; Kc = classify(C)
pic = load_hero(); H0, W0 = pic.shape[:2]; F = float(sys.argv[1]) if len(sys.argv) > 1 else 0.25; W, H = int(W0 * F), int(H0 * F)
rgb = np.array(Image.fromarray(pic[..., :3] * (pic[..., 3:] > 127)).resize((W, H), Image.BOX)); amask = np.array(Image.fromarray(pic[..., 3]).resize((W, H), Image.BOX)) > 127
pcl = classify(rgb)
def score(p, ret=False):
    cam = dict(az=p[0], el=p[1], roll=p[2], dist=p[3], s=p[4], cx=p[5], cy=p[6]); x, y, z = project(P, cam["az"], cam["el"], cam["dist"], cam["roll"])
    px = np.round(x * p[4] * F + p[5] * F).astype(np.int32); py = np.round(-y * p[4] * F + p[6] * F).astype(np.int32); ok = np.where((px >= 0) & (px < W) & (py >= 0) & (py < H))[0]
    o = ok[np.argsort(-z[ok], kind="stable")]; idx = np.full((H, W), -1, np.int64); idx[py[o], px[o]] = o; m = idx >= 0; m = ndi.binary_closing(m, iterations=1)
    iou = (m & amask).sum() / max((m | amask).sum(), 1); mc = np.full((H, W), -1, np.int8); hit = idx >= 0; mc[hit] = Kc[idx[hit]]
    ci = []
    for c in (0, 1, 2):
        a = mc == c; b = (pcl == c) & amask; ci.append((a & b).sum() / max((a | b).sum(), 1))
    sc = iou + 0.5 * np.mean(ci)
    return (sc, iou, ci) if ret else sc
# initial scale/offset from bounding boxes
p0 = [300.0, 15.0, -1.0, 3.0, 1.0, 0.0, 0.0]
x, y, _ = project(P, 300, 15, 3.0, -1.0); ys, xs = np.where(pic[..., 3] > 127)
s0 = 0.5 * ((xs.max() - xs.min()) / (x.max() - x.min()) + (ys.max() - ys.min()) / (y.max() - y.min())); p0[4] = s0
p0[5] = (xs.max() + xs.min()) / 2 - (x.max() + x.min()) / 2 * s0; p0[6] = (ys.max() + ys.min()) / 2 + (y.max() + y.min()) / 2 * s0
best = (-1, None); t0 = time.time()
REF = os.path.exists(R15 + '/hero_pose.json') and len(sys.argv) > 1
if REF:
    j = json.load(open(R15 + '/hero_pose.json')); p0 = [j[k] for k in ('az', 'el', 'roll', 'dist', 's', 'cx', 'cy')]
for az in ([p0[0]] if REF else range(270, 331, 10)):
    for el in ([p0[1]] if REF else (0, 8, 16, 24)):
        pass
for az in ([p0[0]] if REF else range(270, 331, 10)):
    for el in ([p0[1]] if REF else (0, 8, 16, 24)):
        q = list(p0); q[0], q[1] = az, el; sc = score(q)
        if sc > best[0]: best = (sc, q)
print("grid", round(best[0], 3), best[1], round(time.time() - t0)); p = best[1]; cur = best[0]
steps = np.array([6, 4, 2, 0.4, 0.04 * p[4], 12, 12], float) * (0.25 if REF else 1); mult = [1, 1, 1, 1, 1, 1, 1]
for rnd in range(5):
    for it in range(4):
        imp = False
        for k in range(7):
            for sg in (1, -1):
                q = list(p); q[k] += sg * steps[k]
                if k == 3 and q[3] < 1.0: continue
                sc = score(q)
                if sc > cur + 1e-5: p, cur, imp = q, sc, True
        if not imp: break
    steps *= 0.5; print("round", rnd, round(cur, 4), np.round(p, 2).tolist(), round(time.time() - t0))
sc, iou, ci = score(p, True); print("final", sc, "iou", iou, "class iou teal/gold/white", np.round(ci, 3))
json.dump(dict(az=p[0], el=p[1], roll=p[2], dist=p[3], s=p[4], cx=p[5], cy=p[6], iou_lowres=float(iou), class_iou=[float(c) for c in ci]), open(R15 + "/hero_pose.json", "w"), indent=1)
