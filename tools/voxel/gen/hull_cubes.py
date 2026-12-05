"""Cube model cut from the board's own four figures, with the generated model only as the depth guide.
[SRC=bake4] [DST=hull1] [TALL=100] [NCOL=48] [DIL=3] [FILL=1] python3 -I hull_cubes.py ID
Why: a generated mesh never has the board's exact outline, and paint cannot fix shape. Here the outline IS the board's: the grid is sized from the figures
(height = TALL cubes, width from the front figure, depth from the side figure, so proportions are the board's), the generated mesh is stretched into that box
and thickened by DIL cubes, and a cube stays only where the front and the right figure both have mass on its sight lines (CARVE4=1 also cuts with back and left, within one cube;
off by default because the boards are drawings and their back and left figures often contradict the front and right).
FILL=1 adds a thin sheet where a figure has mass but the guide has none (flame tails, wisps), at the depth of the nearest covered sight line.
Colour: a cube that is the first one hit on a figure's sight line takes that figure's colour there (when several figures hit it, the one it faces most);
cubes no figure sees (top, underside, pockets) take the nearest painted cube's colour. Colours are snapped to NCOL palette entries taken from the figures.
Reads media/models-v2/ID/SRC/{baked.npz,stats.json} and board1/gen_{front,right,back,left}.png. Writes media/models-v2/ID/DST/: cubes.npz, cubes_mesh.npz,
stats.json (outline agreement per view measured on the grid, counts) and ID_cube_views.jpg (figures on top, the same geometry below, six views)."""
import sys, os, json, numpy as np, cv2
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from zap_splat import project
from zap_cubes import mesh
from cube_sheet import sheet
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
from PIL import Image
ID = sys.argv[1]; E = os.environ.get; SRC = E("SRC", "bake4"); DST = E("DST", "hull1"); TALL = int(E("TALL", "100")); NCOL = int(E("NCOL", "48")); DIL = int(E("DIL", "3")); FILL = E("FILL", "1") == "1"; CARVE4 = E("CARVE4", "0") == "1"
D = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(HERE))), "media", "models-v2", ID); OUT = os.path.join(D, DST); os.makedirs(OUT, exist_ok=True)
st = json.load(open(os.path.join(D, SRC, "stats.json")))["views"]; V = np.load(os.path.join(D, SRC, "baked.npz"))["V"].astype(float)
def fig(k):
    a = np.asarray(Image.open(os.path.join(D, "board1", "gen_%s.png" % k)).convert("RGBA"), np.float32) / 255; ys, xs = np.where(a[..., 3] > 0.5)
    return a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
F = {k: fig(k) for k in ("front", "right", "back", "left")}
nz = TALL; nu = max(4, int(round(TALL * np.mean([F[k].shape[1] / F[k].shape[0] for k in ("front", "back")])))); nd = max(4, int(round(TALL * np.mean([F[k].shape[1] / F[k].shape[0] for k in ("right", "left")]))))
# axes: which world axis is the front view's screen x (u) and which its depth (d), with signs
def axes(az):
    X, Y, Z = project(np.eye(3), az, 0); return np.asarray(X), np.asarray(Z)
cxf, czf = axes(st["front"]["az"]); au = int(np.abs(cxf[:2]).argmax()); ad = 1 - au; su = np.sign(cxf[au]); sd = np.sign(czf[ad])
# guide: generated mesh stretched into the figure box, voxelised, filled, thickened
rng = np.random.default_rng(0); ar = np.linalg.norm(np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]), axis=1) / 2; t = rng.choice(len(V), 2000000, p=ar / ar.sum())
r1 = np.sqrt(rng.random(len(t))); r2 = rng.random(len(t)); P = np.einsum("nk,nkc->nc", np.stack([1 - r1, r1 * (1 - r2), r1 * r2], 1), V[t])
def norm(x, n):
    lo, hi = np.percentile(x, 0.2), np.percentile(x, 99.8); return np.clip(((x - lo) / (hi - lo + 1e-9) * n).astype(int), 0, n - 1)
