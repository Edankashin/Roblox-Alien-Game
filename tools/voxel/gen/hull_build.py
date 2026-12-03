"""Visual-hull cube model of the Thunderhog from its concept-sheet views.

python3 -I hull_build.py --H 96 --el 5 --tag 1 [--quick]
Inputs: round2/turn_*.png (RGBA, 4x), round1/benchmark_cut.png (hero).
Outputs in round3/: cubes_<tag>.npz, turn_compare_r<tag>.jpg, fits_<tag>.json.
World: y up, ground y=0, creature faces +z. Camera azimuth a: camera at
(sin a, ., cos a); a=+90 sees the creature's left side. Orthographic.
"""
import argparse, json, os, sys
import numpy as np, cv2
from PIL import Image
from scipy import ndimage as ndi

ROOT = '/Users/edankashin/Roblox-Alien-Game/media/models-v2/Thunderhog'
OUT = ROOT + '/round3'
D = 2  # geometry works at 1/D of the 4x cut-outs
VIEWS = {  # name: (file, azimuth)
    'front': ('turn_front', 0.0), 'q3right': ('turn_q3right', -45.0),
    'side': ('turn_side', 90.0), 'back': ('turn_back', 180.0),
    'q3left': ('turn_q3left', 45.0)}
WMIN = float(os.environ.get('WMIN', '0.35'))
HS = float(os.environ.get('HS', '0.3'))
AZ3 = float(os.environ.get('AZ3', '45'))
VIEWS['q3right'] = (VIEWS['q3right'][0], -AZ3); VIEWS['q3left'] = (VIEWS['q3left'][0], AZ3)
FREE_AZ = {'front': 0.0, 'q3right': float(os.environ.get('AZR', '8')), 'q3left': float(os.environ.get('AZR', '8')), 'back': 8.0}
ORDER = ['front', 'q3right', 'side', 'back', 'q3left']


