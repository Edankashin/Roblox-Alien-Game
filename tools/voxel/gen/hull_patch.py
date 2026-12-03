"""Round 3b: landmark alignment, smoothed normals, one-view-per-patch colour labels, colour-agreement carving.
python3 -I hull_patch.py --tag A [--landmarks 1] [--carve 0] [--vote 3] [--wmin 0.25]
Uses hull_build.py (same folder) for the hull, hero fit, palette, render.
"""
import os, sys, json, argparse
os.environ.setdefault('AZ3', '35')
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, cv2
from PIL import Image
from scipy import ndimage as ndi
from scipy.optimize import least_squares
from scipy.spatial import cKDTree
import hull_build as hb
from hull_build import *  # noqa

# landmarks, full-resolution pixel coords read by eye off the 4x cut-outs (hero: native px)
BIAS = [float(x) for x in os.environ.get('BIAS', '1,1,1,1,1,1').split(',')]
PRIOR = float(os.environ.get('PRIOR', '0.6'))
LM = {
    'snout': {'front': (232, 318), 'side': (12, 338), 'q3right': (455, 338), 'q3left': (52, 330), 'hero': (520, 290)},
    'eyeL': {'front': (298, 268), 'side': (115, 290), 'q3left': (150, 298)},
    'eyeR': {'front': (170, 268), 'q3right': (380, 298), 'hero': (428, 250)},
    'discL': {'side': (268, 418), 'q3left': (300, 420)},
    'discR': {'q3right': (232, 420), 'hero': (247, 378)},
}


def lm_world(name, th):
    ys, zs, ex, ye, ze, dx, yd, zd = th[:8]
    return {'snout': (0, ys, zs), 'eyeL': (ex, ye, ze), 'eyeR': (-ex, ye, ze), 'discL': (dx, yd, zd), 'discR': (-dx, yd, zd)}[name]


def solve_landmarks(par, hp, el, log):
    free = ['side_oy', 'q3right_ox', 'q3right_oy', 'q3left_ox', 'q3left_oy', 'hero_ox', 'hero_oy', 'hero_az', 'hero_s', 'q3right_az', 'q3left_az']
    P0 = dict(par); P0['hero'] = dict(az=hp['az'], s=hp['s'], ox=hp['ox'], oy=hp['oy'])
    el_of = lambda k: hp['el'] if k == 'hero' else el

    def vp(v, th, x):
        d = dict(P0[v])
        for i, f in enumerate(free):
            if f.startswith(v + '_'): d[f.split('_', 1)[1]] = x[i]
        return d

    def resid(z):
        th, x = z[:8], z[8:]
        r = []
        for pt, obs in LM.items():
            w = np.array(lm_world(pt, th), float)
            for v, (u, vv) in obs.items():
                d = vp(v, th, x)
                dd = 1 if v == 'hero' else D
                c, rr, _ = project(w[None], d['az'], el_of(v), d['s'], d['ox'], d['oy'])
                r += [(c[0] - u / dd), (rr[0] - vv / dd)]
        # soft prior toward the silhouette-fitted offsets (weight PRIOR per half-res px)
        for i, f in enumerate(free):
            v, k = f.split('_', 1)
            if v != 'hero' and k in ('ox', 'oy', 'az'): r.append(PRIOR * (x[i] - P0[v][k]) * (3 if k == 'az' else 1))
        return np.array(r)

    x0 = []
    for f in free:
        v, k = f.split('_', 1)
        x0.append(P0[v][k])
    th0 = np.array([60, 0, 20, 60, 20, 25, 40, 0], float)
    # gauge: front and side ox fixed; hero az/s soft-bounded
    lo = [-np.inf] * 8 + [-np.inf] * 7 + [hp['az'] - 8, hp['s'] * 0.93, par['q3right']['az'] - 10, par['q3left']['az'] - 10]
    hi = [np.inf] * 8 + [np.inf] * 7 + [hp['az'] + 8, hp['s'] * 1.07, par['q3right']['az'] + 10, par['q3left']['az'] + 10]
    z = least_squares(resid, np.concatenate([th0, x0]), bounds=(lo, hi))
    th, x = z.x[:8], z.x[8:]
    new = {k: dict(v) for k, v in par.items()}
    for i, f in enumerate(free):
        v, k = f.split('_', 1)
        if v == 'hero': continue
        new[v][k] = float(x[i])
    nh = dict(hp, az=float(x[7]), s=float(x[8]), ox=float(x[5]), oy=float(x[6]))
    # residuals in full-res px
    res = {}
    rr = resid(z.x)[:2 * sum(len(o) for o in LM.values())].reshape(-1, 2)
    i = 0
    for pt, obs in LM.items():
        w = np.array(lm_world(pt, th), float)
        for v in obs:
            dd = 1 if v == 'hero' else D
            res[f'{pt}/{v}'] = round(float(np.hypot(*rr[i])) * dd, 1); i += 1
    log('  landmark residuals (full-res px):', res)
    log('  landmark 3D (cubes):', {k: [round(float(c), 1) for c in lm_world(k, th)] for k in LM})
    return new, nh, res, th


