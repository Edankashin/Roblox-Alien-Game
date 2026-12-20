"""Shared core of the Frostfang method study: the board's views in one metric frame, carving, face colouring from the view that sees a face
squarely, palette, and export through export2.py.
Frame (cubes): x to the image's right in the front view, y from the nose (0) to the tail tip, z up from the feet. Size H x L x W = 48 x 69 x 40.
Each board view is cropped to its figure and stretched to the figure's extent in the frame: height to H (front, right, back, left), width to W
(front, back, top), length to L (right, left, bottom, top). The board's views disagree with each other by up to 8 percent (crest height 155 px in the
front, 144 in the side), so a per-view fit is the only way to make them meet; this is a stated assumption, not a measurement of truth."""
import os, sys, json
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

S = os.environ.get("R8", "/private/tmp/claude-501/s/681227793266/scratchpad/r8method")
BOARD = "/Users/edankashin/Roblox-Alien-Game/media/alien-production-v4/aliens/Tundra/candidate_board.png"
BOX = {'front': (655, 70, 795, 236), 'right': (815, 70, 1030, 236), 'back': (1050, 70, 1180, 236), 'left': (1205, 70, 1437, 236),
       'top': (660, 265, 790, 432), 'bottom': (810, 275, 1025, 412)}
H, L, W = 48, 69, 40


def view(name):
    """(rgb crop of the figure's bounding box, mask crop) in board pixels"""
    B = Image.open(BOARD).convert("RGB")
    a = np.array(B.crop(BOX[name])); m = np.load(os.path.join(S, f"refmask_{name}.npy"))
    ys, xs = np.where(m)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    return a[y0:y1, x0:x1], m[y0:y1, x0:x1]


def to_grid(arr, nrows, ncols):
    """area-average an image or mask onto a grid; colours only from masked pixels (no white bleed) when given (rgb, mask)"""
    if isinstance(arr, tuple):
        rgb, m = arr
        mf = m.astype(float)
        num = np.stack([np.array(Image.fromarray((rgb[:, :, c] * mf).astype(np.float32), mode="F").resize((ncols, nrows), Image.BOX)) for c in range(3)], -1)
        den = np.array(Image.fromarray(mf.astype(np.float32), mode="F").resize((ncols, nrows), Image.BOX))
        return num / np.maximum(den[:, :, None], 1e-6), den
    return np.array(Image.fromarray(arr.astype(np.float32), mode="F").resize((ncols, nrows), Image.BOX))


class Views:
    def __init__(self):
        self.raw = {n: view(n) for n in BOX}
        self.col, self.cov = {}, {}
        dims = {'front': (H, W), 'back': (H, W), 'right': (H, L), 'left': (H, L), 'top': (L, W), 'bottom': (W, L)}
        self.dims = dims
        for n, (r, c) in dims.items():
            rgb, m = self.raw[n]
            self.col[n], self.cov[n] = to_grid((rgb.astype(float), m), r, c)
        # silhouettes on the grid, 1 = figure
        sil = {n: (self.cov[n] > 0.5) for n in dims}
        self.sil = sil
        # side silhouette (z, y), head at y=0: the right figure and the left figure flipped, averaged
        self.S = ((self.cov['right'] + self.cov['left'][:, ::-1]) / 2) > 0.5          # (H rows top to bottom, L)
        self.F = ((self.cov['front'] + self.cov['back'][:, ::-1]) / 2) > 0.5          # (H, W): back is seen mirrored
        self.P = ((self.cov['bottom'][:, ::-1] ) > 0.5)                                # bottom: (W rows, L cols) head left -> reversed so col 0 = tail; flip back below
        self.P = self.cov['bottom'] > 0.5                                              # (W, L) head at col 0 (the board's bottom view has the head on the left)

    def consistency(self):
        """IoU between views that should be the same silhouette, after the per-view fit: front vs back (mirrored), right vs left (mirrored), top vs bottom"""
        def iou(a, b):
            return float((a & b).sum() / max(1, (a | b).sum()))
        t = self.sil['top']                                   # (L rows, W): head at the bottom row
        t = t[::-1, :]                                        # head at row 0
        b = self.sil['bottom'].T                              # (L, W)
        return {"front_vs_back": iou(self.sil['front'], self.sil['back'][:, ::-1]), "right_vs_left": iou(self.sil['right'], self.sil['left'][:, ::-1]),
                "top_vs_bottom": iou(t, b)}


def carve(V, feet=True):
    """visual hull occupancy[x, y, z] (z up). S: side (z,y). F: front (z,x). P: plan (x,y) from the bottom view."""
    S = V.S[::-1, :]            # (z up, y)
    F = V.F[::-1, :]            # (z, x)
    P = V.P                     # (x, y)
    occ = P[:, :, None] & S.T[None, :, :] & F.T[:, None, :]
    return occ


def face_dirs():
    # d = axis*2 + (1 if sign>0): 0 -x, 1 +x, 2 -y, 3 +y, 4 -z, 5 +z
    return [(0, -1), (0, 1), (1, -1), (1, 1), (2, -1), (2, 1)]