gi = np.stack([norm(su * P[:, au], nu), norm(sd * P[:, ad], nd), norm(P[:, 2], nz)], 1)       # [u: left to right in the front figure, d: 0 nearest the front camera, z up]
g = np.zeros((nu, nd, nz), bool); g[gi[:, 0], gi[:, 1], gi[:, 2]] = True
pad = np.pad(g, 1); lab, _ = ndi.label(~pad); g = ~(lab == lab[0, 0, 0])[1:-1, 1:-1, 1:-1]; guide = ndi.binary_dilation(g, iterations=DIL) if DIL > 0 else g
# each view: (horizontal grid axis, flip of it, near side of the depth axis) and its figure resampled to the grid
views = {}
for k in ("front", "right", "back", "left"):
    cx, cz = axes(st[k]["az"]); h = 0 if abs(cx[au]) > 0.5 else 1; hw = (au, ad)[h]; dw = (ad, au)[h]
    flip = np.sign(cx[hw]) != (su, sd)[h]; near0 = np.sign(cz[dw]) == (sd, su)[h]
    n = (nu, nd)[h]; a = cv2.resize(F[k], (n, nz), interpolation=cv2.INTER_AREA); al = a[..., 3]; rgb = a[..., :3] * 255 / np.maximum(al[..., None], 1e-3) if False else a[..., :3] * 255
    M = (al > 0.5)[::-1].T; C = rgb[::-1].transpose(1, 0, 2)                    # [h, z], z up
    if flip: M = M[::-1]; C = C[::-1]
    views[k] = dict(h=h, near0=bool(near0), M=M, C=C)
def to_view(a, v):            # grid [u,d,z] -> [h, depth near-first, z]
    b = a if v["h"] == 0 else np.swapaxes(a, 0, 1); return b if v["near0"] else b[:, ::-1]
lenient = {"front": False, "right": False, "back": True, "left": True}
occ = guide.copy()
for k, v in views.items():
    if lenient[k] and not CARVE4: continue      # boards are drawings, not geometry: back and left often contradict front and right (a tail on the same side in both)
    M = ndi.binary_dilation(v["M"]) if lenient[k] else v["M"]; b = to_view(occ, v); b &= M[:, None, :]
if FILL:                      # mass the figures show but the guide lacks: a 2-cube sheet at the depth of the nearest covered sight line, inside the other figures' outlines
    allow = np.ones_like(occ)
    for k, v in views.items():
        if lenient[k] and not CARVE4: continue
        to_view(allow, v)[...] &= (ndi.binary_dilation(v["M"]) if lenient[k] else v["M"])[:, None, :]
    for k in ("front", "right"):
        v = views[k]; b = to_view(occ, v); al = to_view(allow, v); cov = b.any(1); miss = v["M"] & ~cov
        if miss.any() and cov.any():
            first = b.argmax(1); last = b.shape[1] - 1 - b[:, ::-1].argmax(1); mid = ((first + last) // 2)
            _, (ih, iz) = ndi.distance_transform_edt(~cov, return_indices=True); hh, zz = np.where(miss); dm = mid[ih[hh, zz], iz[hh, zz]]
            for o in (0, 1):
                dd = np.clip(dm + o, 0, b.shape[1] - 1); ok = al[hh, dd, zz]; b[hh[ok], dd[ok], zz[ok]] = True
lab, nl = ndi.label(occ, structure=np.ones((3, 3, 3))); sz = ndi.sum(occ, lab, range(1, nl + 1)); occ &= np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= max(4, 0.003 * sz.max())])
# colour
sm = ndi.gaussian_filter(occ.astype(np.float32), 1.5); grad = np.stack(np.gradient(sm), -1); nrm = -grad
best = np.full(occ.shape, -1e9, np.float32); col = np.zeros(occ.shape + (3,), np.float32); painted = np.zeros(occ.shape, bool); agree = {}; flipped = []
for k, v in views.items():
    b = to_view(occ, v); cov = b.any(1); first = b.argmax(1)
    if lenient[k]:            # a back or left figure drawn the wrong way round (it contradicts the front or right one): use its mirror image when that fits the cut shape clearly better
        io = lambda M: (cov & M).sum() / max(1, (cov | M).sum())
        if io(v["M"][::-1]) > io(v["M"]) + 0.05: v["M"] = v["M"][::-1]; v["C"] = v["C"][::-1]; flipped.append(k)
    hh, zz = np.where(cov & v["M"]); dd = first[hh, zz]
    agree[k] = float((cov & v["M"]).sum() / max(1, (cov | v["M"]).sum()))
    tdir = np.zeros(3, np.float32); tdir[1 if v["h"] == 0 else 0] = -1.0 if v["near0"] else 1.0     # toward that camera, in grid axes
    sc = to_view(nrm @ tdir, v)[hh, dd, zz]; bb = to_view(best, v); cc = to_view(col, v); pp = to_view(painted, v)
    win = sc > bb[hh, dd, zz]; hh, dd, zz = hh[win], dd[win], zz[win]; bb[hh, dd, zz] = sc[win]; cc[hh, dd, zz] = v["C"][hh, zz]; pp[hh, dd, zz] = True