def smooth_normals(vol, shape, sigma):
    g = ndi.gaussian_filter(vol.astype(np.float32), sigma)
    gx, gy, gz = np.gradient(g)
    return -np.stack([gx, gy, gz], -1)


def sample2(vol, shape, V, hero, hp, par, el, sigma, wmin, hero_min):
    ijk, P = vox_pts(vol, shape)
    ex = exposed(vol)[tuple(ijk.T)]
    S = np.where(ex.any(1))[0]
    N = smooth_normals(vol, shape, sigma)[tuple(ijk[S].T)]
    N = N / np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-6)
    views = [(par[k]['az'], el, par[k], V[k]['rgb'], V[k]['fmask'], D) for k in ORDER]
    views.append((hp['az'], hp['el'], dict(s=hp['s'], ox=hp['ox'], oy=hp['oy']), hero['rgb'], hero['mask'], 1))
    n = len(P); nv = len(views)
    W = np.full((nv, n), -1.0, np.float32)
    RGB = np.zeros((nv, n, 3), np.float32)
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
        w = N @ c
        fd = np.where(ex[S], (NORM @ c)[None], -9)
        fb = fd.argmax(1)
        fc = P[S] + 0.5 * NORM[fb]
        col2, row2, _ = project(fc, az, e, p['s'], p['ox'], p['oy'])
        hs = max(1.0, HS * p['s'] * dd)
        thr = hero_min if vi == nv - 1 else wmin
        for q, i in enumerate(S):
            if not vis[q] or w[q] < thr: continue
            cx, cy = col2[q] * dd, row2[q] * dd
            x0, y0 = max(int(round(cx - hs)), 0), max(int(round(cy - hs)), 0)
            x1, y1 = int(round(cx + hs)) + 1, int(round(cy + hs)) + 1
            sub = img[y0:y1, x0:x1]; sm = fm[y0:y1, x0:x1]
            if sm.sum() < 2: continue
            W[vi, i] = w[q]; RGB[vi, i] = np.median(sub[sm], 0)
    return ijk, S, W, RGB


def labels(ijk, S, W, vote, hero_bonus=1.0):
    """one view per surface cube; majority-vote smoothing of the labels (5-cube neighbourhood)"""
    nv = W.shape[0]
    sc = W[:, S].copy()
    sc *= np.array(BIAS, np.float32)[:, None]
    lab = np.where(sc.max(0) > 0, sc.argmax(0), -1)
    tr = cKDTree(ijk[S].astype(np.float32))
    nb = tr.query_ball_point(ijk[S].astype(np.float32), 2.5)
    can = W[:, S] > 0  # nv, m
    for _ in range(vote):
        new = lab.copy()
        for q in range(len(S)):
            if not can[:, q].any(): continue
            cnt = np.zeros(nv)
            for j in nb[q]:
                if lab[j] >= 0: cnt[lab[j]] += 1
            cnt[~can[:, q]] = -1
            cnt[lab[q]] += 0.5 if lab[q] >= 0 else 0
            new[q] = int(cnt.argmax())
        lab = new
    return lab


