"""Numpy look of a baked model at the fitted pose beside the reference (no Blender).
python3 -I preview_front.py ROUND_DIR REF.jpg REF_MASK.png BAKE_PREFIX [OUT.jpg]"""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project
from PIL import Image
rd, refp, maskp, pre = sys.argv[1:5]; out = sys.argv[5] if len(sys.argv) > 5 else pre + "_front.jpg"
pose = json.load(open(f"{rd}/pose_full.json")); az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; box = (pose["cx"], pose["cy"], pose["s"])
ref = np.array(Image.open(refp).convert("RGB")); R = np.array(Image.open(maskp).convert("L")) > 127; S = ref.shape[0]; SS = 2; W = S * SS
d = np.load(pre + ".npz"); V, UV = d["V"], d["UV"]; tex = np.array(Image.open(pre + "_tex.png").convert("RGB")); TH, TW = tex.shape[:2]
X, Y, Z = project(V.reshape(-1, 3), az, el, dist, roll); X = ((X * box[2] + box[0]) * SS).reshape(-1, 3); Y = ((-Y * box[2] + box[1]) * SS).reshape(-1, 3); Z = Z.reshape(-1, 3)
zb = np.full((W, W), 1e9); big = np.full((W, W, 3), 255, np.uint8); hit = np.zeros((W, W), bool)
U = UV[..., 0] * TW; Vv = (1 - UV[..., 1]) * TH
for t in range(len(V)):
    x0, x1 = int(max(np.floor(X[t].min()), 0)), int(min(np.ceil(X[t].max()), W - 1)); y0, y1 = int(max(np.floor(Y[t].min()), 0)), int(min(np.ceil(Y[t].max()), W - 1))
    if x1 < x0 or y1 < y0: continue
    gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
    den = (Y[t, 1] - Y[t, 2]) * (X[t, 0] - X[t, 2]) + (X[t, 2] - X[t, 1]) * (Y[t, 0] - Y[t, 2])
    if abs(den) < 1e-12: continue
    w0 = ((Y[t, 1] - Y[t, 2]) * (gx - X[t, 2]) + (X[t, 2] - X[t, 1]) * (gy - Y[t, 2])) / den; w1 = ((Y[t, 2] - Y[t, 0]) * (gx - X[t, 2]) + (X[t, 0] - X[t, 2]) * (gy - Y[t, 2])) / den; w2 = 1 - w0 - w1
    ins = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
    if not ins.any(): continue
    zz = w0 * Z[t, 0] + w1 * Z[t, 1] + w2 * Z[t, 2]; sub = zb[y0:y1 + 1, x0:x1 + 1]; win = ins & (zz < sub)
    if not win.any(): continue
    sub[win] = zz[win]; u = (w0 * U[t, 0] + w1 * U[t, 1] + w2 * U[t, 2])[win]; v = (w0 * Vv[t, 0] + w1 * Vv[t, 1] + w2 * Vv[t, 2])[win]
    big[y0:y1 + 1, x0:x1 + 1][win] = tex[np.clip(v.astype(int), 0, TH - 1), np.clip(u.astype(int), 0, TW - 1)]; hit[y0:y1 + 1, x0:x1 + 1][win] = True
img = np.array(Image.fromarray(big).resize((S, S), Image.LANCZOS)); mk = np.array(Image.fromarray((hit * 255).astype(np.uint8)).resize((S, S))) > 127
refw = ref.copy(); refw[~R] = 255; print("overlap %.3f" % ((mk & R).sum() / (mk | R).sum()))
Image.fromarray(np.concatenate([refw, img], 1)).save(out, quality=90)
