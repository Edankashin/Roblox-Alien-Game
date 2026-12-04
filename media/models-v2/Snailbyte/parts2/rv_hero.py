"""recolor_views.py copy whose hero panel uses elevation HERO_EL (default 22 degrees) so it can match the reference hero camera. Same arguments as recolor_views.py."""
"""The generator's own mesh, unbent, with its texture pulled to the reference palette, seen from the sheet's directions beside the sheet's figures.
python3 -I recolor_views.py MESH.npz PALETTE_HEX,HEX,... OUT_PREFIX STRENGTH name:az:FIGURE.png [name:az:FIGURE.png ...]
MESH.npz: V (n,3,3), UV (n,3,2), tex. Writes OUT_PREFIX_tex.png (recoloured texture) and OUT_PREFIX_views.jpg (figures above, model below)."""
import sys, os, numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'tools', 'voxel', 'gen'))
from zap_splat import project
from PIL import Image
m = np.load(sys.argv[1]); V, UV, tex = m["V"].astype(float), m["UV"].astype(float), m["tex"].astype(float)
pal = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in sys.argv[2].split(",")], float); out = sys.argv[3]; k = float(sys.argv[4]); views = [v.split(":") for v in sys.argv[5:]]
# pull each texel toward its nearest palette colour, judged on a brightened copy (the generator's texture is dull and dark)
t = tex.reshape(-1, 3); lo, hi = np.percentile(t, 1, 0), np.percentile(t, 99, 0); tn = np.clip((t - lo) / (hi - lo + 1e-6), 0, 1) * 255
near = np.empty_like(tn)
for a in range(0, len(tn), 200000):
    c = tn[a:a + 200000]; near[a:a + 200000] = pal[np.argmin(((c[:, None] - pal[None]) ** 2).sum(-1), 1)]
tex2 = ((1 - k) * tn + k * near).reshape(tex.shape).astype(np.uint8); Image.fromarray(tex2).save(out + "_tex.png")
TH, TW = tex2.shape[:2]; U = UV[..., 0] * TW; Vv = (1 - UV[..., 1]) * TH
n = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12
ctr = (V.reshape(-1, 3).min(0) + V.reshape(-1, 3).max(0)) / 2; size = np.ptp(V.reshape(-1, 3), 0).max(); W = 520
def render(az, el=5):
    X, Y, Z = project(V.reshape(-1, 3) - ctr, az, el); s = W * 0.9 / size; X = (X * s + W / 2).reshape(-1, 3); Y = (-Y * s + W / 2).reshape(-1, 3); Z = Z.reshape(-1, 3)
    A, E = np.radians(az - 35), np.radians(45); L = np.array([np.sin(A) * np.cos(E), -np.cos(A) * np.cos(E), np.sin(E)]); sh = 0.72 + 0.28 * np.clip(n @ L, 0, 1)
    zb = np.full((W, W), 1e9); img = np.full((W, W, 3), 255, np.uint8)
    for t_ in range(len(V)):
        x0, x1 = int(max(np.floor(X[t_].min()), 0)), int(min(np.ceil(X[t_].max()), W - 1)); y0, y1 = int(max(np.floor(Y[t_].min()), 0)), int(min(np.ceil(Y[t_].max()), W - 1))
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        den = (Y[t_, 1] - Y[t_, 2]) * (X[t_, 0] - X[t_, 2]) + (X[t_, 2] - X[t_, 1]) * (Y[t_, 0] - Y[t_, 2])
        if abs(den) < 1e-12: continue
        w0 = ((Y[t_, 1] - Y[t_, 2]) * (gx - X[t_, 2]) + (X[t_, 2] - X[t_, 1]) * (gy - Y[t_, 2])) / den; w1 = ((Y[t_, 2] - Y[t_, 0]) * (gx - X[t_, 2]) + (X[t_, 0] - X[t_, 2]) * (gy - Y[t_, 2])) / den; w2 = 1 - w0 - w1
        ins = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        if not ins.any(): continue
        zz = w0 * Z[t_, 0] + w1 * Z[t_, 1] + w2 * Z[t_, 2]; sub = zb[y0:y1 + 1, x0:x1 + 1]; win = ins & (zz < sub)
        if not win.any(): continue
        sub[win] = zz[win]; u = (w0 * U[t_, 0] + w1 * U[t_, 1] + w2 * U[t_, 2])[win]; v = (w0 * Vv[t_, 0] + w1 * Vv[t_, 1] + w2 * Vv[t_, 2])[win]
        img[y0:y1 + 1, x0:x1 + 1][win] = np.clip(tex2[np.clip(v.astype(int), 0, TH - 1), np.clip(u.astype(int), 0, TW - 1)] * sh[t_], 0, 255)
    return Image.fromarray(img)
sheet = Image.new("RGB", (W * len(views), W * 2), (255, 255, 255))
for i, (name, az, fig) in enumerate(views):
    f = Image.open(fig).convert("RGBA"); f.thumbnail((W - 20, W - 20)); sheet.paste(f, (W * i + (W - f.width) // 2, (W - f.height) // 2), f)
    sheet.paste(render(float(az), float(os.environ.get('HERO_EL', 22)) if name=='hero' else 5), (W * i, W))
sheet.save(out + "_views.jpg", quality=88)
