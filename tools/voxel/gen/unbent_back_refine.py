"""round 15: finer silhouette fit of one turnaround figure (default back) around its coarse fit; updates round15/turn_fit.json. python3 -I unbent_back_refine.py [name]"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, time
from scipy.signal import fftconvolve
from unbent_common import *
name = sys.argv[1] if len(sys.argv) > 1 else "back"; fit = json.load(open(R15 + "/turn_fit.json")); r0 = fit[name]
tb = texel_table(); P = tb["P"][::12].astype(np.float64)
im = np.array(Image.open(f"{R14}/turn_{name}.png")); m = im[..., 3] > 127; m2 = np.array(Image.fromarray((m * 255).astype(np.uint8)).resize((m.shape[1] // 2, m.shape[0] // 2), Image.LANCZOS)) > 127
H2, W2 = m2.shape; pad = 60; CH, CW = H2 + 2 * pad, W2 + 2 * pad; F = np.zeros((CH, CW), bool); F[pad:pad + H2, pad:pad + W2] = m2; Ff = F.astype(np.float32); fa = F.sum(); best = (-1,)
for az in np.arange(r0["az"] - 8, r0["az"] + 8.1, 2):
    for el in np.arange(r0["el"] - 10, r0["el"] + 10.1, 2.5):
        x, y, _ = project(P, az, el, None, 0.0)
        for k in np.arange(0.9, 1.101, 0.02):
            s = r0["s"] / 2 * k; px = np.round((x - x.mean()) * s + CW / 2).astype(int); py = np.round(-(y - y.mean()) * s + CH / 2).astype(int); ok = (px >= 0) & (px < CW) & (py >= 0) & (py < CH)
            M = np.zeros((CH, CW), bool); M[py[ok], px[ok]] = True; M = ndi.binary_fill_holes(ndi.binary_closing(M, iterations=1)); ma = M.sum()
            cc = fftconvolve(Ff, M[::-1, ::-1].astype(np.float32), mode="same"); iy, ix = np.unravel_index(np.argmax(cc), cc.shape); iou = cc[iy, ix] / (fa + ma - cc[iy, ix] + 1e-9)
            if iou > best[0]: best = (iou, az, el, s, x.mean(), y.mean(), CW / 2 + (ix - CW // 2) - pad, CH / 2 + (iy - CH // 2) - pad)
iou, az, el, s, mx, my, cx, cy = best; print(name, "half-res iou", round(iou, 3), "az", az, "el", el, "s", round(s * 2, 1))
r = dict(az=float(az), el=float(el), s=float(s) * 2, ox=float(cx - mx * s) * 2, oy=float(cy + my * s) * 2)
x, y, _ = project(P, r["az"], r["el"], None, 0.0); px = np.round(x * r["s"] + r["ox"]).astype(int); py = np.round(-y * r["s"] + r["oy"]).astype(int); H4, W4 = m.shape; ok = (px >= 0) & (px < W4) & (py >= 0) & (py < H4)
mm = np.zeros((H4, W4), bool); mm[py[ok], px[ok]] = True; mm = ndi.binary_fill_holes(ndi.binary_closing(mm, iterations=2)); r["iou"] = float((mm & m).sum() / (mm | m).sum()); print("full-res iou", r["iou"], "was", r0["iou"])
if r["iou"] > r0["iou"]: fit[name] = r; json.dump(fit, open(R15 + "/turn_fit.json", "w"), indent=1)
