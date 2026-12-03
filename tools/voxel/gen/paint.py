"""paint.py SHELL.npz CUT.png WORKDIR SPECIES [--colours 16]
Fill a voxel shell, fit an orthographic camera to the cut-out reference picture, carve away cells that fall outside
its silhouette, project the picture's colours onto the cells it sees, mirror them onto the far flank, spread into
what neither sees, snap to a palette, and write a vox part (x right, y up, z back, faces -z)."""
import sys, json, math, pathlib, numpy as np
from PIL import Image
from scipy import ndimage as ndi
shellp, cutp, work, species = sys.argv[1:5]
K = int(sys.argv[sys.argv.index("--colours")+1]) if "--colours" in sys.argv else 16
sh = np.load(shellp)["shell"]
ext = ndi.label(~sh)[0]; solid = ext != ext[0, 0, 0]
# Blender grid (xb, yb, zb up; head at +xb) -> creature cells: x = -yb, y = zb, z = -xb
G = solid.transpose(1, 2, 0)[::-1, :, ::-1].copy()         # [x, y, z]
cut = np.asarray(Image.open(cutp).convert("RGBA")); M = cut[..., 3] > 127
ys, xs = np.where(M); cut = cut[ys.min():ys.max()+1, xs.min():xs.max()+1]; M = cut[..., 3] > 127
mh, mw = M.shape

def project(P, az, el):
    """camera on the creature's front-right when az in 90..180 (as tools/voxel/preview.py): returns u (right), v (up), depth"""
    a, e = math.radians(az), math.radians(el)
    f = np.array([math.sin(a)*math.cos(e), math.sin(e), math.cos(a)*math.cos(e)])   # from target towards the eye
    r = np.cross([0, 1, 0], f); r /= np.linalg.norm(r); u = np.cross(f, r)
    return P @ r, P @ u, P @ f

def fit(P, az, el, res=96):
    u, v, d = project(P, az, el)
    s = (res-1) / max(u.max()-u.min(), 1e-6) if (u.max()-u.min())/(v.max()-v.min()) > mw/mh else None
    sv = (res*mh/mw - 1) / (v.max()-v.min())
    su = (res-1) / (u.max()-u.min())
    return u, v, d, su, sv

def sil_iou(P, az, el, res=120):
    u, v, d = project(P, az, el)
    hh = max(8, round(res*mh/mw))
    iu = np.clip(((u-u.min())/(u.max()-u.min())*(res-1)).round().astype(int), 0, res-1)
    iv = np.clip(((v.max()-v)/(v.max()-v.min())*(hh-1)).round().astype(int), 0, hh-1)
    S = np.zeros((hh, res), bool); S[iv, iu] = True; S = ndi.binary_closing(S, iterations=1)
    T = np.asarray(Image.fromarray((M*255).astype(np.uint8)).resize((res, hh), Image.BOX)) > 127
    return (S & T).sum() / max((S | T).sum(), 1)

def cells_of(G):
    P = np.argwhere(G).astype(np.float64); P -= [G.shape[0]/2, 0, G.shape[2]/2]; return P

best = None
for flip in (False, True):                 # which way the creature faces in the picture
    for az in range(0, 360, 10):
        for el in (5, 15, 25):
            P = cells_of(G)
            s = sil_iou(P, az, el)
            if best is None or s > best[0]: best = (s, az, el)
s0, az0, el0 = best
for az in range(az0-8, az0+9, 2):
    for el in range(max(0, el0-8), el0+9, 2):
        s = sil_iou(cells_of(G), az, el)
        if s > best[0]: best = (s, az, el)
s, az, el = best; print("camera az %d el %d  silhouette IoU %.3f" % (az, el, s))

def raster(P, res_h):
    u, v, d = project(P, az, el)
    rw = max(8, round(res_h*mw/mh))
    iu = np.clip(((u-u.min())/(u.max()-u.min())*(rw-1)).round().astype(int), 0, rw-1)
    iv = np.clip(((v.max()-v)/(v.max()-v.min())*(res_h-1)).round().astype(int), 0, res_h-1)
    return iu, iv, d, rw

