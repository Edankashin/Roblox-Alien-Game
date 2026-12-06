"""Cube model cut from the board's own four figures, with the generated model only as the depth guide.
[SRC=bake4] [DST=hull1] [TALL=100] [NCOL=48] [DIL=1] [LOOSE=5] [ELL=1] [ELLN=2.0] [FILL=1] [WARP=1] [NRM=occ] [MAJ=1] [HERO=1] [GRAZE=0.35] [HEROUP=0.5] [VBIAS=0.4] [LABMERGE=0] [MINISL=14] [CUTBELOW=0] [FACES=1] [TOPEXT=1] [FBASE=1] [FTH=0] [FTHF=0] [STAIR=0] [STAIRW=7] [TOPRIM=1] [FILLT=1] [WGAP=1] [HSEARCH=1] [HTOP=0] [HMIN=0.75] [T3D=] [T3TOP=1] [T3TH=-1] [T3K=1] [T3SIG=2.5] python3 -I hull_cubes.py ID
Why: a generated mesh never has the board's exact outline, and paint cannot fix shape. Here the outline IS the board's: the grid is sized from the figures
(height = TALL cubes, width from the front figure, depth from the side figure, so proportions are the board's), the generated mesh is stretched into that box
and a cube stays only where the front and the right figure both have mass on its sight lines (CARVE4=1 also cuts with back and left, within one cube; off by default
because the boards are drawings and their back and left figures often contradict the front and right).
Plan shape: two outlines alone give a box or a cross. A cube is kept if it lies in the guide thickened by DIL cubes, or in the guide thickened by DIL+LOOSE AND inside a rounded
(superellipse, exponent ELLN) footprint inscribed in each pair of front run x side run on its layer (ELL=1). DIL=1 default; DIL=3 was the old, boxier setting.
FILL=1 adds a thin sheet where a figure has mass but the guide has none (flame tails, wisps), at the depth of the nearest covered sight line.
Debris: components under MINISL cubes (and under 0.3% of the biggest) are dropped, one-cube pits (5+ of 6 neighbours) are filled.
CUTBELOW=f (0..1, default 0) removes every cube lower than that fraction of the height (for a pedestal drawn in the figures) and drops the model to the floor.
Back and left figures: the figure (or its mirror image, whichever fits better) is fitted to the silhouette the cut shape shows from that side (WARP=1: bounding box scale and
offset, then a small smooth optical-flow warp) before painting; colours beyond the figure edge bleed outward. Agreement is reported before and after (outline_agreement_prefit).
Colour: a cube that is the first one hit on a figure's sight line takes that figure's colour there (when several figures hit it, the one its surface normal faces most;
NRM=occ takes the normal from the cut occupancy, NRM=guide mixes in the generated mesh's voxels (noisier)). MAJ=1 replaces a lone colour speck by its neighbours' majority.
Front and right figures get a score bonus VBIAS over back and left (the cut is made from them, so they own the cubes both could paint).
Cubes no figure sees, or only at a grazing angle (surface-normal cosine under GRAZE), are not painted from a figure (that smears stripes); if they face up (normal z over HEROUP) and the hero camera
(az, el from the SRC stats.json) sees them they take the hero figure's colour (HERO=1; the hero figure is fitted to the cube silhouette the same way), else the colour of the nearest well-seen cube in the same height band. Colours are snapped to NCOL palette entries
from the figures; LABMERGE=d (Lab distance, 0 = off, 4 to 6 is a small step) merges palette entries closer than d before the greedy face merge, to save triangles.
Reads media/models-v2/ID/SRC/{baked.npz,stats.json} and board1/{gen_front,gen_right,gen_back,gen_left,hero}.png. Writes media/models-v2/ID/DST/: cubes.npz, cubes_mesh.npz,
stats.json (outline agreement per view measured on the grid, counts) and ID_cube_views.jpg (figures on top, the same geometry below, six views).FACES=1: each side face of a cube is coloured from the figure that looks straight at it (first cube on the sight line), so one cube can show two colours at a corner; top and bottom faces keep the cube colour.
"""
import sys, os, json, numpy as np, cv2
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from zap_splat import project
from zap_cubes import mesh
from cube_sheet import sheet
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
from PIL import Image
ID = sys.argv[1]; E = os.environ.get; SRC = E("SRC", "bake4"); DST = E("DST", "hull1"); TALL = int(E("TALL", "100")); NCOL = int(E("NCOL", "48")); DIL = int(E("DIL", "1")); LOOSE = int(E("LOOSE", "5"))
ELL = E("ELL", "1") == "1"; ELLN = float(E("ELLN", "2.0")); FILL = E("FILL", "1") == "1"; CARVE4 = E("CARVE4", "0") == "1"; WARP = E("WARP", "1") == "1"; NRM = E("NRM", "occ"); MAJ = E("MAJ", "1") == "1"
T3D = E("T3D", ""); T3TOP = E("T3TOP", "1") == "1"; T3TH = float(E("T3TH", "-1")); T3K = int(E("T3K", "1")); T3SIG = float(E("T3SIG", "2.5"))
HERO = E("HERO", "1") == "1"; GRAZE = float(E("GRAZE", "0.35")); HEROUP = float(E("HEROUP", "0.5")); VBIAS = float(E("VBIAS", "0.4")); LABMERGE = float(E("LABMERGE", "0")); MINISL = int(E("MINISL", "14")); CUTBELOW = float(E("CUTBELOW", "0")); FACES = E("FACES", "1") == "1"; TOPEXT = E("TOPEXT", "1") == "1"; FBASE = E("FBASE", "1") == "1"; FTH = float(E("FTH", "0")); FTHF = E("FTHF", "0") == "1"; NSIG = float(E("NSIG", "4")); TOPRIM = E("TOPRIM", "1") == "1"; WGAP = E("WGAP", "1") == "1"; HSEARCH = E("HSEARCH", "1") == "1"; HTOP = E("HTOP", "0") == "1"; HMIN = float(E("HMIN", "0.75")); FILLT = int(E("FILLT", "1")); STAIR = float(E("STAIR", "0")); STAIRW = int(E("STAIRW", "7"))
D = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(HERE))), "media", "models-v2", ID); OUT = os.path.join(D, DST); os.makedirs(OUT, exist_ok=True)
st = json.load(open(os.path.join(D, SRC, "stats.json")))["views"]; V = np.load(os.path.join(D, SRC, "baked.npz"))["V"].astype(float)
def fig(k):
    a = np.asarray(Image.open(os.path.join(D, "board1", k + ".png")).convert("RGBA"), np.float32) / 255; ys, xs = np.where(a[..., 3] > 0.5)
    a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
    if WGAP:                  # leftover page white between the legs (background the cut-out missed): pure white patches that reach the figure's bottom edge and are small
        w_ = (a[..., :3].min(-1) > 0.955) & (a[..., 3] > 0.5); lab_, n_ = ndi.label(w_); H_ = a.shape[0]; tot_ = (a[..., 3] > 0.5).sum()
        for j_ in range(1, n_ + 1):
            m_ = lab_ == j_
            if m_[int(H_ * 0.97):].any() and 20 < m_.sum() < 0.12 * tot_: a[m_] = 0; WG[0] += int(m_.sum())
    return a
