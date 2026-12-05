"""Turn a board-baked mesh into the game's look: hard cubes on one grid, each cube one flat palette colour, exposed faces merged.
[SRC=bake4] [DST=cubes1] [TALL=100] [NCOL=40] [DEN=2] [SAT=2] [PALFLAT=0.5] [MAJ=2 MAJN=1 GRP=22] [FACE=0.5] [ISL=0.005] [TOPFIX=0] [CLEAN=1] python3 -I cube_bake.py ID
Reads media/models-v2/ID/SRC/baked.npz (V, UV), baked_tex.png, stats.json (view azimuths; the generator's models already sit square to the axes).
Writes media/models-v2/ID/DST/: cubes.npz (ijk, col, palette, size, origin), cubes_mesh.npz (V, Q, qc: merged quads), stats.json (cube and triangle counts)
and ID_cube_views.jpg: the board's figures on top, the SAME cube geometry below from front, right, back, left, 3/4 and top, equal framing, neutral light
(top face 1.0, sides 0.90 and 0.80, no effects). Colour per cube: bilateral-denoised texture (radius DEN), only samples whose triangle faces an exposed side of the cube vote (FACE), in a Lab palette seeded with rare colours up-weighted (PALFLAT), saturated colours win ties (SAT); MAJ passes then replace surface cubes with no same-colour neighbour (colours within GRP Lab units count as the same). TOPFIX=n gives up/down-only cubes the colour of the nearest side cube within n cells (off by default, it did not help). Islands under ISL of the biggest piece go. Cells are kept when at least MINPTS surface samples fall in them; the inside is filled; islands under 8 cells go."""
import sys, os, json, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from zap_splat import project
from zap_cubes import mesh
from scipy import ndimage as ndi
from PIL import Image
import cv2
ID = sys.argv[1]; SRC = os.environ.get("SRC", "bake4"); DST = os.environ.get("DST", "cubes1"); TALL = int(os.environ.get("TALL", "100")); NCOL = int(os.environ.get("NCOL", "40"))
DEN = int(os.environ.get("DEN", "2")); FACE = float(os.environ.get("FACE", "0.5")); MAJ = int(os.environ.get("MAJ", "2")); MAJN = int(os.environ.get("MAJN", "1")); TOPFIX = float(os.environ.get("TOPFIX", "0")); CLEAN = int(os.environ.get("CLEAN", "1"))
_K6 = np.zeros((3, 3, 3), np.uint8); _K6[1, 1, 0] = _K6[1, 1, 2] = _K6[1, 0, 1] = _K6[1, 2, 1] = _K6[0, 1, 1] = _K6[2, 1, 1] = 1
PALFLAT = float(os.environ.get("PALFLAT", "0.5"))
GRP = float(os.environ.get("GRP", "22"))
SAT = float(os.environ.get("SAT", "2.0"))
ISL = float(os.environ.get("ISL", "0.005"))
MINPTS = int(os.environ.get("MINPTS", "3")); NS = int(os.environ.get("NS", "3000000"))
D = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(HERE))), "media", "models-v2", ID); OUT = os.path.join(D, DST); os.makedirs(OUT, exist_ok=True)
m = np.load(os.path.join(D, SRC, "baked.npz")); V = m["V"].astype(float); UV = m["UV"].astype(float)
tex = np.asarray(Image.open(os.path.join(D, SRC, "baked_tex.png")).convert("RGB")); TH, TW = tex.shape[:2]; st = json.load(open(os.path.join(D, SRC, "stats.json")))
# texture: light edge-preserving denoise before sampling
if DEN > 0: tex = cv2.bilateralFilter(tex, 2 * DEN + 1, 25, DEN)
# area-weighted surface samples with texture colour and triangle normal
rng = np.random.default_rng(0); cr = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); ar = np.linalg.norm(cr, axis=1) / 2; nrm = cr / (2 * ar[:, None] + 1e-12)
t = rng.choice(len(V), NS, p=ar / ar.sum()); r1 = np.sqrt(rng.random(NS)); r2 = rng.random(NS); w = np.stack([1 - r1, r1 * (1 - r2), r1 * r2], 1)
P = np.einsum("nk,nkc->nc", w, V[t]); uv = np.einsum("nk,nkc->nc", w, UV[t]); NN = nrm[t]
C = tex[np.clip(((1 - uv[:, 1]) * TH).astype(int), 0, TH - 1), np.clip((uv[:, 0] * TW).astype(int), 0, TW - 1)]
Lab = cv2.cvtColor(C.reshape(-1, 1, 3), cv2.COLOR_RGB2LAB).reshape(-1, 3).astype(np.float32)
z0, z1 = P[:, 2].min(), P[:, 2].max(); size = (z1 - z0) / TALL; origin = np.array([P[:, 0].min() - size, P[:, 1].min() - size, z0])
ij = np.floor((P - origin) / size).astype(int); sh = tuple(int(x) for x in ij.max(0) + 2); flat = np.ravel_multi_index(ij.T, sh)
tot = np.bincount(flat, minlength=int(np.prod(sh))).reshape(sh)
occ = tot >= MINPTS
pad = np.pad(occ, 1); lab, _ = ndi.label(~pad); filled = ~(lab == lab[0, 0, 0])[1:-1, 1:-1, 1:-1]
occ = filled; lab, nl = ndi.label(occ, structure=np.ones((3, 3, 3))); sizes = ndi.sum(occ, lab, range(1, nl + 1)); occ &= np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= max(8, ISL * sizes.max())])
if CLEAN:   # thin parts survive (opening is not used); lone cubes and one-cube pits go
    nb = ndi.convolve(occ.astype(np.uint8), _K6.astype(np.uint8), mode="constant")
    occ &= nb >= 1; occ |= (~occ) & (nb >= 6) & ndi.binary_dilation(occ)