er = ndi.binary_erosion(occ); surf = occ & ~er; un = surf & ~painted
if un.any() and painted.any():
    pi = np.argwhere(painted); _, ii = cKDTree(pi).query(np.argwhere(un)); col[un] = col[tuple(pi[ii].T)]
samp = col[surf]; _, _, pal = cv2.kmeans(samp[:: max(1, len(samp) // 120000)].astype(np.float32), NCOL, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 30, 0.5), 3, cv2.KMEANS_PP_CENTERS)
colg = np.full(occ.shape, -1, np.int16); si = np.argwhere(surf); cs = col[surf]
for a in range(0, len(si), 200000): colg[tuple(si[a:a + 200000].T)] = ((cs[a:a + 200000, None] - pal[None]) ** 2).sum(-1).argmin(1)
inner = occ & ~surf
if inner.any():
    _, idx = ndi.distance_transform_edt(~surf, return_indices=True); colg[inner] = colg[tuple(i[inner] for i in idx)]
# back to world axes so the same camera angles as the bake apply
size = np.ptp(P[:, 2]) / nz; w = np.zeros(occ.shape[:2] + (0,)).shape
def world(a):
    b = a if su > 0 else a[::-1]; b = b if sd > 0 else b[:, ::-1]; return b if au == 0 else np.swapaxes(b, 0, 1)
occw, colw = world(occ), world(colg); origin = np.array([-occw.shape[0] * size / 2, -occw.shape[1] * size / 2, 0.0])
Vq, Q, qc = mesh(occw, colw, size, origin); ijk = np.argwhere(occw)
np.savez_compressed(os.path.join(OUT, "cubes.npz"), ijk=ijk, col=colw[occw], palette=pal.astype(np.uint8), size=size, origin=origin)
np.savez_compressed(os.path.join(OUT, "cubes_mesh.npz"), V=Vq, Q=Q, qc=qc, palette=pal.astype(np.uint8))
sheet(Vq, Q, qc, pal, st, os.path.join(D, "board1"), os.path.join(OUT, ID + "_cube_views.jpg"))
info = dict(source=SRC, cubes_tall=TALL, grid=[int(x) for x in occw.shape], cubes=int(len(ijk)), quads=int(len(Q)), triangles=int(len(Q) * 2), palette_colours=NCOL, outline_agreement=agree, figures_mirrored=flipped)
json.dump(info, open(os.path.join(OUT, "stats.json"), "w"), indent=1); print(ID, info)
