"""Round 3c: block-quantised colour sources, surface mode filter, explicit eyes/ears/crown.
python3 -I hull_flat.py --tag K [--B 14] [--passes 3] [--frac 0.6] [--features 1]
Reuses hull_patch.py / hull_build.py; caches the carved hull in round3/_cache_flat.npz.
"""
import os, sys, json, argparse
os.environ.setdefault('AZ3', '35'); os.environ.setdefault('PRIOR', '1.0')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, cv2
from PIL import Image
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
import hull_patch as HP
from hull_patch import *  # noqa

CACHE = OUT + '/_cache_flat.npz'
BOLTS = [('front', (232, 455), 30), ('q3right', (440, 430), 32), ('q3left', (112, 455), 32)]


def pal_index(rgb, pal_lab):
    L = rgb2lab(rgb.reshape(-1, 3))
    return ((L[:, None] - pal_lab[None]) ** 2).sum(2).argmin(1).reshape(rgb.shape[:2])


def quantise(rgb, mask, B, pal_rgb, pal_lab, search=True):
    """each BxB block gets the dominant palette colour of its solid pixels (flat blocks)."""
    idx = pal_index(rgb, pal_lab)
    h, w = mask.shape
    best = None
    offs = [(0, 0)] if not search else [(a, b) for a in range(0, B, 2) for b in range(0, B, 2)]
    for oy, ox in offs:
        H2, W2 = (h - oy) // B, (w - ox) // B
        sub = idx[oy:oy + H2 * B, ox:ox + W2 * B]; m = mask[oy:oy + H2 * B, ox:ox + W2 * B]
        oh = np.zeros((H2, B, W2, B, len(pal_rgb)), np.float32)
        oh[...] = 0
        s4 = sub.reshape(H2, B, W2, B); m4 = m.reshape(H2, B, W2, B)
        cnt = np.stack([((s4 == c) & m4).sum((1, 3)) for c in range(len(pal_rgb))], -1)
        tot = m4.sum((1, 3))
        score = cnt.max(-1).sum() / max(tot.sum(), 1)  # purity
        if best is None or score > best[0]: best = (score, oy, ox, cnt, H2, W2)
    score, oy, ox, cnt, H2, W2 = best
    dom = cnt.argmax(-1)
    out = rgb.copy()
    blk = pal_rgb[dom]  # H2,W2,3
    up = np.repeat(np.repeat(blk, B, 0), B, 1)
    has = np.repeat(np.repeat(cnt.sum(-1) > 0, B, 0), B, 1)
    region = out[oy:oy + H2 * B, ox:ox + W2 * B]
    region[has] = up[has]
    return out, score


def mode_filter(ijk, cidx, protect, passes, frac):
    tr = cKDTree(ijk.astype(np.float32))
    nb = tr.query_ball_point(ijk.astype(np.float32), 1.8)
    nb = [[j for j in l if j != i] for i, l in enumerate(nb)]
    c = cidx.copy()
    for _ in range(passes):
        new = c.copy()
        for i, l in enumerate(nb):
            if protect[i] or len(l) < 4: continue
            cc = np.bincount(c[l], minlength=14)
            m = cc.argmax()
            if m != c[i] and cc[m] >= frac * len(l): new[i] = m
        c = new
    return c, nb


def isolated(cidx, nb):
    n = 0
    for i, l in enumerate(nb):
        if (cidx[l] == cidx[i]).sum() < 2: n += 1
    return n


def front_column_map(ijk):
    """(i,j) -> row index of the front-most (max k) surface cube"""
    order = np.lexsort((ijk[:, 2], ijk[:, 1], ijk[:, 0]))  # ascending k last within i,j
    m = {}
    for r in order: m[(int(ijk[r, 0]), int(ijk[r, 1]))] = r
    return m