# carve: two passes, dropping cells that land outside the reference silhouette (grown by one cell)
for _ in range(2):
    idx = np.argwhere(G); P = idx.astype(np.float64) - [G.shape[0]/2, 0, G.shape[2]/2]
    iu, iv, d, rw = raster(P, 200)
    T = np.asarray(Image.fromarray((M*255).astype(np.uint8)).resize((rw, 200), Image.BOX)) > 100
    T = ndi.binary_dilation(T, iterations=3)
    keep = T[iv, iu]
    G[tuple(idx[~keep].T)] = False
    lab, n = ndi.label(G)
    if n > 1:
        sizes = ndi.sum(G, lab, range(1, n+1)); G = lab == (1 + int(np.argmax(sizes)))
print("cells after carve", int(G.sum()))

# colour: z-buffer the cells at the picture's own resolution, nearest cell per pixel wins
idx = np.argwhere(G); P = idx.astype(np.float64) - [G.shape[0]/2, 0, G.shape[2]/2]
RES = 220
iu, iv, d, rw = raster(P, RES)
pic = np.asarray(Image.fromarray(cut).convert("RGB").resize((rw, RES), Image.LANCZOS)).astype(np.float64)
Tm = np.asarray(Image.fromarray((M*255).astype(np.uint8)).resize((rw, RES), Image.BOX)) > 127
zb = np.full((RES, rw), -1e9); who = np.full((RES, rw), -1)
order = np.argsort(d)
zb[iv[order], iu[order]] = d[order]; who[iv[order], iu[order]] = order
# a cell is painted from the picture when it faces the camera and nothing sits more than three cells in front of it
a_, e_ = math.radians(az), math.radians(el)
fdir = np.array([math.sin(a_)*math.cos(e_), math.sin(e_), math.cos(a_)*math.cos(e_)])
occ = ndi.gaussian_filter(G.astype(np.float64), 1.2)
gx, gy, gz = np.gradient(occ)
nrm = -np.stack([gx, gy, gz], -1)[tuple(idx.T)]
nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-6)
zc = ndi.maximum_filter(zb, size=3)
seen = ((zc[iv, iu] - d) < 3.0) & ((nrm @ fdir) > 0.05) & Tm[iv, iu]
col = np.zeros((len(idx), 3)); has = np.zeros(len(idx), bool)
col[seen] = pic[iv[seen], iu[seen]]; has[seen] = True
C = np.zeros(G.shape + (3,)); H = np.zeros(G.shape, bool)
C[tuple(idx.T)] = col; H[tuple(idx.T)] = has
# mirror across the creature's middle (x) onto cells the camera cannot see
Cm = C[::-1]; Hm = H[::-1]
take = G & ~H & Hm; C[take] = Cm[take]; H |= take
# spread into the rest (back, underside) from the nearest painted cell
dist, (ix, iy, iz) = ndi.distance_transform_edt(~H, return_indices=True)
rest = G & ~H; C[rest] = C[ix[rest], iy[rest], iz[rest]]
# palette
surf = G & ~ndi.binary_erosion(G)
pix = C[surf]; rng = np.random.default_rng(5); cen = pix[rng.choice(len(pix), K, replace=False)].copy()
for _ in range(30):
    lab = ((pix[:, None]-cen[None])**2).sum(2).argmin(1)
    for k in range(K):
        if (lab == k).any(): cen[k] = pix[lab == k].mean(0)
hexes = ["%02X%02X%02X" % tuple(c.round().astype(int)) for c in cen]
out = []
sidx = np.argwhere(surf | (G & ~ndi.binary_erosion(G, iterations=2)))
lab = ((C[tuple(sidx.T)][:, None]-cen[None])**2).sum(2).argmin(1)
for (x, y, z), k in zip(sidx, lab): out.append([int(x - G.shape[0]//2), int(y), int(z - G.shape[2]//2), hexes[k]])
ymin = min(c[1] for c in out)
for c in out: c[1] -= ymin
w = pathlib.Path(work); (w/"parts").mkdir(parents=True, exist_ok=True)
for f in (w/"parts").glob("*.json"): f.unlink()
json.dump({"name": "body", "mover": False, "pivot": None, "cells": out, "glow": []}, open(w/"parts"/"body.json", "w"))
json.dump({"id": species, "cell": 0.0625, "tier": "Epic", "palette": {f"c{k}": h for k, h in enumerate(hexes)}, "views": {"bench": [round(math.sin(math.radians(az))*math.cos(math.radians(el)), 3), round(math.sin(math.radians(el)), 3), round(math.cos(math.radians(az))*math.cos(math.radians(el)), 3)]}, "lit": ["bench"], "camera": {"az": az, "el": el}}, open(w/"spec.json", "w"), indent=1)
print("part cells", len(out), "palette", hexes)
