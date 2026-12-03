"""round 15 step 4a: orthographic camera per turnaround figure on the UNBENT mesh by silhouette overlap -> round15/turn_fit.json (+ fit_overlay.jpg)"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, time
from scipy.signal import fftconvolve
from unbent_common import *
NAMES = ["front", "q3right", "side", "back", "q3left"]; NOM = {"front": 0, "q3right": 315, "side": 90, "back": 180, "q3left": 45}
tb = texel_table(); P = tb["P"][::12].astype(np.float64)
def sil(P, az, el, s, cx, cy, W, H):
    x, y, _ = project(P, az, el, None, 0.0); px = np.round(x * s + cx).astype(int); py = np.round(-y * s + cy).astype(int)
    m = np.zeros((H, W), bool); ok = (px >= 0) & (px < W) & (py >= 0) & (py < H); m[py[ok], px[ok]] = True
    return ndi.binary_fill_holes(ndi.binary_closing(m, iterations=2))
def fit_view(n, mask2, rng_az=25):
    H2, W2 = mask2.shape; pad = 60; CH, CW = H2 + 2 * pad, W2 + 2 * pad
    F = np.zeros((CH, CW), bool); F[pad:pad + H2, pad:pad + W2] = mask2; Ff = F.astype(np.float32); fa = F.sum()
    ys, xs = np.where(mask2); fh = ys.max() - ys.min() + 1; fw = xs.max() - xs.min() + 1; best = (-1,)
    for az in np.arange(NOM[n] - rng_az, NOM[n] + rng_az + 1, 5):
        for el in (-5, 0, 5, 10, 15, 20):
            x, y, _ = project(P, az % 360, el, None, 0.0); mw, mh = x.max() - x.min(), y.max() - y.min()
            s0 = 0.5 * (fh / mh + fw / mw) if n not in ("front", "back") else fh / mh
            for k in (0.85, 0.9, 0.95, 1.0, 1.05, 1.1, 1.15):
                s = s0 * k; px = np.round((x - x.mean()) * s + CW / 2).astype(int); py = np.round(-(y - y.mean()) * s + CH / 2).astype(int)
                ok = (px >= 0) & (px < CW) & (py >= 0) & (py < CH)
                if ok.mean() < 0.999: continue
                M = np.zeros((CH, CW), bool); M[py[ok], px[ok]] = True; M = ndi.binary_fill_holes(ndi.binary_closing(M, iterations=1)); ma = M.sum()
                cc = fftconvolve(Ff, M[::-1, ::-1].astype(np.float32), mode="same"); iy, ix = np.unravel_index(np.argmax(cc), cc.shape); inter = cc[iy, ix]; iou = inter / (fa + ma - inter + 1e-9)
                score = iou - 0.002 * abs(((az - NOM[n] + 180) % 360) - 180)
                if score > best[0]: best = (score, az % 360, el, s, (x.mean(), y.mean()), CW / 2 + (ix - CW // 2) - pad, CH / 2 + (iy - CH // 2) - pad)
    _, az, el, s, (mx, my), cx, cy = best
    return dict(az=float(az), el=float(el), s=float(s) * 2, ox=float(cx - mx * s) * 2, oy=float(cy + my * s) * 2)
res = {}; tiles = []
for n in NAMES:
    t0 = time.time(); im = np.array(Image.open(f"{R14}/turn_{n}.png")); fig, m = im[..., :3], im[..., 3] > 127
    m2 = np.array(Image.fromarray((m * 255).astype(np.uint8)).resize((m.shape[1] // 2, m.shape[0] // 2), Image.LANCZOS)) > 127
    r = fit_view(n, m2); H4, W4 = m.shape; mm = sil(P, r["az"], r["el"], r["s"], r["ox"], r["oy"], W4, H4); r["iou"] = float((mm & m).sum() / (mm | m).sum()); res[n] = r
    print(n, {k: round(v, 3) for k, v in r.items()}, round(time.time() - t0), flush=True)
    ov = fig.copy().astype(float); ov[mm & ~m] = ov[mm & ~m] * 0.3 + np.array([255, 0, 0]) * 0.7; ov[m & ~mm] = ov[m & ~mm] * 0.3 + np.array([0, 0, 255]) * 0.7
    tiles.append(np.array(Image.fromarray(ov.astype(np.uint8)).resize((W4 // 2, H4 // 2))))
json.dump(res, open(R15 + "/turn_fit.json", "w"), indent=1)
Hh = max(t.shape[0] for t in tiles); Image.fromarray(np.concatenate([np.pad(t, ((0, Hh - t.shape[0]), (0, 0), (0, 0)), constant_values=255) for t in tiles], 1)).save(SCR + "/fit_overlay.jpg", quality=85)
