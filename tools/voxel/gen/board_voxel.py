"""Cube model from a board's four orthographic figures (front, right side, back, left side): silhouettes carve the volume, each figure paints the
cubes it sees first. python3 -I board_voxel.py BOARD.png OUTDIR N front:x0,y0,x1,y1 right:... back:... left:... [round=EXP] [pal=K]
Optional flags (defaults reproduce the original): bg=28 (background colour distance; 9 for white aliens) keep=0.02 (small-part filter: parts under this share of the biggest are dropped; lower keeps more) left=mirror (left figure = mirror of the right; also used when no left: box is given) fxkey=1 (drop pink ring / yellow stars / white-blue glints from the outline, fill holes) plan=EXP (round the plan of every layer for runs wider than 6 cubes; thin runs untouched) drop=x0,y0,x1,y1@view (repeatable; erase a box in that figure's cut pixel coordinates before carving) order=back,front,right,left (paint priority: first listed wins a cube) sharp=1 (cube colour = mode of its figure pixels, not median)
N = cubes of height. Writes OUTDIR/view_<name>.png (cut figures), cubes.npz (occ, rgb), mesh.npz (V, UV, tex) for recolor_views.py."""
import sys, os, numpy as np
from PIL import Image
from scipy import ndimage as ndi
board, out, N = sys.argv[1], sys.argv[2], int(sys.argv[3]); os.makedirs(out, exist_ok=True)
args = dict(a.split(":") for a in sys.argv[4:] if ":" in a); EXP = float(next((a.split("=")[1] for a in sys.argv[4:] if a.startswith("round=")), 0))
def opt(k, d=None): return next((a.split("=", 1)[1] for a in sys.argv[4:] if a.startswith(k + "=")), d)
BG = float(opt("bg", 28)); KEEP = float(opt("keep", os.environ.get("KEEP", 0.02))); FXKEY = bool(opt("fxkey") or os.environ.get("FX")); PLAN = float(opt("plan", 0)); SHARP = bool(opt("sharp"))
DROP = [a.split("=", 1)[1].split("@") for a in sys.argv[4:] if a.startswith("drop=")]
B = np.array(Image.open(board).convert("RGB")).astype(int)
def cut(box):
    x0, y0, x1, y1 = [int(v) for v in box.split(",")]; c = B[y0:y1, x0:x1]; bg = np.median(np.concatenate([c[0], c[-1], c[:, 0], c[:, -1]]), 0)
    near = np.sqrt(((c - bg) ** 2).sum(-1)) < BG; lab, k = ndi.label(near); edge = set(lab[0]) | set(lab[-1]) | set(lab[:, 0]) | set(lab[:, -1])
    fg = ~np.isin(lab, [e for e in edge if e])
    if FXKEY:   # drop pink ring / yellow stars / white-blue glints from the outline, then fill interior holes (eyes stay)
        r_, g_, b_ = c[..., 0], c[..., 1], c[..., 2]
        fx = ((r_ > 225) & (b_ > 190)) | ((r_ > 225) & (g_ > 160) & (b_ < 150)) | ((r_ + g_ + b_) > 690)
        core = fg & ~fx; core = ndi.binary_opening(core, iterations=2); l3, k3 = ndi.label(core)
        if k3 > 1: s3 = ndi.sum(core, l3, range(1, k3 + 1)); core = l3 == (1 + int(np.argmax(s3)))
        fg = ndi.binary_fill_holes(ndi.binary_closing(core, iterations=3))
    fg = ndi.binary_opening(fg, iterations=1); l2, k2 = ndi.label(fg)
    if k2 > 1: s = ndi.sum(fg, l2, range(1, k2 + 1)); fg = np.isin(l2, [i + 1 for i, v in enumerate(s) if v > KEEP * s.max()])
    # the soft grey ground shadow under the feet is not the creature
    cf = c / 255.0; sat = (cf.max(-1) - cf.min(-1)) / (cf.max(-1) + 1e-6); ys = np.nonzero(fg.any(1))[0]; low = np.arange(fg.shape[0])[:, None] > ys[0] + 0.9 * (ys[-1] - ys[0])
    fg &= ~(low & (sat < 0.18) & (cf.max(-1) > 0.45)); fg = ndi.binary_opening(fg, iterations=1)
    return crop(c, fg)
