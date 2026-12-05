"""Voxelise the cleaned point samples into sharp cubes with palette colours; mesh the exposed faces with coplanar merging.
python3 -I zap_cubes.py clean.npz OUT_cubes.npz [cubes_tall=120]
Cube file: npz with ijk (n,3) int, col (n,) palette index, size (cube edge in model units), origin (xyz of cell 0 corner)."""
import sys, os, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from zap_palette import snap, rgb_arr
from scipy import ndimage as ndi

def voxelise(P, C, tall=120, minpts=3, close=True):
    z0, z1 = P[:, 2].min(), P[:, 2].max()
    size = (z1 - z0) / tall
    origin = np.array([P[:, 0].min() - size, P[:, 1].min() - size, z0])
    ij = np.floor((P - origin) / size).astype(int); sh = ij.max(0) + 2
    flat = np.ravel_multi_index(ij.T, sh)
    cid, _ = snap(C)
    n = len(rgb_arr())
    key = flat * n + cid
    uk, cnt = np.unique(key, return_counts=True)
    cell = uk // n; col = uk % n
    # per-cell mode colour and total count
    tot = np.bincount(np.searchsorted(np.unique(cell), cell), weights=cnt)
    ucell = np.unique(cell)
    best = np.zeros(len(ucell), int); bc = np.zeros(len(ucell))
    ci = np.searchsorted(ucell, cell)
    order = np.argsort(cnt)  # ascending so later (bigger) overwrite
    best[ci[order]] = col[order]; bc[ci[order]] = cnt[order]
    ok = tot >= minpts
    occ = np.zeros(sh, bool); colg = np.full(sh, -1, np.int16)
    sel = ucell[ok]; occ.flat[sel] = True; colg.flat[sel] = best[ok]
    # fill interior (cells not reachable from outside)
    pad = np.pad(occ, 1); lab, nl = ndi.label(~pad); outside = lab == lab[0, 0, 0]
    filled = ~outside[1:-1, 1:-1, 1:-1]
    # colours for newly filled cells: nearest surface cell
    new = filled & ~occ
    if new.any():
        _, idx = ndi.distance_transform_edt(~occ, return_indices=True)
        colg[new] = colg[tuple(i[new] for i in idx)]
    occ = filled
    # drop detached islands smaller than 30 cells
    lab, nl = ndi.label(occ, structure=np.ones((3, 3, 3)))
    sizes = ndi.sum(occ, lab, range(1, nl + 1))
    big = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s >= 30])
    occ &= big
    return occ, colg, size, origin

def mesh(occ, colg, size, origin):
    """Greedy-merged exposed faces. Returns verts (m,3), quads as (4 idx), colour per quad."""
    verts, quads, qcol = [], [], []
    vmap = {}
    def vid(p):
        k = tuple(p)
        if k not in vmap: vmap[k] = len(verts); verts.append(k)
        return vmap[k]
    sh = occ.shape
    for axis in range(3):
        u, v = [a for a in range(3) if a != axis]
        for sgn in (1, -1):
            sl = np.moveaxis(occ, axis, 0); cl = np.moveaxis(colg[(axis, sgn)] if isinstance(colg, dict) else colg, axis, 0)   # a dict gives one colour grid per face direction
            nb = np.zeros_like(sl)
            if sgn == 1: nb[:-1] = sl[1:]
            else: nb[1:] = sl[:-1]
            vis = sl & ~nb
            for k in np.nonzero(vis.any((1, 2)))[0]:
                m = np.where(vis[k], cl[k], -1).astype(np.int16)   # 2D over (u,v) order following moveaxis
                done = np.zeros(m.shape, bool)
                du, dv = m.shape
                for a in range(du):
                    row = m[a]
                    b = 0
                    while b < dv:
                        if row[b] < 0 or done[a, b]: b += 1; continue
                        c = row[b]; w = 1
                        while b + w < dv and row[b + w] == c and not done[a, b + w]: w += 1
                        h = 1
                        while a + h < du and (m[a + h, b:b + w] == c).all() and not done[a + h, b:b + w].any(): h += 1
                        done[a:a + h, b:b + w] = True
                        pl = k + (1 if sgn == 1 else 0)
                        pts = []
                        for (ua, vb) in ((a, b), (a + h, b), (a + h, b + w), (a, b + w)):
                            p = [0, 0, 0]; p[axis] = pl; p[u] = ua; p[v] = vb; pts.append(tuple(p))
                        if (sgn == -1) != (axis == 1): pts = pts[::-1]
                        quads.append([vid(p) for p in pts]); qcol.append(int(c)); b += w
    V = np.array(verts, float) * size + origin
    return V, np.array(quads), np.array(qcol)

if __name__ == "__main__":
    d = np.load(sys.argv[1]); tall = int(sys.argv[3]) if len(sys.argv) > 3 else 120
    occ, colg, size, origin = voxelise(d["P"].astype(float), d["C"], tall)
    ijk = np.argwhere(occ); col = colg[occ]
    np.savez_compressed(sys.argv[2], ijk=ijk, col=col, size=size, origin=origin)
    V, Q, qc = mesh(occ, colg, size, origin)
    np.savez_compressed(os.path.splitext(sys.argv[2])[0] + "_mesh.npz", V=V, Q=Q, qc=qc)
    print("cubes", len(ijk), "size", size, "quads", len(Q), "tris", len(Q) * 2, "palette use", np.bincount(col, minlength=12))