def colour_from_labels(ijk, S, W, RGB, lab, pal_lab):
    n = len(ijk)
    cidx = np.full(n, -1, np.int32)
    ok = lab >= 0
    rgb = RGB[lab[ok], S[ok]]
    L = rgb2lab(rgb)
    cidx[S[ok]] = ((L[:, None] - pal_lab[None]) ** 2).sum(2).argmin(1)
    seen = np.where(cidx >= 0)[0]
    miss = np.where(cidx < 0)[0]
    if len(miss):
        _, nn = cKDTree(ijk[seen].astype(np.float32)).query(ijk[miss].astype(np.float32))
        cidx[miss] = cidx[seen[nn]]
    return cidx, len(seen)


def disagree(S, W, RGB, pal_lab, thr=35.0, wmin=0.4):
    nv = W.shape[0]
    ws = W[:, S]; ok = ws >= wmin
    Lq = np.zeros((nv, len(S), 3))
    for v in range(nv):
        m = ok[v]
        if m.any():
            L = rgb2lab(RGB[v, S][m])
            idx = ((L[:, None] - pal_lab[None]) ** 2).sum(2).argmin(1)
            Lq[v, m] = pal_lab[idx]
    bad = np.zeros(len(S), bool)
    for a in range(nv):
        for b in range(a + 1, nv):
            both = ok[a] & ok[b]
            bad |= both & (np.sqrt(((Lq[a] - Lq[b]) ** 2).sum(1)) > thr)
    return bad


def carve(vol, shape, V, hero, hp, par, el, pal_lab, a, log):
    """colour-agreement carving that keeps every silhouette covered"""
    views = [(par[k]['az'], el, par[k], V[k]['mask']) for k in ORDER]
    views.append((hp['az'], hp['el'], dict(s=hp['s'], ox=hp['ox'], oy=hp['oy']), ndi.binary_dilation(hero['mask'], np.ones((3, 3)))))
    removed_total = 0
    for sw in range(a.carve):
        ijk, S, W, RGB = sample2(vol, shape, V, hero, hp, par, el, a.sigma, a.wmin, a.hero_min)
        bad = S[disagree(S, W, RGB, pal_lab, a.thr)]
        if len(bad) == 0: break
        ijk_all, P = vox_pts(vol, shape)
        # coverage counts per view
        cnt, foot = [], []
        for az, e, p, mask in views:
            col, row, _ = project(P, az, e, p['s'], p['ox'], p['oy'])
            k = max(2, int(round(p['s'])))
            ci = np.round(col).astype(int); ri = np.round(row).astype(int)
            c = np.zeros(mask.shape, np.int32)
            off = np.arange(k) - k // 2
            for dy in off:
                for dx in off:
                    cc, rr = ci + dx, ri + dy
                    ok = (cc >= 0) & (cc < mask.shape[1]) & (rr >= 0) & (rr < mask.shape[0])
                    np.add.at(c, (rr[ok], cc[ok]), 1)
            cnt.append(c); foot.append((ci, ri, off, mask))
        # outside-in: farthest from centroid first
        order = bad[np.argsort(-np.linalg.norm(P[bad] - P.mean(0), axis=1))]
        keep = np.ones(len(P), bool); nrem = 0
        for i in order:
            allowed = True
            for c, (ci, ri, off, mask) in zip(cnt, foot):
                ys_ = ri[i] + off[:, None]; xs_ = ci[i] + off[None, :]
                ys_ = np.broadcast_to(ys_, (len(off), len(off))); xs_ = np.broadcast_to(xs_, (len(off), len(off)))
                ok = (ys_ >= 0) & (ys_ < mask.shape[0]) & (xs_ >= 0) & (xs_ < mask.shape[1])
                yy, xx = ys_[ok], xs_[ok]
                if (mask[yy, xx] & (c[yy, xx] <= 1)).any(): allowed = False; break
            if allowed:
                for c, (ci, ri, off, mask) in zip(cnt, foot):
                    for dy in off:
                        for dx in off:
                            y, x = ri[i] + dy, ci[i] + dx
                            if 0 <= y < c.shape[0] and 0 <= x < c.shape[1]: c[y, x] -= 1
                keep[i] = False; nrem += 1
        v3 = np.zeros_like(vol); v3[tuple(ijk_all[keep].T)] = True
        v3 = clean(v3)
        log(f'  carve sweep {sw}: {len(bad)} disagreeing, removed {nrem}, cubes {int(vol.sum())} -> {int(v3.sum())}')
        vol = v3
    return vol