def crop(c, fg):
    ys, xs = np.nonzero(fg); return c[ys.min():ys.max() + 1, xs.min():xs.max() + 1], fg[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
V = {}
for n in ("front", "right", "back", "left"):
    if n == "left" and ("left" not in args or opt("left") == "mirror"): c, m = V["right"][0][:, ::-1], V["right"][1][:, ::-1]
    else: c, m = cut(args[n])
    dr = [d for d in DROP if d[1] == n]
    if dr:
        m = m.copy()
        for d, _ in dr: x0, y0, x1, y1 = [int(v) for v in d.split(",")]; m[y0:y1, x0:x1] = False
        c, m = crop(c, m)
    V[n] = (c, m); Image.fromarray(np.dstack([c.astype(np.uint8), (m * 255).astype(np.uint8)]), "RGBA").save(f"{out}/view_{n}.png")
def grid(c, m, w, h):   # cell = occupied when over 45% covered; colour = median of its figure pixels
    H, W = m.shape; occ = np.zeros((h, w), bool); col = np.zeros((h, w, 3))
    for j in range(h):
        for i in range(w):
            ys = slice(int(j * H / h), max(int((j + 1) * H / h), int(j * H / h) + 1)); xs = slice(int(i * W / w), max(int((i + 1) * W / w), int(i * W / w) + 1)); mm = m[ys, xs]
            if mm.mean() > 0.45:
                occ[j, i] = True; px = c[ys, xs][mm]
                if SHARP:   # mode of the quantised colours, then the mean of the pixels in that bin
                    q = (px // 16); key = q[:, 0] * 256 + q[:, 1] * 16 + q[:, 2]; vals, cnt = np.unique(key, return_counts=True); px = px[key == vals[np.argmax(cnt)]]; col[j, i] = px.mean(0)
                else: col[j, i] = np.median(px, 0)
    return occ, col
# one cube size for all four figures: heights are scaled to N, widths follow each figure's own aspect, front/back and the two sides averaged
wx = int(round(N * np.mean([V[n][1].shape[1] / V[n][1].shape[0] for n in ("front", "back")]))); wy = int(round(N * np.mean([V[n][1].shape[1] / V[n][1].shape[0] for n in ("right", "left")])))
G = {n: grid(*V[n], wx if n in ("front", "back") else wy, N) for n in V}
F, R, Bk, L = (G[n][0] for n in ("front", "right", "back", "left"))
# axes: x = creature's left-right as the front figure shows it (image x), y = depth with the face at y = 0, z = up (row 0 on top)
# right-side figure: the creature faces image-left, so image x = y. left-side figure: faces image-right, so image x = wy-1-y. back figure: image x = wx-1-x
fx = F | Bk[:, ::-1]; sy = R | L[:, ::-1]
occ = fx[:, :, None] & sy[:, None, :]          # [z, x, y]
if EXP:   # round the plan of each layer whose front and side rows are single runs: a superellipse between the two widths
    for z in range(N):
        xs = np.nonzero(fx[z])[0]; ys = np.nonzero(sy[z])[0]
        if len(xs) < 4 or len(ys) < 4 or (np.diff(xs) > 1).any() or (np.diff(ys) > 1).any(): continue
        cx, ax = (xs[0] + xs[-1]) / 2, (xs[-1] - xs[0] + 1) / 2; cy, ay = (ys[0] + ys[-1]) / 2, (ys[-1] - ys[0] + 1) / 2
        X, Y = np.meshgrid(np.arange(wx), np.arange(wy), indexing="ij"); occ[z] &= (np.abs((X - cx) / ax) ** EXP + np.abs((Y - cy) / ay) ** EXP) <= 1.0
if PLAN:   # every layer: close gaps of up to 2 cubes, then superellipse each pair of x-run and y-run that are both wider than 6 cubes; thin runs are left alone
    def runs(row):
        r = ndi.binary_closing(np.pad(row, 3), structure=np.ones(3), iterations=1)[3:-3] | row; l, k = ndi.label(r); return [np.nonzero(l == i)[0] for i in range(1, k + 1)]
    X, Y = np.meshgrid(np.arange(wx), np.arange(wy), indexing="ij")
    for z in range(N):
        for rx in runs(fx[z]):
            for ry in runs(sy[z]):
                if len(rx) <= 6 or len(ry) <= 6: continue
                cx, ax = (rx[0] + rx[-1]) / 2, len(rx) / 2; cy, ay = (ry[0] + ry[-1]) / 2, len(ry) / 2
                inr = (X >= rx[0]) & (X <= rx[-1]) & (Y >= ry[0]) & (Y <= ry[-1]); occ[z] &= ~inr | ((np.abs((X - cx) / ax) ** PLAN + np.abs((Y - cy) / ay) ** PLAN) <= 1.0)
rgb = np.full(occ.shape + (3,), -1.0)
def paint(view, ax, first, flipx):   # each figure paints the first cube its ray meets
    col = G[view][1]
    for z in range(N):
        for u in range(occ.shape[1] if ax == 2 else occ.shape[2]):
            line = occ[z, u, :] if ax == 2 else occ[z, :, u]; idx = np.nonzero(line)[0]
            if not len(idx): continue
            k = idx[0] if first else idx[-1]; iu = (col.shape[1] - 1 - u) if flipx else u
            if not G[view][0][z, iu]: continue
            tgt = (z, u, k) if ax == 2 else (z, k, u)
            if rgb[tgt][0] < 0: rgb[tgt] = col[z, iu]
# sides look along x: the right-side figure sees the creature's right flank. In the front figure the creature's right is at image-left (x = 0)
PA = dict(front=(2, True, False), right=(1, True, False), left=(1, False, True), back=(2, False, True))
for v in opt("order", "front,right,left,back").split(","): paint(v, *PA[v])   # order=back,front,right,left lets the back figure win conflicts
done = rgb[..., 0] >= 0; todo = occ & ~done
if todo.any():
    from scipy.spatial import cKDTree
    P = np.argwhere(occ & done); _, i = cKDTree(P).query(np.argwhere(todo)); rgb[todo] = rgb[tuple(P[i].T)]
K = int(next((a.split("=")[1] for a in sys.argv[4:] if a.startswith("pal=")), 0))
if K:   # a small palette, as a block build has: cluster the cube colours and snap each cube to its cluster's median
    from scipy.cluster.vq import kmeans2
    c = rgb[occ]; np.random.seed(1); cen, lab = kmeans2(c, K, minit="++", iter=30)
    for k in range(K):
        if (lab == k).any(): cen[k] = np.median(c[lab == k], 0)
    rgb[occ] = cen[lab]
np.savez_compressed(f"{out}/cubes.npz", occ=occ, rgb=rgb.astype(np.uint8))
# exposed faces to triangles; texture = one texel per cube colour
cols, inv = np.unique(rgb[occ].astype(np.uint8), axis=0, return_inverse=True); tw = 64; th = (len(cols) + tw - 1) // tw; tex = np.zeros((th, tw, 3), np.uint8); tex.reshape(-1, 3)[:len(cols)] = cols
cid = np.full(occ.shape, -1); cid[occ] = inv; P = np.pad(occ, 1); tris, uvs = [], []
D = [((0, 0, 1), [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)]), ((0, 0, -1), [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)]), ((1, 0, 0), [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)]),
     ((-1, 0, 0), [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)]), ((0, 1, 0), [(0, 1, 0), (0, 1, 1), (1, 1, 1), (1, 1, 0)]), ((0, -1, 0), [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)])]
s = 1.0 / N
for z, x, y in np.argwhere(occ):
    for (dx, dy, dz), q in D:   # world: X = x, Y = y (face at -y side), Z = up = N-1-z
        if P[z - dz + 1, x + dx + 1, y + dy + 1]: continue
        w = [((x + a) * s - wx * s / 2, (y + b) * s - wy * s / 2, (N - 1 - z + c) * s) for a, b, c in q]; c = cid[z, x, y]; uv = ((c % tw + 0.5) / tw, 1 - (c // tw + 0.5) / th)
        tris += [[w[0], w[1], w[2]], [w[0], w[2], w[3]]]; uvs += [[uv] * 3, [uv] * 3]
np.savez_compressed(f"{out}/mesh.npz", V=np.array(tris), UV=np.array(uvs), tex=tex)
print("cubes", int(occ.sum()), "grid", wx, wy, N, "colours", len(cols), "tris", len(tris))
