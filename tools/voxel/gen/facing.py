"""Which azimuth shows the generated model's front? The generator does not keep one facing, so the sheet has to ask.
python3 -I facing.py MESH.npz FRONT_FIGURE.png   -> prints the azimuth (0, 90, 180 or 270) whose view is closest to the figure.
Vertices are splatted with their texture colour at each quarter turn, cropped to the figure's box, and compared at 40 px
(coverage and colour together, so front and back, which share an outline, are told apart by colour)."""
import sys, os, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project
from PIL import Image
m = np.load(sys.argv[1]); V, UV, tex = m["V"].astype(float).reshape(-1, 3), m["UV"].astype(float).reshape(-1, 2), m["tex"].astype(float)[..., :3]
TH, TW = tex.shape[:2]; col = tex[np.clip(((1 - UV[:, 1]) * TH).astype(int), 0, TH - 1), np.clip((UV[:, 0] * TW).astype(int), 0, TW - 1)]
lo, hi = np.percentile(col, 1, 0), np.percentile(col, 99, 0); col = np.clip((col - lo) / (hi - lo + 1e-6), 0, 1)
N = 40
def norm(rgb, a):
    ys, xs = np.where(a > 0.5); im = Image.fromarray((np.dstack([rgb, a[..., None]]) * 255).astype(np.uint8), "RGBA").crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)).resize((N, N), Image.BILINEAR)
    return np.asarray(im, float) / 255
f = np.asarray(Image.open(sys.argv[2]).convert("RGBA"), float) / 255; F = norm(f[..., :3], f[..., 3])
ctr = (V.min(0) + V.max(0)) / 2; S = 160; s = S * 0.9 / np.ptp(V, 0).max(); best = None
for az in (0, 90, 180, 270):
    X, Y, Z = project(V - ctr, az, 5); px = np.clip((X * s + S / 2).astype(int), 0, S - 1); py = np.clip((-Y * s + S / 2).astype(int), 0, S - 1)
    o = np.argsort(-Z); rgb = np.zeros((S, S, 3)); a = np.zeros((S, S)); rgb[py[o], px[o]] = col[o]; a[py[o], px[o]] = 1   # far first, near last wins
    R = norm(rgb, a); w = F[..., 3] * R[..., 3]
    d = (((F[..., :3] - R[..., :3]) ** 2).sum(-1) * w).sum() / (w.sum() + 1e-6) + np.abs(F[..., 3] - R[..., 3]).mean()
    print("az %3d  diff %.4f" % (az, d), file=sys.stderr)
    if best is None or d < best[0]: best = (d, az)
print(best[1])