def run(a):
    log = lambda *x: print(*x, flush=True)
    H, el = a.H, a.el
    V, par, vol, coords, shape = build(H, el, 3, lambda *x: None)
    hero = load_hero()
    out = {}
    # palette
    hr = hero['rgb'][hero['mask']]
    rng = np.random.default_rng(1)
    C = kmeans_lab(rgb2lab(hr[rng.choice(len(hr), min(20000, len(hr)), replace=False)]), 14)
    pal_rgb = lab2rgb(C); pal_lab = rgb2lab(pal_rgb)
    head_c = None
    vol = clean(vol)
    _, P = vox_pts(vol, shape)
    hp = fit_hero(P, hero, H)
    if a.landmarks:
        par, hp, res, th = solve_landmarks(par, hp, el, log)
        out['landmark_residuals_px'] = res
        head_c = np.mean([lm_world(k, th) for k in ('snout', 'eyeL', 'eyeR')], 0)
        dm = {k: ndi.binary_dilation(V[k]['mask'], np.ones((3, 3))) for k in ORDER}
        hull = np.ones(len(coords), bool)
        for k in ORDER: hull &= inside(coords, par[k]['az'], el, par[k], dm[k])
        vol = clean(hull.reshape(shape))
    del coords
    ijk, P = vox_pts(vol, shape)
    # hero carve
    col, row, _ = project(P, hp['az'], hp['el'], hp['s'], hp['ox'], hp['oy'])
    hm = ndi.binary_dilation(hero['mask'], np.ones((3, 3)), iterations=max(1, int(round(0.6 * hp['s']))))
    ci = np.round(col).astype(int); ri = np.round(row).astype(int)
    okp = (ci >= 0) & (ci < hm.shape[1]) & (ri >= 0) & (ri < hm.shape[0])
    keep = np.zeros(len(P), bool); keep[okp] = hm[ri[okp], ci[okp]]
    v2 = np.zeros_like(vol); v2[tuple(ijk[keep].T)] = True
    vol = clean(v2)
    ijk, P = vox_pts(vol, shape)
    sil = {k: iou(silhouette(P, par[k]['az'], el, par[k]['s'], par[k]['ox'], par[k]['oy'], V[k]['mask'].shape), V[k]['mask']) for k in ORDER}
    log('  hull', len(P), {k: round(v, 3) for k, v in sil.items()}, 'hero', round(iou(silhouette(P, hp['az'], hp['el'], hp['s'], hp['ox'], hp['oy'], hero['mask'].shape), hero['mask']), 3), 'az', {k: round(par[k]['az'], 1) for k in ORDER}, round(hp['az'], 1))
    if a.carve:
        vol = carve(vol, shape, V, hero, hp, par, el, pal_lab, a, log)
    ijk, S, W, RGB = sample2(vol, shape, V, hero, hp, par, el, a.sigma, a.wmin, a.hero_min)
    lab = labels(ijk, S, W, a.vote, a.hero_bonus)
    if a.face_r > 0:
        Pc = vox_pts(vol, shape)[1][S]
        near = (np.linalg.norm((Pc - head_c) * np.array([1, 1, 0.7]), axis=1) < a.face_r) & (W[0, S] > 0.3)
        lab[near] = 0
        log('  face override cubes', int(near.sum()))
    cidx, nseen = colour_from_labels(ijk, S, W, RGB, lab, pal_lab)
    log('  shell', len(S), 'seen', nseen, 'label share', np.bincount(lab[lab >= 0], minlength=6).tolist())
    ev = exposed(vol)[tuple(ijk.T)]
    P = vox_pts(vol, shape)[1]
    tt, tb, metrics = [], [], {}
    specs = [(k, par[k]['az'], el, par[k], V[k]['mask'].shape, V[k]['rgb'], V[k]['fmask'], V[k]['mask']) for k in ORDER]
    specs.append(('hero', hp['az'], hp['el'], dict(s=hp['s'], ox=hp['ox'], oy=hp['oy']), hero['mask'].shape, hero['rgb'], hero['mask'], hero['mask']))
    face = None
    for name, az, e, p, shp, rgbfull, fm, rmask in specs:
        flat, cov = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, 1, False, ev)
        ov = iou(cov, rmask)
        ref = rgbfull if name == 'hero' else cv2.resize(rgbfull, (shp[1], shp[0]), interpolation=cv2.INTER_AREA)
        both = ndi.binary_erosion(cov & rmask, np.ones((3, 3)))
        A = rgb2lab(cv2.blur(ref, (3, 3))); B = rgb2lab(cv2.blur(flat, (3, 3)))
        de = float(np.sqrt(((A - B) ** 2).sum(2))[both].mean())
        metrics[name] = dict(overlap=round(ov, 4), deltaE=round(de, 2))
        f = 2 if name != 'hero' else 1
        si, sc_ = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, f, True, ev)
        bg = np.full(si.shape, (60, 200, 60), np.uint8); bg[sc_] = si[sc_]
        rr = rgbfull.copy(); rr[~fm] = (60, 200, 60)
        if name != 'hero': rr = cv2.resize(rr, (bg.shape[1], bg.shape[0]), interpolation=cv2.INTER_AREA)
        th_ = 300; sc = th_ / bg.shape[0]
        tt.append(cv2.resize(rr, (int(bg.shape[1] * sc), th_), interpolation=cv2.INTER_AREA))
        tb.append(cv2.resize(bg, (int(bg.shape[1] * sc), th_), interpolation=cv2.INTER_AREA))
        if name == 'front':
            # face crop 6x: original figure face (full-res x 90..380, y 190..400) vs model render at 6x
            x0, x1, y0, y1 = 90, 380, 190, 400
            orig = rgbfull[y0:y1, x0:x1].copy(); m = fm[y0:y1, x0:x1]; orig[~m] = (60, 200, 60)
            big, bc = render(ijk, cidx, pal_rgb, shape, az, e, p['s'], p['ox'], p['oy'], shp, 6, True, ev)
            g = np.full(big.shape, (60, 200, 60), np.uint8); g[bc] = big[bc]
            crop = g[y0 * 3:y1 * 3, x0 * 3:x1 * 3]
            orig = cv2.resize(orig, (crop.shape[1], crop.shape[0]), interpolation=cv2.INTER_CUBIC)
            face = np.concatenate([orig, crop], 1)
    log('  metrics', metrics)
    Image.fromarray(np.concatenate([np.concatenate(tt, 1), np.concatenate(tb, 1)], 0)).save(f'{OUT}/turn_compare_b{a.tag}.jpg', quality=88)
    Image.fromarray(face).save(f'{OUT}/face_compare_b{a.tag}.jpg', quality=90)
    # store surface cubes + solid fill flag
    sh = np.zeros(vol.shape, bool); sh[tuple(ijk[ev.any(1)].T)] = True
    assert (ndi.binary_fill_holes(sh) == vol).all()
    keep = ev.any(1)
    np.savez_compressed(f'{OUT}/cubes_b{a.tag}.npz', ijk=ijk[keep].astype(np.int16), col=cidx[keep].astype(np.uint8),
                        palette=np.array(['#%02x%02x%02x' % tuple(c) for c in pal_rgb]), size=np.array(shape),
                        origin=np.array([shape[0] / 2, 0, shape[2] / 2]), solid_fill=np.array(True))
    out.update(H=H, el=el, grid=list(shape), cubes_total=int(vol.sum()), cubes_surface=int(keep.sum()), metrics=metrics,
               views={k: dict(**par[k], iou_hull=sil[k]) for k in ORDER}, hero={k: float(v) for k, v in hp.items()}, args=vars(a))
    json.dump(out, open(f'{OUT}/fits_b{a.tag}.json', 'w'), indent=1, default=float)


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--H', type=int, default=96); ap.add_argument('--el', type=float, default=0)
    ap.add_argument('--tag', default='A'); ap.add_argument('--landmarks', type=int, default=1)
    ap.add_argument('--carve', type=int, default=0); ap.add_argument('--thr', type=float, default=35)
    ap.add_argument('--vote', type=int, default=3); ap.add_argument('--wmin', type=float, default=0.25)
    ap.add_argument('--hero_min', type=float, default=0.5); ap.add_argument('--sigma', type=float, default=1.5)
    ap.add_argument('--face_r', type=float, default=0)
    ap.add_argument('--hero_bonus', type=float, default=1.0)
    run(ap.parse_args())
