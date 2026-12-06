"""Turn a textured generated model (media/models-v2/ID/DIR/textured.glb, Y up, front +Z) into coloured surface points in the depth guide's frame (Z up, front -Y):
DIR/points.npz (P float32 Nx3, C uint8 Nx3). hull_cubes.py T3D=DIR reads it as the colour of faces no board figure looks straight at (tops, bottoms, slopes).
VENV_PYTHON tools/voxel/gen/t3d_prep.py ID [DIR=t3d] [TURN=0] [N=600000]
Flat sheets the generator adds under or behind the figure (a ground or backdrop plane) are dropped: connected pieces whose thinnest extent is under 3% of their widest and that are large."""
import sys, os, numpy as np, trimesh
from PIL import Image
ID = sys.argv[1]; DIR = sys.argv[2] if len(sys.argv) > 2 else "t3d"; TURN = int(sys.argv[3]) if len(sys.argv) > 3 else 0; N = int(sys.argv[4]) if len(sys.argv) > 4 else 600000
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "media", "models-v2", ID, DIR)
m = trimesh.load(os.path.join(D, "textured.glb"), force="mesh", process=False)
v = np.asarray(m.vertices, float); f = np.asarray(m.faces); uv = np.asarray(m.visual.uv, float)
mat = m.visual.material; img = getattr(mat, "baseColorTexture", None) or getattr(mat, "image", None); tex = np.asarray(img.convert("RGB")); th, tw = tex.shape[:2]
# connected pieces by shared positions (UV seams split vertices, so weld on rounded positions first)
_, inv = np.unique(np.round(v, 5), axis=0, return_inverse=True); inv = inv.ravel(); fw = inv[f]
from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
e = np.concatenate([fw[:, [0, 1]], fw[:, [1, 2]]]); n = inv.max() + 1; nc, lab = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), directed=False); fl = lab[fw[:, 0]]
full = np.ptp(v, 0).max(); keep = np.ones(len(f), bool); dropped = 0
for c in np.unique(fl):
    sel = fl == c; pts = v[f[sel]].reshape(-1, 3); ext = np.sort(np.ptp(pts, 0))
    if ext[2] > 0.4 * full and ext[0] < 0.03 * ext[2]: keep[sel] = False; dropped += 1
    elif sel.sum() < 30: keep[sel] = False
f = f[keep]
# a ground slab fused to the feet: everything in the lowest 5% of the height, when that band reaches well outside the body's footprint higher up
tri = v[f]; cen = tri.mean(1); nr = np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]); nr /= np.linalg.norm(nr, axis=1, keepdims=True) + 1e-12
y0 = v[np.unique(f)][:, 1].min(); hgt = np.ptp(v[np.unique(f)][:, 1]); low = cen[:, 1] < y0 + 0.05 * hgt; body = cen[cen[:, 1] > y0 + 0.1 * hgt]
if low.any() and len(body):
    lo_ = body[:, [0, 2]].min(0); hi_ = body[:, [0, 2]].max(0); gx = cen[low][:, [0, 2]]; outside = ((gx < lo_ - 0.03 * hgt) | (gx > hi_ + 0.03 * hgt)).any(1).mean()
    if outside > 0.15: f = f[~low]; dropped += 1
tri = v[f]; area = np.linalg.norm(np.cross(tri[:, 1] - tri[:, 0], tri[:, 2] - tri[:, 0]), axis=1); rng = np.random.default_rng(0); fi = rng.choice(len(f), N, p=area / area.sum())
r1 = np.sqrt(rng.random(N)); r2 = rng.random(N); b = np.stack([1 - r1, r1 * (1 - r2), r1 * r2], 1)
P = (tri[fi] * b[:, :, None]).sum(1); U = (uv[f[fi]] * b[:, :, None]).sum(1)
C = tex[np.clip(((1 - U[:, 1]) * th).astype(int), 0, th - 1), np.clip((U[:, 0] * tw).astype(int), 0, tw - 1)]
w = np.stack([P[:, 0], -P[:, 2], P[:, 1]], 1)
for _ in range(TURN % 4): w = np.stack([-w[:, 1], w[:, 0], w[:, 2]], 1)
w -= (w.min(0) + w.max(0)) / 2; w[:, 2] -= w[:, 2].min()
np.savez_compressed(os.path.join(D, "points.npz"), P=w.astype(np.float32), C=C.astype(np.uint8)); print(ID, "points", len(w), "sheets dropped", dropped, "extent", np.ptp(w, 0).round(3))
