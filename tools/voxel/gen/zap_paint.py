"""Voxelise the warped cloud, then paint cubes from the reference through the camera.
 stage 1:  python3 -I zap_paint.py 1 warped.npz pose_full.json WORK     -> WORK_cubes0.npz, WORK_white_mesh.npz (render it with zap_render.py using pose 'white')
 stage 2:  python3 -I zap_paint.py 2 warped.npz pose_full.json WORK REF.jpg REF_MASK.png WORK_white_render.png  -> WORK_cubes.npz, WORK_mesh.npz, palette in WORK_palette.json
"""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_cubes import voxelise, mesh
from zap_palette import to_lab, snap, rgb_arr
from zap_splat import project, splat, unproject
from PIL import Image
from scipy import ndimage as ndi
stage = sys.argv[1]; d = np.load(sys.argv[2]); pose = json.load(open(sys.argv[3])); W = sys.argv[4]
tall = pose.get("tall", 120)
def faces(occ):
    out = []
    for axis in range(3):
        for sgn in (1, -1):
            nb = np.zeros_like(occ)
            sl = [slice(None)] * 3; sl2 = [slice(None)] * 3
            if sgn == 1: sl[axis] = slice(0, -1); sl2[axis] = slice(1, None)
            else: sl[axis] = slice(1, None); sl2[axis] = slice(0, -1)
            nb[tuple(sl)] = occ[tuple(sl2)]
            vis = occ & ~nb
            c = np.argwhere(vis)
            out.append((axis, sgn, c))
    return out

def idbuffer(occ, size, origin, pose, grid=8):
    az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; box = (pose["cx"], pose["cy"], pose["s"])
    ids = -np.ones(occ.shape, np.int64); cells = np.argwhere(occ); ids[tuple(cells.T)] = np.arange(len(cells))
    g = (np.arange(grid) + 0.5) / grid
    pts, pid = [], []
    for axis, sgn, c in faces(occ):
        u, v = [a for a in range(3) if a != axis]
        uu, vv = np.meshgrid(g, g); uu, vv = uu.ravel(), vv.ravel()
        base = c.astype(float)[:, None, :].repeat(len(uu), 1)
        base[:, :, axis] += 1.0 if sgn == 1 else 0.0
        base[:, :, u] += uu; base[:, :, v] += vv
        pts.append((base.reshape(-1, 3) * size + origin)); pid.append(np.repeat(ids[tuple(c.T)], len(uu)))
    pts = np.concatenate(pts); pid = np.concatenate(pid)
    x, y, z = project(pts, az, el, dist, roll)
    idc = np.stack([pid & 255, (pid >> 8) & 255, (pid >> 16) & 255], 1).astype(np.uint8)
    idimg, im = splat(x, y, z, idc, 1024, box, pt=0, bg=255)
    idm = idimg[..., 0].astype(np.int64) | (idimg[..., 1].astype(np.int64) << 8) | (idimg[..., 2].astype(np.int64) << 16)
    idm[~im] = -1
    return idm, cells