def paint_features(ijk, cidx, fpar, shape, pal_rgb, log):
    X, Y, Z = shape
    colmap = front_column_map(ijk)
    pi = lambda rgb: int(((pal_rgb.astype(int) - np.array(rgb)) ** 2).sum(1).argmin())
    YEL, DARK, NAVY, PINK, CYAN, GOLD = pi((250, 225, 40)), pi((30, 30, 40)), pi((18, 31, 79)), pi((229, 136, 132)), pi((96, 204, 246)), pi((246, 196, 26))
    painted = np.zeros(len(ijk), bool)

    def cell(u, v):
        x = (u / D - fpar['ox']) / fpar['s']; y = (fpar['oy'] - v / D) / fpar['s']
        return int(round(x - 0.5 + X / 2)), int(round(y - 0.5))

    def put(i, j, c):
        r = colmap.get((i, j))
        if r is not None: cidx[r] = c; painted[r] = True

    for (u, v) in ((298, 268), (170, 268)):
        i0, j0 = cell(u, v)
        sgn = 1 if u > 232 else -1  # +x eye: inner (snout) side is -x
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1): put(i0 + di, j0 + dj, YEL)
        put(i0 - sgn, j0, DARK)
        for di in range(-2, 3):
            put(i0 + di, j0 + 3 + int(round(0.5 * di * sgn)), NAVY)
    for (u, v) in ((112, 222), (362, 225)):
        i0, j0 = cell(u, v)
        for di in (0, 1):
            for dj in (-1, 0, 1): put(i0 + di, j0 + dj, PINK)
    i0, j0 = cell(238, 128)
    for di in range(-4, 5):
        for dj in range(-4, 5):
            d = abs(di) + abs(dj)
            if d <= 1: put(i0 + di, j0 + dj, CYAN)
            elif d <= 3: put(i0 + di, j0 + dj, GOLD) if d == 3 or d == 2 else None
    log('  explicit features painted cubes', int(painted.sum()))
    return painted


def get_hull(a, log):
    if os.path.exists(CACHE) and not a.rebuild:
        z = np.load(CACHE, allow_pickle=True)
        meta = json.loads(str(z['meta']))
        return z['vol'], meta
    ar = argparse.Namespace(H=96, el=0, tag='cache', landmarks=1, carve=6, thr=35.0, vote=3, wmin=0.3, hero_min=0.5, sigma=2.0, face_r=24.0, hero_bonus=1.0)
    HP.BIAS[:] = [1.5, 1.3, 1.2, 1.0, 1.3, 1.0]
    HP.HS = 0.4
    V, par, vol, coords, shape = build(96, 0, 3, lambda *x: None)
    hero = load_hero()
    hr = hero['rgb'][hero['mask']]
    vol = clean(vol)
    _, P = vox_pts(vol, shape)
    hp = fit_hero(P, hero, 96)
    par, hp, res, th = solve_landmarks(par, hp, 0, log)
    dm = {k: ndi.binary_dilation(V[k]['mask'], np.ones((3, 3))) for k in ORDER}
    hull = np.ones(len(coords), bool)
    for k in ORDER: hull &= inside(coords, par[k]['az'], 0, par[k], dm[k])
    vol = clean(hull.reshape(shape))
    ijk, P = vox_pts(vol, shape)
    col, row, _ = project(P, hp['az'], hp['el'], hp['s'], hp['ox'], hp['oy'])
    hm = ndi.binary_dilation(hero['mask'], np.ones((3, 3)), iterations=max(1, int(round(0.6 * hp['s']))))
    ci = np.round(col).astype(int); ri = np.round(row).astype(int)
    okp = (ci >= 0) & (ci < hm.shape[1]) & (ri >= 0) & (ri < hm.shape[0])
    keep = np.zeros(len(P), bool); keep[okp] = hm[ri[okp], ci[okp]]
    v2 = np.zeros_like(vol); v2[tuple(ijk[keep].T)] = True
    vol = clean(v2)
    rng = np.random.default_rng(1)
    C = kmeans_lab(rgb2lab(hr[rng.choice(len(hr), min(20000, len(hr)), replace=False)]), 14)
    pal_lab = rgb2lab(lab2rgb(C))
    vol = carve(vol, shape, V, hero, hp, par, 0, pal_lab, ar, log)
    meta = dict(par=par, hp={k: float(v) for k, v in hp.items()}, th=[float(t) for t in th], res=res, shape=list(shape))
    np.savez_compressed(CACHE, vol=vol, meta=json.dumps(meta, default=float))
    return vol, meta