WG = [0]
F = {k: fig("gen_" + k) for k in ("front", "right", "back", "left")}
nz = TALL; nu = max(4, int(round(TALL * np.mean([F[k].shape[1] / F[k].shape[0] for k in ("front", "back")])))); nd = max(4, int(round(TALL * np.mean([F[k].shape[1] / F[k].shape[0] for k in ("right", "left")]))))
def axes(az):
    X, Y, Z = project(np.eye(3), az, 0); return np.asarray(X), np.asarray(Z)
cxf, czf = axes(st["front"]["az"]); au = int(np.abs(cxf[:2]).argmax()); ad = 1 - au; su = np.sign(cxf[au]); sd = np.sign(czf[ad])
# guide: generated mesh stretched into the figure box, voxelised, filled
rng = np.random.default_rng(0); ar = np.linalg.norm(np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]), axis=1) / 2; t = rng.choice(len(V), 2000000, p=ar / ar.sum())
r1 = np.sqrt(rng.random(len(t))); r2 = rng.random(len(t)); P = np.einsum("nk,nkc->nc", np.stack([1 - r1, r1 * (1 - r2), r1 * r2], 1), V[t])
def norm(x, n):
    lo, hi = np.percentile(x, 0.2), np.percentile(x, 99.8); return np.clip(((x - lo) / (hi - lo + 1e-9) * n).astype(int), 0, n - 1)