def exposed(occ, ax, sg):
    sh = np.roll(occ, -sg, axis=ax)
    if sg > 0:
        sl = [slice(None)] * 3; sl[ax] = slice(-1, None); sh[tuple(sl)] = False
    else:
        sl = [slice(None)] * 3; sl[ax] = slice(0, 1); sh[tuple(sl)] = False
    return occ & ~sh


def visible(occ, ax, sg):
    """exposed faces that nothing stands in front of along the view ray (orthographic camera looking against the normal)"""
    ex = exposed(occ, ax, sg)
    # cumulative occupancy in the direction of the normal (excluding self)
    c = np.cumsum(occ if sg > 0 else np.flip(occ, ax), axis=ax)
    if sg < 0:
        c = np.flip(c, ax)
    # for sg>0 we need the count of occupied cells strictly beyond; compute total - c
    tot = occ.sum(axis=ax, keepdims=True)
    beyond = (tot - c) if sg > 0 else (tot - c)
    # for sg<0 after flipping c counts cells with index <= i from the top end, so beyond cells (lower index) = tot - c as well
    return ex & (beyond == 0)


def face_uv(d, idx, shape):
    """(view name, row, col) of grid cube indices idx (3 arrays) seen from direction d"""
    x, y, z = idx
    nx, ny, nz = shape
    if d == 2:   return 'front', (nz - 1 - z), x
    if d == 3:   return 'back', (nz - 1 - z), (nx - 1 - x)
    if d == 1:   return 'right', (nz - 1 - z), y
    if d == 0:   return 'left', (nz - 1 - z), (ny - 1 - y)
    if d == 5:   return 'top', (ny - 1 - y), x
    if d == 4:   return 'bottom', x, y


def paint(V, occ, shade=True):
    """per face colour: the board view that sees the face squarely, sampled at the face's own cell; faces no view sees take the
    median of their nearest same-direction visible faces. Returns face colours float (6, nx, ny, nz, 3) and a 'seen' bool array."""
    from scipy.spatial import cKDTree
    nx, ny, nz = occ.shape
    rgb = np.zeros((6, nx, ny, nz, 3)); seen = np.zeros((6, nx, ny, nz), bool); ex_all = np.zeros_like(seen)
    for d, (ax, sg) in enumerate(face_dirs()):
        ex = exposed(occ, ax, sg); vis = visible(occ, ax, sg)
        ex_all[d] = ex
        idx = np.nonzero(vis)
        name, r, c = face_uv(d, idx, occ.shape)
        col, cov = V.col[name], V.cov[name]
        r = np.clip(r, 0, col.shape[0] - 1); c = np.clip(c, 0, col.shape[1] - 1)
        ok = cov[r, c] > 0.4      # the view's figure covers that cell
        good = tuple(a[ok] for a in idx)
        rgb[d][good] = col[r[ok], c[ok]]
        seen[d][good] = True
        # the rest of the exposed faces: nearest seen faces of the same direction
        todo = np.nonzero(ex & ~seen[d])
        if len(todo[0]) and seen[d].sum() > 5:
            src = np.argwhere(seen[d]); tree = cKDTree(src * np.array([1, 1, 1.0]))
            dist, nn = tree.query(np.argwhere(ex & ~seen[d]), k=min(5, len(src)))
            cols = rgb[d][tuple(src[nn].transpose(2, 0, 1))] if nn.ndim > 1 else rgb[d][tuple(src[nn].T)]
            rgb[d][todo] = np.median(cols, axis=1)
    return rgb, seen, ex_all


VIEWDIR = {  # view name: (axis, sign) of the direction from the figure towards the camera, in grid axes
    'front': (1, -1), 'back': (1, 1), 'right': (0, 1), 'left': (0, -1), 'top': (2, 1), 'bottom': (2, -1)}


def voxel_visible(occ, ax, sg):
    """occupied cubes with nothing between them and a camera on the (ax, sg) side"""
    c = np.cumsum(occ if sg > 0 else np.flip(occ, ax), axis=ax)
    if sg < 0:
        c = np.flip(c, ax)
    return occ & ((occ.sum(axis=ax, keepdims=True) - c) == 0)


def smooth_normals(occ, sigma=1.6):
    """outward unit normals of the cube surface from the blurred occupancy (a stair of cubes gets the slope's normal, not its steps')"""
    f = ndi.gaussian_filter(occ.astype(float), sigma)
    gx, gy, gz = np.gradient(f)
    n = -np.stack([gx, gy, gz], -1)
    return n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)