def carve_fill(occ, colg, size, origin, R, pose, rounds=3):
    """Edit the cubes at the reference camera: remove cubes seen only outside the reference silhouette, add cubes where the
    silhouette has no model (at the depth of the nearest model pixel). Keeps the figure inside the reference outline."""
    az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; box = (pose["cx"], pose["cy"], pose["s"])
    pad = 4
    occ = np.pad(occ, pad); colg = np.pad(colg, pad, constant_values=-1); origin = origin - pad * size
    Rin = ndi.binary_erosion(R, iterations=1); Rout = ndi.binary_dilation(R, iterations=1)
    for r in range(rounds):
        idm, cells = idbuffer(occ, size, origin, pose)
        # carve
        valid = idm >= 0
        nin = np.bincount(idm[valid & Rout], minlength=len(cells)); ntot = np.bincount(idm[valid], minlength=len(cells))
        kill = (ntot >= 2) & (nin < float(os.environ.get('CARVE', 0.3)) * ntot)
        for c in cells[kill]: occ[tuple(c)] = False
        # fill
        holes = R & ~valid
        # deep cavities: pixels whose surface lies far behind the surrounding surface are holes too (seen as black specks in the render)
        zc_img = np.full(idm.shape, np.inf, np.float32)
        vy, vx = np.where(valid)
        zc_img[vy, vx] = project((cells[idm[vy, vx]] + 0.5) * size + origin, az, el, dist, roll)[2]
        zlow = ndi.minimum_filter(np.where(np.isinf(zc_img), 1e3, zc_img), size=9)
        deep = valid & R & (zc_img > zlow + float(os.environ.get("DEEP", 8)) * size) & (zlow < 1e2)
        deep = ndi.binary_dilation(deep, iterations=1) & valid & R
        dy, dx = np.where(deep)
        if holes.any() or len(dy):
            dist_px, (iy, ix) = ndi.distance_transform_edt(~valid, return_indices=True)
            hy, hx = np.where(holes & (dist_px < float(os.environ.get("FILLD", 30))))
            near = idm[iy[hy, hx], ix[hy, hx]]
            cc = cells[near]
            zc = project((cc + 0.5) * size + origin, az, el, dist, roll)[2]
            xs = (hx - box[0]) / box[2]; ys = -(hy - box[1]) / box[2]
            P = unproject(xs, ys, zc, az, el, dist, roll)
            ij = np.floor((P - origin) / size).astype(int)
            ok = ((ij >= 0) & (ij < np.array(occ.shape))).all(1)
            ij, cc = ij[ok], cc[ok]
            newc = np.zeros_like(occ); newc[tuple(ij.T)] = True
            if len(dy):
                xs2 = (dx - box[0]) / box[2]; ys2 = -(dy - box[1]) / box[2]
                P2 = unproject(xs2, ys2, zlow[dy, dx].astype(float) + 0.5 * size, az, el, dist, roll)
                ij2 = np.floor((P2 - origin) / size).astype(int)
                ok2 = ((ij2 >= 0) & (ij2 < np.array(occ.shape))).all(1)
                newc[tuple(ij2[ok2].T)] = True
            newc &= ~occ
            src = colg[tuple(cc[ok[:len(cc)]].T)] if False else None
            occ |= newc
            # colour of new cubes: nearest existing cube
            colg[newc & (colg < 0)] = 0
        print("carve/fill round", r, "removed", int(kill.sum()), "hole px", int(holes.sum()), "deep px", int(deep.sum()), flush=True)
    colg = np.where(occ & (colg < 0), 0, colg)
    # trim the padding
    ix = np.argwhere(occ); lo, hi = ix.min(0), ix.max(0) + 1
    sl = tuple(slice(a, b) for a, b in zip(lo, hi))
    return occ[sl], colg[sl], size, origin + lo * size

if stage == "1":
    occ, colg, size, origin = voxelise(d["P"].astype(float), d["C"], tall, minpts=pose.get("minpts", 2))
    # hole filling (cells with >= 5 occupied face neighbours) and removal of loose cubes (<= 1 neighbour)
    k6 = np.zeros((3, 3, 3)); k6[1, 1, 1] = 0
    for ax in range(3):
        for sg in (0, 2):
            idx = [1, 1, 1]; idx[ax] = sg; k6[tuple(idx)] = 1
    for _ in range(2):
        nb = ndi.convolve(occ.astype(int), k6.astype(int), mode="constant")
        add = (~occ) & (nb >= 5); occ = occ | add
        nb = ndi.convolve(occ.astype(int), k6.astype(int), mode="constant")
        occ = occ & (nb >= 2)
    colg = np.where(occ & (colg < 0), 0, colg)
    Rm = np.array(Image.open(sys.argv[5]).convert('L')) > 127
    occ, colg, size, origin = carve_fill(occ, colg, size, origin, Rm, pose)
    pal = rgb_arr()
    np.savez_compressed(W + "_cubes0.npz", occ=occ, colg=colg, size=size, origin=origin)
    V, Q, qc = mesh(occ, np.zeros_like(colg), size, origin)
    np.savez_compressed(W + "_white_mesh.npz", V=V, Q=Q, qc=qc)
    print("cubes", int(occ.sum()), "size", size)