def load_views():
    V = {}
    for k, (f, az) in VIEWS.items():
        im = np.array(Image.open(f'{ROOT}/round2/{f}.png').convert('RGBA'))
        a = im[..., 3] > 128
        # drop tiny specks
        lab, n = ndi.label(a)
        if n > 1:
            sz = ndi.sum(a, lab, range(1, n + 1))
            keep = np.isin(lab, 1 + np.where(sz > 0.002 * a.sum())[0])
            a = keep
        full = im[..., :3]
        small = cv2.resize(a.astype(np.uint8), (a.shape[1] // D, a.shape[0] // D), interpolation=cv2.INTER_AREA) > 0.5 * 1
        small = cv2.resize(a.astype(np.float32), (a.shape[1] // D, a.shape[0] // D), interpolation=cv2.INTER_AREA) > 0.5
        V[k] = dict(az=VIEWS[k][1], mask=small, rgb=full, fmask=a)
    return V


def load_hero():
    im = np.array(Image.open(f'{ROOT}/round1/benchmark_cut.png').convert('RGBA'))
    rgb = im[..., :3].astype(np.float32) / 255
    a = im[..., 3] > 128
    mx = rgb.max(2); mn = rgb.min(2)
    sat = (mx - mn) / np.maximum(mx, 1e-3)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    glow = (mx > 0.85) & (sat > 0.10) & (sat < 0.55) & (b > r + 0.12) & (g > r + 0.05)
    grass = (g > r + 0.08) & (g > b + 0.05)
    m = a & ~glow & ~grass
    m = ndi.binary_opening(m, np.ones((3, 3)))
    lab, n = ndi.label(m)
    sz = ndi.sum(m, lab, range(1, n + 1))
    m = lab == (1 + int(np.argmax(sz)))
    m = ndi.binary_fill_holes(ndi.binary_closing(m, np.ones((3, 3))))
    return dict(mask=m, rgb=im[..., :3])


def basis(az, el):
    a, e = np.radians(az), np.radians(el)
    r = np.array([np.cos(a), 0, -np.sin(a)])
    u = np.array([-np.sin(a) * np.sin(e), np.cos(e), -np.cos(a) * np.sin(e)])
    c = np.array([np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e)])
    return r, u, c


def project(P, az, el, s, ox, oy):
    r, u, c = basis(az, el)
    return ox + s * (P @ r), oy - s * (P @ u), P @ c


def silhouette(P, az, el, s, ox, oy, shape, k=None):
    col, row, _ = project(P, az, el, s, ox, oy)
    ci = np.round(col).astype(int); ri = np.round(row).astype(int)
    ok = (ci >= 0) & (ci < shape[1]) & (ri >= 0) & (ri < shape[0])
    m = np.zeros(shape, np.uint8)
    m[ri[ok], ci[ok]] = 1
    k = k or max(2, int(round(s * 1.1)))
    return cv2.dilate(m, np.ones((k, k), np.uint8)) > 0


def iou(a, b):
    u = (a | b).sum()
    return float((a & b).sum() / u) if u else 0.0


def inside(coords, az, el, p, mask):
    col, row, _ = project(coords, az, el, p['s'], p['ox'], p['oy'])
    ci = np.round(col).astype(int); ri = np.round(row).astype(int)
    ok = (ci >= 0) & (ci < mask.shape[1]) & (ri >= 0) & (ri < mask.shape[0])
    res = np.zeros(len(coords), bool)
    res[ok] = mask[ri[ok], ci[ok]]
    return res


def refine(P, az, el, p, mask, free_ox=True, srange=None, free_az=0.0, free_oy=True, steps=(8, 4, 2, 1), ds=(0.04, 0.02, 0.01), cycles=2):
    best = dict(p)
    f = lambda q: iou(silhouette(P, q['az'], el, q['s'], q['ox'], q['oy'], mask.shape), mask)
    sc = f(best)
    for _ in range(cycles):
        for st, dd in zip(steps, list(ds) + [0.005]):
            improved = True
            while improved:
                improved = False
                cands = []
                if free_oy:
                    for dy in (-st, st): cands.append(dict(best, oy=best['oy'] + dy))
                if free_ox:
                    for dx in (-st, st): cands.append(dict(best, ox=best['ox'] + dx))
                if free_az:
                    for da in (-st / 4, st / 4):
                        if abs(best['az'] + da - az) <= free_az: cands.append(dict(best, az=best['az'] + da))
                for m in (1 - dd, 1 + dd):
                    if srange is None or srange[0] <= best['s'] * m <= srange[1]: cands.append(dict(best, s=best['s'] * m))
                for q in cands:
                    v = f(q)
                    if v > sc + 1e-5:
                        sc, best, improved = v, q, True
    return best, sc


def build(H, el, rounds=3, log=print):
    V = load_views()
    X, Y, Z = int(1.15 * H), H + 6, int(1.3 * H)
    xs = np.arange(X) + 0.5 - X / 2; ys = np.arange(Y) + 0.5; zs = np.arange(Z) + 0.5 - Z / 2
    gx, gy, gz = np.meshgrid(xs, ys, zs, indexing='ij')
    coords = np.stack([gx.ravel(), gy.ravel(), gz.ravel()], 1).astype(np.float32)
    del gx, gy, gz
    par = {}
    for k in ORDER:
        m = V[k]['mask']; ys_, xs_ = np.where(m)
        h = ys_.max() - ys_.min()
        par[k] = dict(az=VIEWS[k][1], s=h / H * 0.97, ox=(xs_.min() + xs_.max()) / 2, oy=float(ys_.max()) - 0.5)
    par0 = {k: dict(v) for k, v in par.items()}
    dm = {k: ndi.binary_dilation(V[k]['mask'], np.ones((3, 3))) for k in ORDER}
    ins = {k: inside(coords, par[k]['az'], el, par[k], dm[k]) for k in ORDER}
    hist = []
    for rd in range(rounds):
        for k in ORDER:
            others = np.ones(len(coords), bool)
            for o in ORDER:
                if o != k: others &= ins[o]
            P = coords[others]
            free = k not in ('front', 'side')
            if k == 'front': s0 = par0[k]['s']; par[k], sc = refine(P, 0.0, el, par[k], V[k]['mask'], free_ox=False, srange=(s0 * 0.995, s0 * 1.005), free_az=FREE_AZ['front'], free_oy=False); ins[k] = inside(coords, par[k]['az'], el, par[k], dm[k]); log(f'  round {rd} front: iou={sc:.3f} az={par[k][chr(97)+chr(122)]:.1f}'); continue  # gauge: body axis from front, length axis from side
            s0 = par0[k]['s']
            par[k], sc = refine(P, VIEWS[k][1], el, par[k], V[k]['mask'], free_ox=free, srange=(s0 * 0.93, s0 * 1.07), free_az=FREE_AZ.get(k, 0.0), free_oy=(k != 'front'))
            ins[k] = inside(coords, par[k]['az'], el, par[k], dm[k])
            log(f'  round {rd} {k}: iou(hull-without-view)={sc:.3f} s={par[k]["s"]:.3f}')
        hull = np.ones(len(coords), bool)
        for o in ORDER: hull &= ins[o]
        log(f'  round {rd}: hull cubes {hull.sum()}')
    vol = hull.reshape(X, Y, Z)
    return V, par, vol, coords, (X, Y, Z)


def clean(vol):
    lab, n = ndi.label(vol)
    if n > 1:
        sz = ndi.sum(vol, lab, range(1, n + 1))
        vol = lab == (1 + int(np.argmax(sz)))
    return ndi.binary_fill_holes(vol)


def vox_pts(vol, shape):
    X, Y, Z = shape
    ijk = np.argwhere(vol)
    P = np.stack([ijk[:, 0] + 0.5 - X / 2, ijk[:, 1] + 0.5, ijk[:, 2] + 0.5 - Z / 2], 1).astype(np.float32)
    return ijk, P


def fit_hero(P, hero, H):
    m = hero['mask']; ys_, xs_ = np.where(m)
    hh = ys_.max() - ys_.min()
    best = None
    for az in range(-75, -24, 5):
        for el in (0, 5, 10, 15, 20, 25):
            p = dict(s=hh / H * 0.97, ox=float(xs_.mean()), oy=float(ys_.max()))
            col, row, _ = project(P, az, el, p['s'], 0, 0)
            # align by centroid in x and bottom in y
            p['ox'] = float(xs_.mean() - col.mean()); p['oy'] = float(ys_.max() - row.max())
            sc = iou(silhouette(P, az, el, p['s'], p['ox'], p['oy'], m.shape), m)
            if best is None or sc > best[0]: best = (sc, az, el, p)
    sc, az, el, p = best
    # refine az/el/scale/offset
    f = lambda a, e, q: iou(silhouette(P, a, e, q['s'], q['ox'], q['oy'], m.shape), m)
    for st, da, de, dd in ((6, 4, 3, 0.04), (3, 2, 2, 0.02), (2, 1, 1, 0.01), (1, 1, 0.5, 0.005)):
        imp = True
        while imp:
            imp = False
            cands = [(az + da, el, p), (az - da, el, p), (az, el + de, p), (az, el - de, p)]
            cands += [(az, el, dict(p, ox=p['ox'] + st)), (az, el, dict(p, ox=p['ox'] - st)),
                      (az, el, dict(p, oy=p['oy'] + st)), (az, el, dict(p, oy=p['oy'] - st)),
                      (az, el, dict(p, s=p['s'] * (1 + dd))), (az, el, dict(p, s=p['s'] * (1 - dd)))]
            for a, e, q in cands:
                v = f(a, e, q)
                if v > sc + 1e-5: sc, az, el, p, imp = v, a, e, q, True
    return dict(az=az, el=el, **p, iou=sc)


def kmeans_lab(lab, k, it=20, seed=0):
    rng = np.random.default_rng(seed)
    C = [lab[rng.integers(len(lab))]]
    for _ in range(k - 1):
        d = np.min([((lab - c) ** 2).sum(1) for c in C], 0)
        C.append(lab[rng.choice(len(lab), p=d / d.sum())])
    C = np.array(C)
    for _ in range(it):
        a = ((lab[:, None] - C[None]) ** 2).sum(2).argmin(1)
        for j in range(k):
            if (a == j).any(): C[j] = lab[a == j].mean(0)
    return C


def rgb2lab(rgb):
    c = rgb.astype(np.float64) / 255
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    M = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ M.T / np.array([0.95047, 1, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def lab2rgb(lab):
    fy = (lab[..., 0] + 16) / 116; fx = fy + lab[..., 1] / 500; fz = fy - lab[..., 2] / 200
    f = lambda t: np.where(t ** 3 > 0.008856, t ** 3, (t - 16 / 116) / 7.787)
    xyz = np.stack([f(fx) * 0.95047, f(fy), f(fz) * 1.08883], -1)
    M = np.linalg.inv(np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]]))
    c = np.clip(xyz @ M.T, 0, 1)
    c = np.where(c > 0.0031308, 1.055 * c ** (1 / 2.4) - 0.055, 12.92 * c)
    return np.clip(np.round(c * 255), 0, 255).astype(np.uint8)


NORM = np.array([[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]], np.float32)


def exposed(vol):
    pad = np.pad(vol, 1)
    ex = []
    for n in NORM.astype(int):
        sh = np.roll(pad, tuple(-n), (0, 1, 2))[1:-1, 1:-1, 1:-1]
        ex.append(vol & ~sh)
    return np.stack(ex, -1)  # X,Y,Z,6


def sample(vol, shape, V, hero, hp, par, el):
    """Per view: visibility weight w (n,) (-1 = not seen) and median rgb (n,3) of the cube's best facing face."""
    ijk, P = vox_pts(vol, shape)
    ex = exposed(vol)[tuple(ijk.T)]
    S = np.where(ex.any(1))[0]
    views = [(par[k]['az'], el, par[k], V[k]['rgb'], V[k]['fmask'], D) for k in ORDER]
    views.append((hp['az'], hp['el'], dict(s=hp['s'], ox=hp['ox'], oy=hp['oy']), hero['rgb'], hero['mask'], 1))
    n = len(P)
    W = np.full((len(views), n), -1.0, np.float32)
    RGB = np.zeros((len(views), n, 3), np.float32)
    for vi, (az, e, p, img, fm, dd) in enumerate(views):
        r, u, c = basis(az, e)
        col, row, dep = project(P[S], az, e, p['s'], p['ox'], p['oy'])
        H_, W_ = fm.shape[0] // dd, fm.shape[1] // dd
        zb = np.full((H_, W_), -1e9, np.float32)
        k = max(1, int(np.ceil(p['s'])))
        ci = np.round(col).astype(int); ri = np.round(row).astype(int)
        for dy in range(-(k // 2), k - k // 2):
            for dx in range(-(k // 2), k - k // 2):
                cc, rr = ci + dx, ri + dy
                ok = (cc >= 0) & (cc < W_) & (rr >= 0) & (rr < H_)
                np.maximum.at(zb, (rr[ok], cc[ok]), dep[ok])
        ok = (ci >= 0) & (ci < W_) & (ri >= 0) & (ri < H_)
        vis = np.zeros(len(S), bool)
        vis[ok] = dep[ok] >= zb[ri[ok], ci[ok]] - 1.0
        dots = NORM @ c
        fd = np.where(ex[S], dots[None], -9)
        fb = fd.argmax(1); w = fd.max(1)
        fc = P[S] + 0.5 * NORM[fb]
        col2, row2, _ = project(fc, az, e, p['s'], p['ox'], p['oy'])
        hs = max(1.0, HS * p['s'] * dd)
        for q, i in enumerate(S):
            if not vis[q] or w[q] < WMIN: continue
            cx, cy = col2[q] * dd, row2[q] * dd
            x0, y0 = max(int(round(cx - hs)), 0), max(int(round(cy - hs)), 0)
            x1, y1 = int(round(cx + hs)) + 1, int(round(cy + hs)) + 1
            sub = img[y0:y1, x0:x1]; sm = fm[y0:y1, x0:x1]
            if sm.sum() < 2: continue
            W[vi, i] = w[q]; RGB[vi, i] = np.median(sub[sm], 0)
    return ijk, S, W, RGB


def choose(ijk, W, RGB, pal_lab, shape, hero_min=0.45, only=None):
    n = W.shape[1]
    nv = W.shape[0]
    score = W.copy()
    rel = float(os.environ.get('HERO_REL', '0.85'))
    other = W[:nv - 1].max(0)
    score[nv - 1] = np.where((W[nv - 1] >= hero_min) & (W[nv - 1] >= rel * other), W[nv - 1] + 1000, -1)  # hero wins where it sees well
    if only is not None:
        for v in range(nv):
            if v not in only: score[v] = -1
    bv = score.argmax(0); bs = score.max(0)
    have = bs > 0
    if os.environ.get('CONS', '1') == '1':
        lab_all = rgb2lab(RGB.reshape(-1, 3)).reshape(nv, n, 3)
        ww = np.where(W >= WMIN, W, 0.0) ** 2
        if only is not None:
            for v in range(nv):
                if v not in only: ww[v] = 0
        cost = np.zeros((nv, n))
        for a in range(nv):
            for b in range(nv):
                cost[a] += ww[b] * np.sqrt(((lab_all[a] - lab_all[b]) ** 2).sum(1))
        cost[ww == 0] = 1e9
        bv = cost.argmin(0); have = ww.max(0) > 0
    rgb = RGB[bv, np.arange(n)]
    lab = rgb2lab(rgb[have])
    idx = ((lab[:, None] - pal_lab[None]) ** 2).sum(2).argmin(1)
    cidx = np.full(n, -1, np.int32)
    cidx[np.where(have)[0]] = idx
    from scipy.spatial import cKDTree
    X, Y, Z = shape
    P = np.stack([ijk[:, 0], ijk[:, 1], ijk[:, 2]], 1).astype(np.float32)
    seen = np.where(cidx >= 0)[0]
    miss = np.where(cidx < 0)[0]
    if len(miss):
        _, nn = cKDTree(P[seen]).query(P[miss])
        cidx[miss] = cidx[seen[nn]]
    return cidx, len(seen)


def inconsistent(W, RGB, thr=45.0, wmin=0.55):
    """cubes whose well-seen views disagree strongly (Lab distance of the sampled colours)"""
    nv, n = W.shape
    ok = W >= wmin
    ok[nv - 1] = W[nv - 1] >= 0.45
    lab = rgb2lab(RGB.reshape(-1, 3)).reshape(nv, n, 3)
    bad = np.zeros(n, bool)
    for a in range(nv):
        for b in range(a + 1, nv):
            both = ok[a] & ok[b]
            d = np.sqrt(((lab[a] - lab[b]) ** 2).sum(1))
            bad |= both & (d > thr)
    return bad



def render(ijk, cidx, pal_rgb, shape, az, el, s, ox, oy, hw, f=1, shade=True, exv=None):
    X, Y, Z = shape
    P = np.stack([ijk[:, 0] + 0.5 - X / 2, ijk[:, 1] + 0.5, ijk[:, 2] + 0.5 - Z / 2], 1).astype(np.float32)
    r, u, c = basis(az, el)
    s, ox, oy = s * f, ox * f, oy * f
    img = np.zeros((hw[0] * f, hw[1] * f, 3), np.uint8)
    cov = np.zeros(img.shape[:2], np.uint8)
    dep = P @ c
    order = np.argsort(dep)  # far first
    order = order[exv[order].any(1)]
    # faces: (axis idx in NORM, shade)
    fx = 0 if c[0] > 0 else 1
    fz = 4 if c[2] > 0 else 5
    faces = []
    sx, sz = abs(c[0]), abs(c[2])
    faces.append((fx, 0.85 if sx >= sz else 0.7)); faces.append((fz, 0.85 if sz > sx else 0.7))
    if c[1] > 1e-6: faces.append((2, 1.0))
    ev = exposed(np.zeros(shape, bool)) if exv is None else exv
    exf = ev
    corners = {0: [(.5, -.5, -.5), (.5, .5, -.5), (.5, .5, .5), (.5, -.5, .5)],
               1: [(-.5, -.5, -.5), (-.5, .5, -.5), (-.5, .5, .5), (-.5, -.5, .5)],
               2: [(-.5, .5, -.5), (.5, .5, -.5), (.5, .5, .5), (-.5, .5, .5)],
               4: [(-.5, -.5, .5), (.5, -.5, .5), (.5, .5, .5), (-.5, .5, .5)],
               5: [(-.5, -.5, -.5), (.5, -.5, -.5), (.5, .5, -.5), (-.5, .5, -.5)]}
    cn = {k: np.array(v, np.float32) for k, v in corners.items()}
    Pc = ijk
    for q in order:
        e6 = exf[q]
        for fi, sh in faces:
            if not e6[fi]: continue
            pts = P[q] + cn[fi]
            col = ox + s * (pts @ r); row = oy - s * (pts @ u)
            poly = np.stack([col, row], 1)
            colr = pal_rgb[cidx[q]].astype(np.float32) * (sh if shade else 1.0)
            poly_i = np.round(poly * 16).astype(np.int32)
            cv2.fillConvexPoly(img, poly_i, tuple(int(v) for v in colr), lineType=cv2.LINE_8, shift=4)
            cv2.fillConvexPoly(cov, poly_i, 1, lineType=cv2.LINE_8, shift=4)
    return img, cov > 0


def run(H, el, tag, quick=False, rounds=3):
    os.makedirs(OUT, exist_ok=True)
    log = lambda *a: print(*a, flush=True)
    log(f'== H={H} el={el}')
    V, par, vol, coords, shape = build(H, el, rounds, log)
    del coords
    vol = clean(vol)
    ijk, P = vox_pts(vol, shape)
    res = {}
    for k in ORDER:
        p = par[k]
        res[k] = iou(silhouette(P, par[k]['az'], el, p['s'], p['ox'], p['oy'], V[k]['mask'].shape), V[k]['mask'])
    log('  turnaround hull iou', {k: round(v, 3) for k, v in res.items()}, 'mean', round(np.mean(list(res.values())), 3), 'cubes', len(P))
    hero = load_hero()
    hp = fit_hero(P, hero, H)
    log('  hero fit', {k: (round(v, 3) if isinstance(v, float) else v) for k, v in hp.items()})
    # carve with the hero
    col, row, _ = project(P, hp['az'], hp['el'], hp['s'], hp['ox'], hp['oy'])
    hm = ndi.binary_dilation(hero['mask'], np.ones((3, 3)), iterations=max(1, int(round(0.6 * hp['s']))))
    ci = np.round(col).astype(int); ri = np.round(row).astype(int)
    okp = (ci >= 0) & (ci < hm.shape[1]) & (ri >= 0) & (ri < hm.shape[0])
    keep = np.zeros(len(P), bool); keep[okp] = hm[ri[okp], ci[okp]]
    vol2 = np.zeros_like(vol); vol2[tuple(ijk[keep].T)] = True
    vol2 = clean(vol2)
    ijk, P = vox_pts(vol2, shape)
    log('  after hero carve cubes', len(P))
    hp['iou_after'] = iou(silhouette(P, hp['az'], hp['el'], hp['s'], hp['ox'], hp['oy'], hero['mask'].shape), hero['mask'])
    log('  hero iou after carve', round(hp['iou_after'], 3))
    for k in ORDER:
        p = par[k]
        res[k] = iou(silhouette(P, par[k]['az'], el, p['s'], p['ox'], p['oy'], V[k]['mask'].shape), V[k]['mask'])
    log('  final turnaround iou', {k: round(v, 3) for k, v in res.items()})
    out = dict(H=H, el=el, grid=list(shape), cubes=len(P), views={k: dict(**par[k], iou=res[k]) for k in ORDER}, hero=hp)
    if quick:
        return out
    # palette from hero
    hr = hero['rgb'][hero['mask']]
    rng = np.random.default_rng(1)
    samp = hr[rng.choice(len(hr), min(20000, len(hr)), replace=False)]
    C = kmeans_lab(rgb2lab(samp), 14)
    pal_rgb = lab2rgb(C); pal_lab = rgb2lab(pal_rgb)
    only = os.environ.get('HULL_ONLY')
    only = [int(x) for x in only.split(',')] if only else None
    passes = int(os.environ.get('HULL_CARVE', '0'))
    thr = float(os.environ.get('HULL_THR', '45'))
    for ps in range(passes):
        ijk, S, W, RGB = sample(vol2, shape, V, hero, hp, par, el)
        bad = np.where(inconsistent(W, RGB, thr))[0]
        if len(bad) > 0.12 * len(S): bad = np.random.default_rng(ps).choice(bad, int(0.12 * len(S)), replace=False)
        v3 = vol2.copy(); v3[tuple(ijk[bad].T)] = False
        v3 = clean(v3)
        log(f'  carve pass {ps}: removed {int(vol2.sum() - v3.sum())} of {len(S)} shell cubes')
        vol2 = v3
    ijk, S, W, RGB = sample(vol2, shape, V, hero, hp, par, el)
    cidx, nseen = choose(ijk, W, RGB, pal_lab, shape, only=only)
    nsurf = len(S)
    log('  coloured: seen surface/shell', nseen, nsurf)
    P = vox_pts(vol2, shape)[1]
    for k in ORDER:
        p = par[k]
        res[k] = iou(silhouette(P, par[k]['az'], el, p['s'], p['ox'], p['oy'], V[k]['mask'].shape), V[k]['mask'])
    # render + metrics
    ev = exposed(vol2)[tuple(ijk.T)]
    full_ev = ev
    tiles_top, tiles_bot = [], []
    metrics = {}
    specs = [(k, par[k]['az'], el, par[k], V[k]['mask'].shape, V[k]['rgb'], V[k]['fmask']) for k in ORDER]
    specs.append(('hero', hp['az'], hp['el'], dict(s=hp['s'], ox=hp['ox'], oy=hp['oy']), hero['mask'].shape, hero['rgb'], hero['mask']))
    for name, az, e, p, shp, rgbfull, fm in specs:
        flat, cov = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, 1, False, full_ev)
        ref_mask = V[name]['mask'] if name != 'hero' else hero['mask']
        ov = iou(cov, ref_mask)
        # colour error
        if name == 'hero': ref = rgbfull
        else: ref = cv2.resize(rgbfull, (shp[1], shp[0]), interpolation=cv2.INTER_AREA)
        both = ndi.binary_erosion(cov & ref_mask, np.ones((3, 3)))
        a = rgb2lab(cv2.blur(ref, (3, 3))); b = rgb2lab(cv2.blur(flat, (3, 3)))
        de = float(np.sqrt(((a - b) ** 2).sum(2))[both].mean()) if both.any() else -1
        metrics[name] = dict(overlap=round(ov, 4), deltaE=round(de, 2))
        f = 2 if name != 'hero' else 1
        sh_img, sh_cov = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, f, True, full_ev)
        bg = np.full(sh_img.shape, (60, 200, 60), np.uint8); bg[sh_cov] = sh_img[sh_cov]
        # top: sheet view on same green
        if name == 'hero': rr = rgbfull.copy(); rr[~hero['mask']] = (60, 200, 60)
        else:
            rr = rgbfull.copy(); rr[~fm] = (60, 200, 60); rr = cv2.resize(rr, (bg.shape[1], bg.shape[0]), interpolation=cv2.INTER_AREA)
        th = 300
        sc = th / bg.shape[0]
        tiles_top.append(cv2.resize(rr, (int(bg.shape[1] * sc), th), interpolation=cv2.INTER_AREA))
        tiles_bot.append(cv2.resize(bg, (int(bg.shape[1] * sc), th), interpolation=cv2.INTER_AREA))
    log('  metrics', metrics)
    row1 = np.concatenate(tiles_top, 1); row2 = np.concatenate(tiles_bot, 1)
    Image.fromarray(np.concatenate([row1, row2], 0)).save(f'{OUT}/turn_compare_r{tag}.jpg', quality=88)
    out['metrics'] = metrics
    out['palette'] = ['#%02x%02x%02x' % tuple(c) for c in pal_rgb]
    np.savez_compressed(f'{OUT}/cubes_{tag}.npz', ijk=ijk.astype(np.int16), col=cidx.astype(np.uint8),
                        palette=np.array(out['palette']), size=np.array(shape), origin=np.array([shape[0] / 2, 0, shape[2] / 2]))
    json.dump(out, open(f'{OUT}/fits_{tag}.json', 'w'), indent=1, default=float)
    return out


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--H', type=int, default=96); ap.add_argument('--el', type=float, default=5)
    ap.add_argument('--tag', default='1'); ap.add_argument('--quick', action='store_true')
    ap.add_argument('--rounds', type=int, default=3)
    a = ap.parse_args()
    run(a.H, a.el, a.tag, a.quick, a.rounds)