# which faces of each cell are exposed (outward)
ex = np.zeros(sh + (3,), bool); pe = np.pad(occ, 1)
for ax in range(3):
    for sg in (-1, 1):
        nbr = np.roll(pe, -sg, ax)[1:-1, 1:-1, 1:-1]; ex[..., ax] |= occ & ~nbr
# colour vote: samples facing an exposed face of their cell, in Lab
use = occ.flat[flat] & ((np.abs(NN) * ex.reshape(-1, 3)[flat]).max(1) >= FACE)
use2 = use if use.sum() > 1000 else occ.flat[flat]
# palette in Lab with extra seeds so small important colours get an entry
Lu = Lab[use2]; bq = np.floor(Lu / 6).astype(np.int64); bk = np.unique(bq, axis=0, return_inverse=True)[1].reshape(-1); bc = np.bincount(bk)
pw = bc[bk].astype(np.float64) ** -PALFLAT; Ls = Lu[rng.choice(len(Lu), 150000, p=pw / pw.sum())]   # rare colours (eyes, glints, gems) count more
_, _, pal = cv2.kmeans(Ls, NCOL, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 40, 0.3), 3, cv2.KMEANS_PP_CENTERS)
pal = pal.astype(np.float32)
cid = np.empty(NS, np.int32)
for a in range(0, NS, 400000): cid[a:a + 400000] = ((Lab[a:a + 400000, None] - pal[None]) ** 2).sum(-1).argmin(1)
ncell = int(np.prod(sh)); vw = 1 + SAT * np.hypot(Lab[:, 1] - 128, Lab[:, 2] - 128) / 60   # saturated colours (irises, gems) win ties over dull rims
hist = np.bincount(flat[use].astype(np.int64) * NCOL + cid[use], weights=vw[use], minlength=ncell * NCOL).astype(np.float32).reshape(ncell, NCOL)
has = hist.sum(1) > 0; nocol = occ.reshape(-1) & ~has
if nocol.any():   # cells whose faces saw no aligned sample: use all their samples
    m2 = nocol[flat]; hist += np.bincount(flat[m2].astype(np.int64) * NCOL + cid[m2], weights=vw[m2], minlength=ncell * NCOL).reshape(ncell, NCOL)
colg = np.full(ncell, -1, np.int16); hc = hist.sum(1) > 0; colg[hc] = hist[hc].argmax(1); colg = colg.reshape(sh)
need = occ & (colg < 0)
if need.any():
    _, idx = ndi.distance_transform_edt(~(occ & (colg >= 0)), return_indices=True); colg[need] = colg[tuple(i[need] for i in idx)]
colg[~occ] = -1
# surface = occupied cells with an exposed face; majority filter removes isolated single-cube colours, keeps features of 2+ cubes
surf = ex.any(-1); K6 = _K6.astype(np.float32); K26 = np.ones((3, 3, 3), np.float32); K26[1, 1, 1] = 0
pd = np.sqrt(((pal[:, None] - pal[None]) ** 2).sum(-1))
grp = np.arange(NCOL)
for _ in range(NCOL):   # palette entries closer than GRP in Lab count as the same colour for the isolation test
    for k in range(NCOL): grp[k] = grp[np.where(pd[k] < GRP)[0]].min()
NG = int(grp.max()) + 1
for _ in range(MAJ):
    c26 = np.zeros(sh + (NCOL,), np.float32); g26 = np.zeros(sh + (NG,), np.float32)
    for k in range(NCOL):
        oh = (colg == k) & surf
        if oh.any(): c26[..., k] = ndi.convolve(oh.astype(np.float32), K26, mode="constant")
    for g in range(NG): g26[..., g] = c26[..., grp == g].sum(-1)
    own = np.take_along_axis(g26, grp[np.clip(colg, 0, None)][..., None].astype(np.int64), -1)[..., 0]
    iso = surf & (own < MAJN); alt = c26.argmax(-1); hasn = c26.max(-1) >= 3
    colg = np.where(iso & hasn, alt, colg).astype(np.int16)
# top / bottom only cells (no side exposure) take the side colour nearest them
if TOPFIX:
    side = surf & ex[..., 0:2].any(-1); tb = surf & ~ex[..., 0:2].any(-1) & ex[..., 2]
    if tb.any():
        _, idx = ndi.distance_transform_edt(~side, return_indices=True); d = np.sqrt(sum((idx[a] - np.indices(sh)[a]) ** 2 for a in range(3)))
        sel = tb & (d <= TOPFIX); colg[sel] = colg[tuple(i[sel] for i in idx)]
pal = cv2.cvtColor(pal.reshape(-1, 1, 3).clip(0, 255).astype(np.uint8), cv2.COLOR_LAB2RGB).reshape(-1, 3).astype(np.float32)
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
