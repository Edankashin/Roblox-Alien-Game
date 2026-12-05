"""Turn a board-baked mesh into the game's look: hard cubes on one grid, each cube one flat palette colour, exposed faces merged.
[SRC=bake4] [DST=cubes1] [TALL=80] [NCOL=40] python3 -I cube_bake.py ID
Reads media/models-v2/ID/SRC/baked.npz (V, UV), baked_tex.png, stats.json (view azimuths; the generator's models already sit square to the axes).
Writes media/models-v2/ID/DST/: cubes.npz (ijk, col, palette, size, origin), cubes_mesh.npz (V, Q, qc: merged quads), stats.json (cube and triangle counts)
and ID_cube_views.jpg: the board's figures on top, the SAME cube geometry below from front, right, back, left, 3/4 and top, equal framing, neutral light
(top face 1.0, sides 0.90 and 0.80, no effects). Cells are kept when at least MINPTS surface samples fall in them; the inside is filled; islands under 8 cells go."""
import sys, os, json, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from zap_splat import project
from zap_cubes import mesh
from scipy import ndimage as ndi
from PIL import Image
import cv2
ID = sys.argv[1]; SRC = os.environ.get("SRC", "bake4"); DST = os.environ.get("DST", "cubes1"); TALL = int(os.environ.get("TALL", "80")); NCOL = int(os.environ.get("NCOL", "40"))
MINPTS = int(os.environ.get("MINPTS", "3")); NS = int(os.environ.get("NS", "3000000"))
D = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(HERE))), "media", "models-v2", ID); OUT = os.path.join(D, DST); os.makedirs(OUT, exist_ok=True)
m = np.load(os.path.join(D, SRC, "baked.npz")); V = m["V"].astype(float); UV = m["UV"].astype(float)
tex = np.asarray(Image.open(os.path.join(D, SRC, "baked_tex.png")).convert("RGB")); TH, TW = tex.shape[:2]; st = json.load(open(os.path.join(D, SRC, "stats.json")))
# area-weighted surface samples with texture colour
rng = np.random.default_rng(0); ar = np.linalg.norm(np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]), axis=1) / 2
t = rng.choice(len(V), NS, p=ar / ar.sum()); r1 = np.sqrt(rng.random(NS)); r2 = rng.random(NS); w = np.stack([1 - r1, r1 * (1 - r2), r1 * r2], 1)
P = np.einsum("nk,nkc->nc", w, V[t]); uv = np.einsum("nk,nkc->nc", w, UV[t])
C = tex[np.clip(((1 - uv[:, 1]) * TH).astype(int), 0, TH - 1), np.clip((uv[:, 0] * TW).astype(int), 0, TW - 1)].astype(np.float32)
# palette from the baked colours (the board's own pixels), then every sample snapped to it
_, _, pal = cv2.kmeans(C[:: max(1, NS // 150000)], NCOL, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 30, 0.5), 3, cv2.KMEANS_PP_CENTERS)
cid = np.empty(NS, np.int32)
for a in range(0, NS, 400000): cid[a:a + 400000] = ((C[a:a + 400000, None] - pal[None]) ** 2).sum(-1).argmin(1)
z0, z1 = P[:, 2].min(), P[:, 2].max(); size = (z1 - z0) / TALL; origin = np.array([P[:, 0].min() - size, P[:, 1].min() - size, z0])
ij = np.floor((P - origin) / size).astype(int); sh = ij.max(0) + 2; flat = np.ravel_multi_index(ij.T, sh)
key = flat.astype(np.int64) * NCOL + cid; uk, cnt = np.unique(key, return_counts=True); cell = uk // NCOL; col = uk % NCOL
ucell, ci = np.unique(cell, return_inverse=True); tot = np.bincount(ci, weights=cnt); best = np.zeros(len(ucell), int); o = np.argsort(cnt); best[ci[o]] = col[o]
occ = np.zeros(sh, bool); colg = np.full(sh, -1, np.int16); ok = tot >= MINPTS; occ.flat[ucell[ok]] = True; colg.flat[ucell[ok]] = best[ok]
pad = np.pad(occ, 1); lab, _ = ndi.label(~pad); filled = ~(lab == lab[0, 0, 0])[1:-1, 1:-1, 1:-1]; new = filled & ~occ
if new.any():
    _, idx = ndi.distance_transform_edt(~occ, return_indices=True); colg[new] = colg[tuple(i[new] for i in idx)]
occ = filled; lab, nl = ndi.label(occ, structure=np.ones((3, 3, 3))); sizes = ndi.sum(occ, lab, range(1, nl + 1)); occ &= np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= 8])
ijk = np.argwhere(occ); Vq, Q, qc = mesh(occ, colg, size, origin)
np.savez_compressed(os.path.join(OUT, "cubes.npz"), ijk=ijk, col=colg[occ], palette=pal.astype(np.uint8), size=size, origin=origin)
np.savez_compressed(os.path.join(OUT, "cubes_mesh.npz"), V=Vq, Q=Q, qc=qc, palette=pal.astype(np.uint8))
# ---- views of the same geometry
quad = Vq[Q]; nq = np.cross(quad[:, 1] - quad[:, 0], quad[:, 3] - quad[:, 0]); nq /= np.linalg.norm(nq, axis=1, keepdims=True) + 1e-12
if (nq * (quad.mean(1) - Vq.mean(0))).sum() < 0: nq = -nq          # orient outward on the whole
shade = np.where(np.abs(nq[:, 2]) > 0.5, np.where(nq[:, 2] > 0, 1.0, 0.7), np.where(np.abs(nq[:, 0]) > 0.5, 0.90, 0.80))
qcol = np.clip(pal[qc] * shade[:, None], 0, 255).astype(np.uint8); ctr = (Vq.min(0) + Vq.max(0)) / 2; ext = np.ptp(Vq, 0).max(); W = 520
def render(az, el):
    X, Y, Z = project(Vq - ctr, az, el); s = W * 0.9 / ext; X = X * s + W / 2; Y = -Y * s + W / 2
    img = np.full((W, W, 3), 255, np.uint8); zb = np.full((W, W), 1e9)
    for q in range(len(Q)):
        i = Q[q]; x, y, z = X[i], Y[i], Z[i]; x0, x1 = int(max(np.floor(x.min()), 0)), int(min(np.ceil(x.max()), W - 1)); y0, y1 = int(max(np.floor(y.min()), 0)), int(min(np.ceil(y.max()), W - 1))
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        for a, b, c in ((0, 1, 2), (0, 2, 3)):
            den = (y[b] - y[c]) * (x[a] - x[c]) + (x[c] - x[b]) * (y[a] - y[c])
            if abs(den) < 1e-12: continue
            w0 = ((y[b] - y[c]) * (gx - x[c]) + (x[c] - x[b]) * (gy - y[c])) / den; w1 = ((y[c] - y[a]) * (gx - x[c]) + (x[a] - x[c]) * (gy - y[c])) / den; w2 = 1 - w0 - w1
            ins = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
            if not ins.any(): continue
            zz = w0 * z[a] + w1 * z[b] + w2 * z[c]; sub = zb[y0:y1 + 1, x0:x1 + 1]; win = ins & (zz < sub)
            sub[win] = zz[win]; img[y0:y1 + 1, x0:x1 + 1][win] = qcol[q]
    return Image.fromarray(img)
v = st["views"]; cols = [("front", v["front"]["az"], v["front"]["el"], "gen_front.png"), ("right", v["right"]["az"], v["right"]["el"], "gen_right.png"), ("back", v["back"]["az"], v["back"]["el"], "gen_back.png"),
                         ("left", v["left"]["az"], v["left"]["el"], "gen_left.png"), ("hero", v["hero"]["az"], v["hero"]["el"], "hero.png"), ("top", v["front"]["az"], 89, None)]
sheet = Image.new("RGB", (W * len(cols), W * 2), (255, 255, 255))
for i, (name, az, el, fig) in enumerate(cols):
    if fig:
        f = Image.open(os.path.join(D, "board1", fig)).convert("RGBA"); f.thumbnail((W - 20, W - 20)); sheet.paste(f, (W * i + (W - f.width) // 2, (W - f.height) // 2), f)
    sheet.paste(render(az, el), (W * i, W))
sheet.save(os.path.join(OUT, ID + "_cube_views.jpg"), quality=90)
info = dict(source=SRC, cubes_tall=TALL, cube_edge=float(size), cubes=int(len(ijk)), grid=[int(x) for x in occ.shape], quads=int(len(Q)), triangles=int(len(Q) * 2), palette_colours=NCOL)
json.dump(info, open(os.path.join(OUT, "stats.json"), "w"), indent=1); print(ID, info)