else:
    c0 = np.load(W + "_cubes0.npz"); occ, colg, size, origin = c0["occ"], c0["colg"], float(c0["size"]), c0["origin"]
    ref = np.array(Image.open(sys.argv[5]).convert("RGB")).astype(float)
    R = np.array(Image.open(sys.argv[6]).convert("L")) > 127
    wr = np.array(Image.open(sys.argv[7]).convert("RGBA")).astype(float) / 255
    def s2l(c): return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    def l2s(c): return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(np.maximum(c, 1e-9), 1 / 2.4) - 0.055)
    S3 = s2l(wr[..., :3]); S = S3.mean(-1); Sa = wr[..., 3] > 0.5
    az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; box = (pose["cx"], pose["cy"], pose["s"])
    idm, cells = idbuffer(occ, size, origin, pose)
    im = idm >= 0
    # interior pixels only (all 8 neighbours share the id)
    same = np.ones(idm.shape, bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1): same &= np.roll(idm, (dy, dx), (0, 1)) == idm
    Re = ndi.binary_erosion(R, iterations=int(os.environ.get('ERODE', 3)))
    use = (idm >= 0) & Sa & (S > 0.12) & Re
    # shade normalisation: brightest 95th percentile = 1
    p95 = np.percentile(S[use], float(os.environ.get('QPCT', 80))); Sn = np.clip(S3 / p95, 0.25, 1.3)
    alb = l2s(np.clip(s2l(ref / 255.0) / Sn, 0, 1))
    n = len(cells)
    from zap_palette import albedo_rgb, ALBEDO
    if os.environ.get('DUMPK'):
        from scipy.cluster.vq import kmeans2
        cl = alb[same & use]; sl = cl[np.random.default_rng(2).choice(len(cl), 40000, replace=False)]
        np.random.seed(3); cen, lbl = kmeans2(to_lab(sl * 255), 16, minit="++", seed=3)
        for i in np.argsort(-np.bincount(lbl, minlength=16)):
            print('cluster', "%02X%02X%02X" % tuple(int(v) for v in np.median(sl[lbl == i], 0) * 255), round((lbl == i).mean(), 3))
    palrgb = albedo_rgb(); pl = to_lab(palrgb)
    clean = same & use
    def nearest(rgb255): return np.argmin(((to_lab(rgb255)[:, None, :] - pl[None]) ** 2).sum(-1), 1)
    pidv = idm[use]; pix = nearest(alb[use] * 255)
    order = np.argsort(pidv, kind="stable"); pidv, pix = pidv[order], pix[order]
    ub, st = np.unique(pidv, return_index=True); en = np.append(st[1:], len(pidv))
    ci = np.full(n, -1)
    for k, a_, b_ in zip(ub, st, en):
        if b_ - a_ >= 3: ci[k] = np.bincount(pix[a_:b_], minlength=len(pl)).argmax()
    seen = ci >= 0; print("cubes", n, "painted from the reference", int(seen.sum()), "p95 shade", round(float(p95), 3))
    # hidden cubes: texture colour -> nearest albedo colour (texture is lit like the reference, so compare with palette * 0.9)
    tex_rgb = rgb_arr()[colg[tuple(cells.T)]]
    ch = np.argmin(((to_lab(tex_rgb)[:, None, :] - to_lab(palrgb * 0.85)[None]) ** 2).sum(-1), 1)
    # unseen cubes: majority of painted cubes within 2 cells (smooths the pattern), then the texture colour far from any painted cube
    pc = np.full(occ.shape, -1, np.int16); pc[tuple(cells[seen].T)] = ci[seen]
    votes = np.stack([ndi.uniform_filter((pc == i).astype(float), 5, mode="constant") for i in range(len(palrgb))], -1)
    near = votes.sum(-1)[tuple(cells.T)] > 0.012
    vm = votes[tuple(cells.T)].argmax(-1)
    ci = np.where(seen, ci, np.where(near, vm, ch))
    # dark only belongs to the eye: elsewhere recolour dark cubes by their neighbours
    DARK = len(palrgb) - 1
    cc = project((cells + 0.5) * size + origin, az, el, dist, roll)
    sx_ = cc[0] * box[2] + box[0]; sy_ = -cc[1] * box[2] + box[1]
    eye = (sx_ > 696) & (sx_ < 780) & (sy_ > 372) & (sy_ < 462)
    pc = np.full(occ.shape, -1, np.int16); pc[tuple(cells.T)] = np.where((ci == DARK) & ~eye, -1, ci)
    for it in range(2):
        votes = np.stack([ndi.uniform_filter((pc == i).astype(float), 3, mode="constant") for i in range(DARK)], -1)
        vm = votes[tuple(cells.T)].argmax(-1); has = votes[tuple(cells.T)].sum(-1) > 0
        bad = (ci == DARK) & ~eye
        ci = np.where(bad & has, vm, ci)
    # hidden cubes (never seen from the reference camera): majority of their 3x3x3 neighbourhood, twice (fewer, larger merged faces on the back)
    for it in range(2):
        pc = np.full(occ.shape, -1, np.int16); pc[tuple(cells.T)] = ci
        votes = np.stack([ndi.uniform_filter((pc == i).astype(float), 3, mode="constant") for i in range(len(palrgb))], -1)
        vm = votes[tuple(cells.T)].argmax(-1)
        ci = np.where(~seen & (vm != DARK), vm, ci)
    colout = np.full(occ.shape, -1, np.int16); colout[tuple(cells.T)] = ci
    hexes = ["%02X%02X%02X" % tuple(int(round(v)) for v in c) for c in palrgb]
    json.dump({"palette": hexes, "p95": float(p95)}, open(W + "_palette.json", "w"))
    np.savez_compressed(W + "_cubes.npz", ijk=cells, col=ci, size=size, origin=origin, palette=np.array(hexes))
    V, Q, qc = mesh(occ, colout, size, origin)
    np.savez_compressed(W + "_mesh.npz", V=V, Q=Q, qc=qc)
    print("quads", len(Q), "tris", 2 * len(Q), "palette", hexes)