gi = np.stack([norm(su * P[:, au], nu), norm(sd * P[:, ad], nd), norm(P[:, 2], nz)], 1)
g = np.zeros((nu, nd, nz), bool); g[gi[:, 0], gi[:, 1], gi[:, 2]] = True
pad = np.pad(g, 1); lab, _ = ndi.label(~pad); g = ~(lab == lab[0, 0, 0])[1:-1, 1:-1, 1:-1]
dil = lambda a, n: ndi.binary_dilation(a, iterations=n) if n > 0 else a.copy()
gt = dil(g, DIL); gl = dil(g, DIL + LOOSE)
def fit_fig(M, C, S, k=4, flow=True):
    """fit figure (mask M [a,b] bool, colour C [a,b,3] float) onto target silhouette S [a,b]: bbox scale+offset, then smooth flow. returns warped M, C at the S grid and IoU."""
    A, B = S.shape
    if not M.any() or not S.any(): return M, C, 0.0
    bb = lambda m: (np.where(m.any(1))[0][[0, -1]] + [0, 1], np.where(m.any(0))[0][[0, -1]] + [0, 1])
    (a0, a1), (b0, b1) = bb(M); (c0, c1), (d0, d1) = bb(S)
    _, (iy, ix) = ndi.distance_transform_edt(~M, return_indices=True); Cb = C[iy, ix]
    Mk = cv2.resize(M.astype(np.float32), (B * k, A * k), interpolation=cv2.INTER_LINEAR); Ck = cv2.resize(Cb, (B * k, A * k), interpolation=cv2.INTER_LINEAR); Sk = cv2.resize(S.astype(np.float32), (B * k, A * k), interpolation=cv2.INTER_LINEAR)
    sa = (c1 - c0) / (a1 - a0); sb = (d1 - d0) / (b1 - b0)   # target = (src - src0) * s + tgt0 ; images are [rows=a, cols=b]
    # note M came in grid size already, so source and target share the grid; map src box to tgt box
    Mat = np.array([[1 / sb, 0, (b0 - d0 / sb * 1.0) * k - 0 + 0], [0, 1 / sa, 0]], np.float32)
    Mat = np.array([[1 / sb, 0, k * (b0 - d0 / sb)], [0, 1 / sa, k * (a0 - c0 / sa)]], np.float32)   # dst -> src (WARP_INVERSE_MAP)
    wk = lambda im, fl: cv2.warpAffine(im, Mat, (B * k, A * k), flags=fl | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_REPLICATE)
    Mw = wk(Mk, cv2.INTER_LINEAR); Cw = wk(Ck, cv2.INTER_LINEAR)
    if flow:
        bl = lambda x: cv2.GaussianBlur((x * 255).astype(np.uint8), (0, 0), 1.5 * k / 2)
        fl = cv2.calcOpticalFlowFarneback(bl(Sk), bl(Mw), None, 0.5, 4, 5 * k + 1, 5, 7, 1.5, 0); fl = np.stack([cv2.GaussianBlur(fl[..., i], (0, 0), 2.0 * k) for i in range(2)], -1)
        mx = 0.12 * max(A, B) * k; fl = np.clip(fl, -mx, mx); gy, gx = np.mgrid[0:A * k, 0:B * k].astype(np.float32)
        Mw = cv2.remap(Mw, gx + fl[..., 0], gy + fl[..., 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE); Cw = cv2.remap(Cw, gx + fl[..., 0], gy + fl[..., 1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    Mo = cv2.resize(Mw, (B, A), interpolation=cv2.INTER_AREA) > 0.5; Co = cv2.resize(Cw, (B, A), interpolation=cv2.INTER_AREA)
    return Mo, Co, float((Mo & S).sum() / max(1, (Mo | S).sum()))
views = {}
for kk in ("front", "right", "back", "left"):
    cx, cz = axes(st[kk]["az"]); h = 0 if abs(cx[au]) > 0.5 else 1; hw = (au, ad)[h]; dw = (ad, au)[h]
    flip = np.sign(cx[hw]) != (su, sd)[h]; near0 = np.sign(cz[dw]) == (sd, su)[h]
    n = (nu, nd)[h]; a = cv2.resize(F[kk], (n, nz), interpolation=cv2.INTER_AREA); al = a[..., 3]; rgb = a[..., :3] * 255
    M = (al > 0.5)[::-1].T; C = rgb[::-1].transpose(1, 0, 2)
    if flip: M = M[::-1]; C = C[::-1]
    views[kk] = dict(h=h, near0=bool(near0), M=M, C=np.ascontiguousarray(C))
def to_view(a, v):
    b = a if v["h"] == 0 else np.swapaxes(a, 0, 1); return b if v["near0"] else b[:, ::-1]
lenient = {"front": False, "right": False, "back": True, "left": True}
occ = gl.copy()
for kk, v in views.items():
    if lenient[kk] and not CARVE4: continue
    M = ndi.binary_dilation(v["M"]) if lenient[kk] else v["M"]; b = to_view(occ, v); b &= M[:, None, :]
if ELL:                       # rounded footprint: superellipse inscribed in each (front run x side run) on every layer
    Mu = views["front"]["M"]; Md = views["right"]["M"]; ell = np.zeros_like(occ)
    if views["front"]["h"] != 0: Mu, Md = Md, Mu
    runs = lambda col: [(a, b) for a, b in ndi.find_objects(ndi.label(col)[0]) and [(s[0].start, s[0].stop) for s in ndi.find_objects(ndi.label(col)[0])]]
    for z in range(nz):
        ru = [(s[0].start, s[0].stop) for s in ndi.find_objects(ndi.label(Mu[:, z])[0])]; rd = [(s[0].start, s[0].stop) for s in ndi.find_objects(ndi.label(Md[:, z])[0])]
        for (a0, a1) in ru:
            for (b0, b1) in rd:
                uu = (np.arange(a0, a1) + 0.5 - (a0 + a1) / 2) / ((a1 - a0) / 2 + 0.3); dd = (np.arange(b0, b1) + 0.5 - (b0 + b1) / 2) / ((b1 - b0) / 2 + 0.3)
                ell[a0:a1, b0:b1, z] |= (np.abs(uu[:, None]) ** ELLN + np.abs(dd[None, :]) ** ELLN) <= 1
    occ &= (gt | ell)
else: occ &= gt
if FILL:
    allow = np.ones_like(occ)
    for kk, v in views.items():
        if lenient[kk] and not CARVE4: continue
        to_view(allow, v)[...] &= (ndi.binary_dilation(v["M"]) if lenient[kk] else v["M"])[:, None, :]
    for kk in ("front", "right"):
        v = views[kk]; b = to_view(occ, v); al = to_view(allow, v); cov = b.any(1); miss = v["M"] & ~cov
        if miss.any() and cov.any():
            first = b.argmax(1); last = b.shape[1] - 1 - b[:, ::-1].argmax(1); mid = ((first + last) // 2)
            _, (ih, iz) = ndi.distance_transform_edt(~cov, return_indices=True); hh, zz = np.where(miss); dm = mid[ih[hh, zz], iz[hh, zz]]
            A_ = al[hh, :, zz]; dist_ = np.abs(np.arange(b.shape[1])[None] - dm[:, None]).astype(np.float32); dist_[~A_] = 1e9; dn = dist_.argmin(1); has = A_.any(1)   # the allowed depth nearest that one (the other figure decides where the part can sit: a wing the side view shows at the rear goes to the rear)
            for o in range(-FILLT, FILLT + 1):
                dd = np.clip(dn + o, 0, b.shape[1] - 1); ok = has & al[hh, dd, zz]; b[hh[ok], dd[ok], zz[ok]] = True
# debris: islands, pits
nb6 = lambda a: sum(np.roll(a, s, ax) & (np.arange(a.shape[ax]).reshape([-1 if i == ax else 1 for i in range(3)]) != (0 if s == 1 else a.shape[ax] - 1)) for ax in range(3) for s in (1, -1))
nbc = lambda a: sum(ndi.shift(a.astype(np.int8), sh, order=0, mode="constant") for sh in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)])
occ |= (~occ) & (nbc(occ) >= 5) & gl
lab, nl = ndi.label(occ, structure=np.ones((3, 3, 3))); sz = ndi.sum(occ, lab, range(1, nl + 1)); occ &= np.isin(lab, [i + 1 for i, s in enumerate(sz) if s >= max(MINISL, 0.003 * sz.max())])
if CUTBELOW > 0:
    z0 = int(round(CUTBELOW * nz)); occ[:, :, :z0] = False; zs = np.where(occ.any((0, 1)))[0]; occ = occ[:, :, zs[0]:]; g = g[:, :, zs[0]:]; nz = occ.shape[2]
    for v in views.values():
        v["M"] = v["M"][:, zs[0]:]; v["C"] = v["C"][:, zs[0]:]
        if True: pass
    zs0 = zs[0]
else: zs0 = 0
# back and left figures fitted to the silhouette the cut shape shows
agree = {}; pre = {}; flipped = []; fitinfo = {}
for kk, v in views.items():
    b = to_view(occ, v); cov = b.any(1); pre[kk] = float((cov & v["M"]).sum() / max(1, (cov | v["M"]).sum()))
    if lenient[kk]:
        cands = [(False, v["M"], v["C"]), (True, v["M"][::-1], v["C"][::-1])]
        res = [fit_fig(M0, C0, cov, flow=WARP) if WARP else fit_fig(M0, C0, cov, flow=False) for _, M0, C0 in cands]
        i = int(np.argmax([r[2] for r in res])); v["M"], v["C"], _ = res[i]; v["C"] = np.ascontiguousarray(v["C"])
        if cands[i][0]: flipped.append(kk)
    agree[kk] = float((cov & v["M"]).sum() / max(1, (cov | v["M"]).sum()))
# normals
er = ndi.binary_erosion(occ); surf = occ & ~er
if NRM == "guide":
    gs = ndi.gaussian_filter(g.astype(np.float32), 2.0); nrm = -np.stack(np.gradient(gs), -1); _, (i0, i1, i2) = ndi.distance_transform_edt(~g, return_indices=True); nrm = nrm[i0, i1, i2]
    so = -np.stack(np.gradient(ndi.gaussian_filter(occ.astype(np.float32), 1.5)), -1); nrm = nrm / (np.linalg.norm(nrm, axis=-1, keepdims=True) + 1e-6) * 0.7 + so / (np.linalg.norm(so, axis=-1, keepdims=True) + 1e-6) * 0.3
else:
    nrm = -np.stack(np.gradient(ndi.gaussian_filter(occ.astype(np.float32), 1.5)), -1)
nrm = nrm / (np.linalg.norm(nrm, axis=-1, keepdims=True) + 1e-6)
best = np.full(occ.shape, -1e9, np.float32); raw = np.full(occ.shape, -1e9, np.float32); col = np.zeros(occ.shape + (3,), np.float32); painted = np.zeros(occ.shape, bool)
for kk, v in views.items():
    b = to_view(occ, v); cov = b.any(1); first = b.argmax(1)
    hh, zz = np.where(cov & (v["M"] | True)); dd = first[hh, zz]
    tdir = np.zeros(3, np.float32); tdir[1 if v["h"] == 0 else 0] = -1.0 if v["near0"] else 1.0
    rs = to_view(nrm @ tdir, v)[hh, dd, zz]; sc = rs + (0 if lenient[kk] else VBIAS); bb = to_view(best, v); rr_ = to_view(raw, v); cc = to_view(col, v); pp = to_view(painted, v)
    win = sc > bb[hh, dd, zz]; hh, dd, zz = hh[win], dd[win], zz[win]; bb[hh, dd, zz] = sc[win]; rr_[hh, dd, zz] = rs[win]; cc[hh, dd, zz] = v["C"][hh, zz]; pp[hh, dd, zz] = True
# world frame (needed for the hero camera)
size = np.ptp(P[:, 2]) / TALL
def world(a):
    b = a if su > 0 else a[::-1]; b = b if sd > 0 else b[:, ::-1]; return b if au == 0 else np.swapaxes(b, 0, 1)
occw = world(occ); origin = np.array([-occw.shape[0] * size / 2, -occw.shape[1] * size / 2, 0.0])
hero_used = 0; hero_cam = None; hero_grid = None
if HERO and "hero" in st:
    try:
        ids = np.arange(occ.size).reshape(occ.shape); idw = world(ids)[occw]; ii = np.argwhere(occw); wpos = np.zeros((occ.size, 3)); wpos[idw] = ii
        sf = np.flatnonzero(surf); Pc = origin + (wpos[sf] + 0.5) * size; ctr = Pc.mean(0); HW = 420
        hf = np.asarray(Image.open(os.path.join(D, "board1", "hero.png")).convert("RGBA"), np.float32) / 255; ys, xs = np.where(hf[..., 3] > 0.5); hf = hf[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        sc_ = HW * 0.95 / max(hf.shape[:2]); hf = cv2.resize(hf, (max(8, int(hf.shape[1] * sc_)), max(8, int(hf.shape[0] * sc_))), interpolation=cv2.INTER_AREA); Hc = np.zeros((HW, HW, 4), np.float32); y0 = (HW - hf.shape[0]) // 2; x0 = (HW - hf.shape[1]) // 2; Hc[y0:y0 + hf.shape[0], x0:x0 + hf.shape[1]] = hf
        def shot(az_, el_, flow_):
            X, Y, Z = project(Pc - ctr, az_, el_); s = HW * 0.9 / max(np.ptp(X), np.ptp(Y)); px = np.round(X * s + HW / 2).astype(int); py = np.round(-Y * s + HW / 2).astype(int)
            rr = max(1, int(np.ceil(size * s * 0.75))); idim = np.full((HW, HW), -1, np.int64); order = np.argsort(-Z)
            for dx in range(-rr, rr + 1):
                for dy in range(-rr, rr + 1):
                    qx = px[order] + dx; qy = py[order] + dy; ok = (qx >= 0) & (qx < HW) & (qy >= 0) & (qy < HW); idim[qy[ok], qx[ok]] = order[ok]
            S = idim >= 0; Mh, Ch, ioh = fit_fig(Hc[..., 3] > 0.5, Hc[..., :3] * 255, S, k=2, flow=flow_); return idim, S, Mh, Ch, ioh
        cands = [(st["hero"]["az"], st["hero"]["el"])] + ([(st["front"]["az"] + sg * a_, e_) for sg in (1, -1) for a_ in (20, 30, 40, 50) for e_ in (5, 15, 25)] if HSEARCH else [])   # the hero camera is unknown: take the angle whose model outline fits the figure best
        haz, hel = max(cands, key=lambda c_: shot(c_[0], c_[1], False)[4]); idim, S, Mh, Ch, ioh = shot(haz, hel, WARP); vis = S & Mh; hero_cam = [float(haz), float(hel)]
        hc = np.zeros((len(sf), 3)); cnt = np.zeros(len(sf)); yy, xx = np.where(vis); np.add.at(hc, idim[yy, xx], Ch[yy, xx]); np.add.at(cnt, idim[yy, xx], 1)
        hseen = cnt > 0; hc[hseen] /= cnt[hseen, None]; hero_used = float(ioh)
        hero_grid = (sf, hseen.copy(), hc.copy())
        use = hseen & ((~painted[surf]) | (raw[surf] < GRAZE)) & (nrm[surf][:, 2] > HEROUP)
        tmp = col[surf]; tmp[use] = hc[use]; col[surf] = tmp; pt = painted[surf]; pt[use] = True; painted[surf] = pt; rw = raw[surf]; rw[use] = 1.0; raw[surf] = rw; hero_n = int(use.sum())
    except Exception as ex:
        print("hero skipped", ex); hero_n = 0
else: hero_n = 0
good = surf & painted & (raw >= GRAZE); un = surf & ~good
if un.any() and good.any():
    pi = np.argwhere(good); zw = 3.0; sc3 = np.array([1, 1, zw]); _, ii = cKDTree(pi * sc3).query(np.argwhere(un) * sc3); col[un] = col[tuple(pi[ii].T)]
samp = col[surf]; _, _, pal = cv2.kmeans(samp[:: max(1, len(samp) // 120000)].astype(np.float32), NCOL, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 30, 0.5), 3, cv2.KMEANS_PP_CENTERS)
colg = np.full(occ.shape, -1, np.int16); si = np.argwhere(surf); cs = col[surf]
for a in range(0, len(si), 200000): colg[tuple(si[a:a + 200000].T)] = ((cs[a:a + 200000, None] - pal[None]) ** 2).sum(-1).argmin(1)
if MAJ:
    lb = colg[surf]; cnts = np.zeros((NCOL, len(lb)), np.int16); sidx = np.zeros(occ.shape, np.int32) - 1; sidx[surf] = np.arange(len(lb)); k3 = np.ones((3, 3, 3))
    new = lb.copy()
    for c in range(NCOL):
        m = (colg == c); cc3 = ndi.convolve(m.astype(np.float32), k3, mode="constant")[surf]; cnts[c] = np.rint(cc3).astype(np.int16)
    own = cnts[lb, np.arange(len(lb))]; top = cnts.argmax(0); sw = (own <= 1) & (cnts[top, np.arange(len(lb))] >= 4); new[sw] = top[sw]; colg[surf] = new
if LABMERGE > 0:
    lab_ = cv2.cvtColor(np.clip(pal, 0, 255).astype(np.float32).reshape(1, -1, 3)[..., ::-1].copy() / 255, cv2.COLOR_BGR2LAB).reshape(-1, 3); use_ = np.bincount(colg[surf], minlength=NCOL); keep = []; remap = np.arange(NCOL)
    for i in np.argsort(-use_):
        if use_[i] == 0: continue
        j = next((j for j in keep if np.linalg.norm(lab_[i] - lab_[j]) < LABMERGE), None)
        if j is None: keep.append(i)
        else: remap[i] = j
    colg[surf] = remap[colg[surf]]
inner = occ & ~surf
if inner.any():
    _, idx = ndi.distance_transform_edt(~surf, return_indices=True); colg[inner] = colg[tuple(i[inner] for i in idx)]
occw, colw = world(occ), world(colg)
if FACES:                     # each side face of a cube takes the colour of the figure that looks straight at it, so the four straight views repeat the figures exactly
    v0 = views["front"]; tb = colg.copy(); bt = to_view(tb, v0); hh, zz = np.where(v0["M"]); cs_ = v0["C"][hh, zz].astype(np.float32); idx_ = np.zeros(len(hh), np.int16)   # top and bottom faces: the front figure's colour at that column and height, run through the depth (clean bands instead of speckle)
    for a in range(0, len(hh), 200000): idx_[a:a + 200000] = ((cs_[a:a + 200000, None] - pal[None]) ** 2).sum(-1).argmin(1)
    if TOPEXT: bt[hh, :, zz] = idx_[:, None]
    tbw = world(tb); fcol = {(2, 1): tbw, (2, -1): tbw}; left_ = {(a_, s_) for a_ in (0, 1) for s_ in (1, -1)}
    if FTH > 0:               # broad surface direction for the facing test (NSIG cubes of blur), so small raised details such as buckles, snouts and eyes do not flip it
        nrmf = -np.stack(np.gradient(ndi.gaussian_filter(occ.astype(np.float32), NSIG)), -1); nrmf = nrmf / (np.linalg.norm(nrmf, axis=-1, keepdims=True) + 1e-6)
    def seen(v):
        b = to_view(occ, v); cov = b.any(1); first = b.argmax(1); hh, zz = np.where(cov & v["M"]); cs_ = v["C"][hh, zz].astype(np.float32); idx_ = np.zeros(len(hh), np.int16)
        for a in range(0, len(hh), 200000): idx_[a:a + 200000] = ((cs_[a:a + 200000, None] - pal[None]) ** 2).sum(-1).argmin(1)
        return hh, first[hh, zz], zz, (remap[idx_] if LABMERGE > 0 else idx_)
    base = colg.copy()        # a side face no figure looks straight at takes the colour its cube shows to a figure that does see the cube (front first), so stair steps do not band
    if FBASE and FTH <= 0:
        for kk in ("left", "right", "back", "front"):
            hh, dd, zz, ix = seen(views[kk]); to_view(base, views[kk])[hh, dd, zz] = ix
    gfc = {}
    for kk, v in views.items():
        fc = base.copy(); b = to_view(occ, v); cov = b.any(1); first = b.argmax(1); hh, zz = np.where(cov & v["M"]); cs_ = v["C"][hh, zz].astype(np.float32); idx_ = np.zeros(len(hh), np.int16)
        for a in range(0, len(hh), 200000): idx_[a:a + 200000] = ((cs_[a:a + 200000, None] - pal[None]) ** 2).sum(-1).argmin(1)
        if LABMERGE > 0: idx_ = remap[idx_]
        if FTH > 0 and (kk != "front" or FTHF):   # the front figure always paints the faces it sees (faces live there; FTHF=1 applies the test to it too). Otherwise only where the surface really faces this figure; a slope turned away keeps its cube colour (the colour of the figure it faces), as a real object would show it foreshortened
            tdir = np.zeros(3, np.float32); tdir[1 if v["h"] == 0 else 0] = -1.0 if v["near0"] else 1.0; ok_ = to_view(nrmf @ tdir, v)[hh, first[hh, zz], zz] > FTH; hh, zz, idx_ = hh[ok_], zz[ok_], idx_[ok_]
        to_view(fc, v)[hh, first[hh, zz], zz] = idx_
        ga = 1 if v["h"] == 0 else 0; gs_ = -1 if v["near0"] else 1; gfc[(ga, gs_)] = fc
        if kk == "front": fkey = (ga, gs_)
    if STAIR > 0:             # stair steps on a slanted surface: where a cube shows both a front or back face and a side face, both take the colour of the direction the surface mostly faces
        from scipy.ndimage import uniform_filter       # (counted from the exposed faces around it), so a slope reads as one drawing instead of two interleaved line by line
        def expo(g_, s_):
            nb_ = np.zeros_like(occ); sl_a = [slice(None)] * 3; sl_b = [slice(None)] * 3
            if s_ == 1: sl_a[g_] = slice(None, -1); sl_b[g_] = slice(1, None)
            else: sl_a[g_] = slice(1, None); sl_b[g_] = slice(None, -1)
            nb_[tuple(sl_a)] = occ[tuple(sl_b)]; return occ & ~nb_
        EX = {k_: expo(*k_) for k_ in gfc}; win = (STAIRW, STAIRW, 3)
        nD = sum(uniform_filter(EX[k_].astype(np.float32), win) for k_ in EX if k_[0] == 1); nU = sum(uniform_filter(EX[k_].astype(np.float32), win) for k_ in EX if k_[0] == 0)
        new_ = {k_: gfc[k_].copy() for k_ in gfc}
        for kd in [k_ for k_ in gfc if k_[0] == 1]:
            for ku in [k_ for k_ in gfc if k_[0] == 0]:
                both = EX[kd] & EX[ku]; other_d = EX.get((1, -kd[1]), np.zeros_like(occ)); other_u = EX.get((0, -ku[1]), np.zeros_like(occ))
                md = both & (nD > STAIR * nU) & ~other_d; new_[ku][md] = gfc[kd][md]          # slope faces front or back: the side face follows it
                mu = both & (nU > STAIR * nD) & ~other_u; new_[kd][mu] = gfc[ku][mu]          # slope faces a side: the front or back face follows it
        gfc = new_
    if TOPRIM:                # top and bottom faces: the colour of the nearest side face in the same layer (a top continues its own rim), instead of a figure's colour run through the depth
        rim = np.full(occ.shape, -1, np.int16); nbs = {(0, 1): (slice(1, None), slice(None)), (0, -1): (slice(None, -1), slice(None)), (1, 1): (slice(None), slice(1, None)), (1, -1): (slice(None), slice(None, -1))}
        for k_ in sorted(gfc, key=lambda k_: 0 if k_ == fkey else 1, reverse=True):      # the front figure's faces written last, so they win at corners
            g_, s_ = k_; nb_ = np.zeros_like(occ); a_ = [slice(None)] * 3; b_ = [slice(None)] * 3
            if s_ == 1: a_[g_] = slice(None, -1); b_[g_] = slice(1, None)
            else: a_[g_] = slice(1, None); b_[g_] = slice(None, -1)
            nb_[tuple(a_)] = occ[tuple(b_)]; ex_ = occ & ~nb_; rim[ex_] = gfc[k_][ex_]
        tb2 = tb.copy()
        for z_ in range(occ.shape[2]):
            src = rim[:, :, z_] >= 0
            if not src.any(): continue
            _, (i0, i1) = ndi.distance_transform_edt(~src, return_indices=True); lay = rim[:, :, z_][i0, i1]; m_ = occ[:, :, z_]; tb2[:, :, z_][m_] = lay[m_]
        if HTOP and hero_grid is not None and hero_used >= HMIN:      # up-facing faces the hero figure sees take its colour: the one drawing of those surfaces the board has
            sf_, hs_, hc_ = hero_grid; upx = np.zeros_like(occ); upx[:, :, :-1] = occ[:, :, 1:]; upx = (occ & ~upx).ravel()[sf_] & hs_; cs_ = hc_[upx].astype(np.float32); ix_ = np.zeros(len(cs_), np.int16)
            for a in range(0, len(cs_), 200000): ix_[a:a + 200000] = ((cs_[a:a + 200000, None] - pal[None]) ** 2).sum(-1).argmin(1)
            flat_ = tb2.ravel().copy(); flat_[sf_[upx]] = remap[ix_] if LABMERGE > 0 else ix_; tb2 = flat_.reshape(occ.shape)
        tbw = world(tb2); fcol[(2, 1)] = tbw; fcol[(2, -1)] = world(tb2 if not HTOP else tb2)
    for (ga, gs_), fc in gfc.items():
        key = ((au, ad)[ga], int(gs_ * (su, sd)[ga])); fcol[key] = world(fc); left_.discard(key)
    for key in left_: fcol[key] = colw
    if T3D:                   # a textured generated model as the colour of the faces no figure looks straight at: tops and bottoms (T3TOP=1), and side faces on a surface turned more than acos(T3TH) from their own direction (stair steps of a slope)
        z3 = np.load(os.path.join(D, T3D, "points.npz")); P3 = z3["P"].astype(np.float64); C3 = z3["C"].astype(np.float32); iw = np.argwhere(occw); lo_ = origin + iw.min(0) * size; hi_ = origin + (iw.max(0) + 1) * size
        P3 = (P3 - P3.min(0)) / np.ptp(P3, 0) * (hi_ - lo_) + lo_; surfw = world(surf); sw_ = np.argwhere(surfw); _, nn_ = cKDTree(P3).query(origin + (sw_ + 0.5) * size, k=T3K); c3 = np.median(C3[nn_].reshape(len(sw_), -1, 3), 1).astype(np.float32); i3 = np.zeros(len(sw_), np.int16)
        for a in range(0, len(sw_), 200000): i3[a:a + 200000] = ((c3[a:a + 200000, None] - pal[None]) ** 2).sum(-1).argmin(1)
        if LABMERGE > 0: i3 = remap[i3]
        t3w = np.full(occw.shape, -1, np.int16); t3w[tuple(sw_.T)] = i3
        if T3TOP:
            for key in ((2, 1), (2, -1)): g3 = fcol[key].copy(); g3[surfw] = t3w[surfw]; fcol[key] = g3
        if T3TH > -1:
            nw = -np.stack(np.gradient(ndi.gaussian_filter(occw.astype(np.float32), T3SIG)), -1); nw = nw / (np.linalg.norm(nw, axis=-1, keepdims=True) + 1e-6)
            for key in [k_ for k_ in fcol if k_[0] != 2]:
                m3 = surfw & (nw[..., key[0]] * key[1] < T3TH); g3 = fcol[key].copy(); g3[m3] = t3w[m3]; fcol[key] = g3
    Vq, Q, qc = mesh(occw, fcol, size, origin)
else:
    Vq, Q, qc = mesh(occw, colw, size, origin)
ijk = np.argwhere(occw)
np.savez_compressed(os.path.join(OUT, "cubes.npz"), ijk=ijk, col=colw[occw], palette=pal.astype(np.uint8), size=size, origin=origin)
np.savez_compressed(os.path.join(OUT, "cubes_mesh.npz"), V=Vq, Q=Q, qc=qc, palette=pal.astype(np.uint8))
sheet(Vq, Q, qc, pal, st, os.path.join(D, "board1"), os.path.join(OUT, ID + "_cube_views.jpg"))
info = dict(source=SRC, cubes_tall=TALL, grid=[int(x) for x in occw.shape], cubes=int(len(ijk)), quads=int(len(Q)), triangles=int(len(Q) * 2), palette_colours=int(len(np.unique(colg[surf]))), outline_agreement=agree, outline_agreement_prefit=pre,
            figures_mirrored=flipped, white_gap_pixels_removed=WG[0], hero_fit_iou=hero_used, hero_camera=hero_cam, hero_cubes=hero_n, cut_below_cubes=int(zs0), env={k: E(k) for k in ("DIL", "LOOSE", "ELL", "ELLN", "WARP", "NRM", "MAJ", "HERO", "HEROUP", "VBIAS", "LABMERGE", "NCOL", "TALL", "CUTBELOW") if E(k)})
json.dump(info, open(os.path.join(OUT, "stats.json"), "w"), indent=1); print(ID, info)