def paint2(V, occ, w_raw=0.35, min_cos=0.3):
    """colour every exposed face from the board view that sees the cube most squarely along its smoothed surface normal (blended with the
    face's own normal), among the views that can see the cube at all. No front colour is ever carried through the depth.
    Faces with no usable view take the median of the nearest painted faces of the same direction."""
    from scipy.spatial import cKDTree
    nx, ny, nz = occ.shape
    sn = smooth_normals(occ)
    vis = {v: voxel_visible(occ, *VIEWDIR[v]) for v in VIEWDIR}
    rgb = np.zeros((6, nx, ny, nz, 3)); seen = np.zeros((6, nx, ny, nz), bool); ex_all = np.zeros_like(seen)
    vnames = list(VIEWDIR)
    dirs = np.array([[1.0 if a == k else 0.0 for k in range(3)] for (a, s) in (VIEWDIR[v] for v in vnames)]) * np.array([[VIEWDIR[v][1]] for v in vnames])
    for d, (ax, sg) in enumerate(face_dirs()):
        ex = exposed(occ, ax, sg); ex_all[d] = ex
        idx = np.nonzero(ex)
        raw = np.zeros(3); raw[ax] = sg
        n = (1 - w_raw) * sn[idx] + w_raw * raw[None, :]
        n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
        score = n @ dirs.T                                          # (N, 6 views)
        for k, v in enumerate(vnames):
            score[:, k] = np.where(vis[v][idx], score[:, k], -9)
        best = score.argmax(1); bs = score.max(1)
        ok_all = np.zeros(len(best), bool); cols = np.zeros((len(best), 3))
        for k, v in enumerate(vnames):
            sel = (best == k) & (bs >= min_cos)
            if not sel.any():
                continue
            sub = tuple(a[sel] for a in idx)
            name, r, c = face_uv(d, sub, occ.shape) if False else _uv(v, sub, occ.shape)
            col, cov = V.col[v], V.cov[v]
            r = np.clip(r, 0, col.shape[0] - 1); c = np.clip(c, 0, col.shape[1] - 1)
            good = cov[r, c] > 0.4
            ii = np.nonzero(sel)[0][good]
            cols[ii] = col[r[good], c[good]]; ok_all[ii] = True
        good = tuple(a[ok_all] for a in idx)
        rgb[d][good] = cols[ok_all]; seen[d][good] = True
        todo = ex & ~seen[d]
        if todo.any() and seen[d].sum() > 5:
            src = np.argwhere(seen[d]); tree = cKDTree(src)
            q = np.argwhere(todo); dist, nn = tree.query(q, k=min(5, len(src)))
            rgb[d][tuple(q.T)] = np.median(rgb[d][tuple(src[nn].transpose(2, 0, 1))], axis=1)
    return rgb, seen, ex_all


def _uv(v, idx, shape):
    x, y, z = idx; nx, ny, nz = shape
    return {'front': ('front', nz - 1 - z, x), 'back': ('back', nz - 1 - z, nx - 1 - x), 'right': ('right', nz - 1 - z, y),
            'left': ('left', nz - 1 - z, ny - 1 - y), 'top': ('top', ny - 1 - y, x), 'bottom': ('bottom', x, y)}[v]


def to_grid_obj(occ, rgb, seen, ex_all, ncol=120, parts=None, margin=3):
    """quantise face colours to a palette, build a kit.Grid with per-face colours"""
    sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel/hand")
    import kit
    nx, ny, nz = occ.shape
    pts = rgb[ex_all]
    img = Image.fromarray(np.clip(pts, 0, 255).astype(np.uint8).reshape(-1, 1, 3))
    q = img.quantize(ncol, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    pal = np.array(q.getpalette()[:ncol * 3]).reshape(-1, 3) / 255.0
    idx = np.array(q).reshape(-1)
    pad = lambda a: np.pad(a, [(margin, margin)] * 3)
    palette = {f"c{i}": tuple(p) for i, p in enumerate(pal)}
    g = kit.Grid(nx + 2 * margin, ny + 2 * margin, nz + 2 * margin, palette)
    g.line_every = 1
    g.face = np.zeros((6,) + g.v.shape, np.int16)
    fi = np.zeros((6, nx, ny, nz), np.int16); fi[ex_all] = idx + 1
    for d in range(6):
        g.face[d][margin:-margin, margin:-margin, margin:-margin] = fi[d]
    # cube colour: the commonest face colour of the cube (used only where a face has none)
    cube = np.zeros((nx, ny, nz), np.int16)
    for d in range(6):
        cube = np.where(cube == 0, fi[d], cube)
    cube = np.where(occ & (cube == 0), 1, cube)
    g.v[margin:-margin, margin:-margin, margin:-margin] = np.where(occ, cube, 0)
    g.part[...] = 0
    if parts is None:
        g.begin("body"); g.part[g.v > 0] = g.cur
    else:
        for nm, mk in parts:
            g.begin(nm); m = np.zeros(g.v.shape, bool); m[margin:-margin, margin:-margin, margin:-margin] = mk & occ; g.part[m] = g.cur
        # anything unassigned goes to the first part
        g.part[(g.v > 0) & (g.part == 0)] = g.parts.index(parts[0][0])
    return g


def finish(g, tag, outdir, pivots=None):
    import export2
    os.makedirs(outdir, exist_ok=True)
    st = export2.export_grid("Frostfang", g, outdir, 3.0, pivots or {})
    return st