def run(a):
    log = lambda *x: print(*x, flush=True)
    el = 0
    vol, meta = get_hull(a, log)
    shape = tuple(meta['shape']); par = meta['par']; hp = meta['hp']; th = np.array(meta['th'])
    V = load_views(); hero = load_hero()
    for k in ORDER: V[k]['az'] = par[k]['az']
    hr = hero['rgb'][hero['mask']]
    rng = np.random.default_rng(1)
    C = kmeans_lab(rgb2lab(hr[rng.choice(len(hr), min(20000, len(hr)), replace=False)]), 14)
    pal_rgb = lab2rgb(C); pal_lab = rgb2lab(pal_rgb)
    head_c = np.mean([lm_world(k, th) for k in ('snout', 'eyeL', 'eyeR')], 0)
    # block-quantised colour sources
    if a.B > 0:
        for k in ORDER:
            V[k]['rgb'], sc = quantise(V[k]['rgb'], V[k]['fmask'], a.B, pal_rgb, pal_lab)
            log(f'  quantised {k}: block purity {sc:.3f}')
        hero['rgb'], sc = quantise(hero['rgb'], hero['mask'], a.HB, pal_rgb, pal_lab)
        log(f'  quantised hero: block purity {sc:.3f}')
    HP.HS = a.hs
    HP.BIAS[:] = [1.5, 1.3, 1.2, 1.0, 1.3, 1.0]
    ijk, S, W, RGB = sample2(vol, shape, V, hero, hp, par, el, 2.0, 0.3, 0.5)
    raw0 = load_views(); hraw = load_hero()
    for k in ORDER: raw0[k]['az'] = par[k]['az']
    _, _, _, RGB0 = sample2(vol, shape, raw0, hraw, hp, par, el, 2.0, 0.3, 0.5)
    lab = labels(ijk, S, W, 3, 1.0)
    Pc = vox_pts(vol, shape)[1][S]
    protS = np.linalg.norm((Pc - head_c) * np.array([1, 1, 0.7]), axis=1) < 24
    for nm in ('discL', 'discR'):
        protS |= np.linalg.norm(Pc - np.array(lm_world(nm, th)), axis=1) < 10
    for vname, (u, v), r in BOLTS:
        az_, p_ = par[vname]['az'], par[vname]
        c_, r_, _ = project(Pc, az_, el, p_['s'], p_['ox'], p_['oy'])
        protS |= (np.hypot(c_ * D - u, r_ * D - v) < r)
    RGB[:, S[protS]] = RGB0[:, S[protS]]  # features keep the un-quantised sheet colours
    near = (np.linalg.norm((Pc - head_c) * np.array([1, 1, 0.7]), axis=1) < 24) & (W[0, S] > 0.3)
    lab[near] = 0
    cidx_all, nseen = colour_from_labels(ijk, S, W, RGB, lab, pal_lab)
    ev = exposed(vol)[tuple(ijk.T)]
    sh = ev.any(1)
    sidx = np.where(sh)[0]
    sij = ijk[sidx]; sP = vox_pts(vol, shape)[1][sidx]
    sc = cidx_all[sidx].copy()
    # protection masks
    prot = np.linalg.norm((sP - head_c) * np.array([1, 1, 0.7]), axis=1) < 24
    for nm in ('discL', 'discR'):
        prot |= np.linalg.norm(sP - np.array(lm_world(nm, th)), axis=1) < 10
    allv = {k: (par[k]['az'], el, par[k]) for k in ORDER}
    for vname, (u, v), r in BOLTS:
        az, e, p = allv[vname]
        c_, r_, _ = project(sP, az, e, p['s'], p['ox'], p['oy'])
        prot |= (np.hypot(c_ * D - u, r_ * D - v) < r)
    _, nb0 = mode_filter(sij, sc, prot, 0, 1)
    iso0 = isolated(sc, nb0)
    sc2, nb = mode_filter(sij, sc, prot, a.passes, a.frac)
    if a.frac2 > 0:
        sc2, nb = mode_filter(sij, sc2, prot, a.passes2, a.frac2)
    if a.isofix:
        face_only = np.linalg.norm((sP - head_c) * np.array([1, 1, 0.7]), axis=1) < 24
        for _ in range(3):
            for i, l in enumerate(nb):
                if face_only[i] or len(l) < 3: continue
                if (sc2[l] == sc2[i]).sum() < 2:
                    cc = np.bincount(sc2[l], minlength=14); sc2[i] = cc.argmax()
    iso1 = isolated(sc2, nb)
    painted = np.zeros(len(sij), bool)
    if a.features:
        painted = paint_features(sij, sc2, par['front'], shape, pal_rgb, log)
    iso2 = isolated(sc2, nb)
    log(f'  surface cubes {len(sij)}; isolated before {iso0} ({100*iso0/len(sij):.1f}%), after filter {iso1} ({100*iso1/len(sij):.1f}%), after features {iso2} ({100*iso2/len(sij):.1f}%)')
    cidx = cidx_all.copy(); cidx[sidx] = sc2
    # render
    evs = ev
    tt, tb, metrics = [], [], {}
    specs = [(k, par[k]['az'], el, par[k], V[k]['mask'].shape, load_views()[k]['rgb'] if False else None, V[k]['fmask'], V[k]['mask']) for k in ORDER]
    raw = load_views()
    specs = [(k, par[k]['az'], el, par[k], V[k]['mask'].shape, raw[k]['rgb'], V[k]['fmask'], V[k]['mask']) for k in ORDER]
    hr_raw = load_hero()
    specs.append(('hero', hp['az'], hp['el'], dict(s=hp['s'], ox=hp['ox'], oy=hp['oy']), hero['mask'].shape, hr_raw['rgb'], hero['mask'], hero['mask']))
    face = None
    for name, az, e, p, shp, rgbfull, fm, rmask in specs:
        flat, cov = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, 1, False, evs)
        ov = iou(cov, rmask)
        ref = rgbfull if name == 'hero' else cv2.resize(rgbfull, (shp[1], shp[0]), interpolation=cv2.INTER_AREA)
        both = ndi.binary_erosion(cov & rmask, np.ones((3, 3)))
        A = rgb2lab(cv2.blur(ref, (3, 3))); B_ = rgb2lab(cv2.blur(flat, (3, 3)))
        metrics[name] = dict(overlap=round(ov, 4), deltaE=round(float(np.sqrt(((A - B_) ** 2).sum(2))[both].mean()), 2))
        f = 4 if name != 'hero' else 2
        si, sc_ = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, f, True, evs)
        bg = np.full(si.shape, (60, 200, 60), np.uint8); bg[sc_] = si[sc_]
        rr = rgbfull.copy(); rr[~fm] = (60, 200, 60)
        rr = cv2.resize(rr, (bg.shape[1], bg.shape[0]), interpolation=cv2.INTER_AREA)
        th_ = 600; s_ = th_ / bg.shape[0]
        tt.append(cv2.resize(rr, (int(bg.shape[1] * s_), th_), interpolation=cv2.INTER_AREA))
        tb.append(cv2.resize(bg, (int(bg.shape[1] * s_), th_), interpolation=cv2.INTER_AREA))
        if name == 'front':
            x0, x1, y0, y1 = 90, 380, 190, 400
            orig = rgbfull[y0:y1, x0:x1].copy(); m = fm[y0:y1, x0:x1]; orig[~m] = (60, 200, 60)
            big, bc = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, 6, True, evs)
            g = np.full(big.shape, (60, 200, 60), np.uint8); g[bc] = big[bc]
            crop = g[y0 * 3:y1 * 3, x0 * 3:x1 * 3]
            orig = cv2.resize(orig, (crop.shape[1], crop.shape[0]), interpolation=cv2.INTER_CUBIC)
            face = np.concatenate([orig, crop], 1)
    log('  metrics', metrics)
    Image.fromarray(np.concatenate([np.concatenate(tt, 1), np.concatenate(tb, 1)], 0)).save(f'{OUT}/turn_compare_c{a.tag}.jpg', quality=85)
    Image.fromarray(face).save(f'{OUT}/face_compare_c{a.tag}.jpg', quality=90)
    sel = np.zeros(len(ijk), bool); sel[sidx] = True
    np.savez_compressed(f'{OUT}/cubes_c{a.tag}.npz', ijk=ijk[sel].astype(np.int16), col=cidx[sel].astype(np.uint8),
                        palette=np.array(['#%02x%02x%02x' % tuple(c) for c in pal_rgb]), size=np.array(shape),
                        origin=np.array([shape[0] / 2, 0, shape[2] / 2]), solid_fill=np.array(True))
    json.dump(dict(metrics=metrics, cubes_total=int(vol.sum()), cubes_surface=int(sel.sum()),
                   isolated=dict(before=iso0, after_filter=iso1, after_features=iso2, surface=len(sij)),
                   landmark_residuals_px=meta['res'], views=meta['par'], hero=hp, args=vars(a)),
              open(f'{OUT}/fits_c{a.tag}.json', 'w'), indent=1, default=float)


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--tag', default='K'); ap.add_argument('--B', type=int, default=14); ap.add_argument('--HB', type=int, default=9)
    ap.add_argument('--passes', type=int, default=3); ap.add_argument('--frac', type=float, default=0.6)
    ap.add_argument('--features', type=int, default=1); ap.add_argument('--hs', type=float, default=0.4)
    ap.add_argument('--frac2', type=float, default=0.0); ap.add_argument('--passes2', type=int, default=3); ap.add_argument('--isofix', type=int, default=0)
    ap.add_argument('--rebuild', action='store_true')
    run(ap.parse_args())
