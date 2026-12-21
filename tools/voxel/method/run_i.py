"""Method (i) = (e) with the head volume replaced by a full 2x sculpt (skull, muzzle, cheeks, brow ridges, chin wedge, ears, thick forward tusks); e's face features and paint on top. Budget test: cap 6,000 triangles (Addendum 4).
python3 -I tools/voxel/method/run_i.py <outdir>
Method (e): calibrated hull body (method b, 1x cubes) + a separately built, hand-placed head at double resolution.
python3 -I tools/voxel/method/run_e.py <outdir>      (candidate only: writes Frostfang.glb, atlas, stats.json; nothing is uploaded)
Grid: the whole model sits on a 2x grid (80 x 138 x 96 fine cubes; one hull cube = 2x2x2 fine cubes). The body is the hull occupancy and
hull face colours repeated onto 2x2x2 blocks for y >= YH (hull cubes). The head is every fine cube with y < YH: the visual hull carved again
at 2x from the board's views, plus hand-placed components at the board's measured landmarks (landmarks.py, fractions of figure height /
width from the floor / centre line): eyes (0.575 H, +-0.135 W), nose (0.523 H), sabre tusks (tips 0.19 H, centroids +-0.09 W), black brows,
muzzle pads and mouth, pink-lined ears, cheek and chin ruff tufts. Hull cubes inside the head's volume are not built (no doubling).
Colour: every exposed head face is painted by hullcore.paint2 (the board view that sees the face squarely along its smoothed normal; no
front colour is carried through depth); component colours (eye white, pupil, brow, nose, tusk cream, ear pink ...) are read off the board's
front figure and set per face. Head is its own rig part ('head')."""
import sys, os, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
import hullcore as hc

LOWZ = float(os.environ.get('LOWZ', 12.0))
YH = int(os.environ.get('YH', 22))                       # head/body seam in hull cubes from the nose
K2 = 2
NX, NY, NZ = hc.W * K2, hc.L * K2, hc.H * K2
X, Y, Z = np.meshgrid(np.arange(NX) + 0.5, np.arange(NY) + 0.5, np.arange(NZ) + 0.5, indexing="ij")
XH, YHc, ZH = X / K2, Y / K2, Z / K2           # fine cube centres in hull units
CX = hc.W / 2.0

# landmark numbers from tools/voxel/method/landmarks.py on the board's front figure (fractions)
LM = dict(eye_z=0.575 * hc.H, eye_dx=0.135 * hc.W, nose_z=0.523 * hc.H, tusk_tip_z=0.19 * hc.H, tusk_dx=0.09 * hc.W, tusk_top_z=0.42 * hc.H)


class V2:
    """the board's views on the 2x grid, same interface as hullcore.Views (col, cov, silhouettes)"""
    def __init__(self, V):
        self.col, self.cov = {}, {}
        dims = {'front': (hc.H, hc.W), 'back': (hc.H, hc.W), 'right': (hc.H, hc.L), 'left': (hc.H, hc.L), 'top': (hc.L, hc.W), 'bottom': (hc.W, hc.L)}
        for n, (r, c) in dims.items():
            rgb, m = V.raw[n]
            self.col[n], self.cov[n] = hc.to_grid((rgb.astype(float), m), r * K2, c * K2)
        self.S = ((self.cov['right'] + self.cov['left'][:, ::-1]) / 2) > 0.5
        self.F = ((self.cov['front'] + self.cov['back'][:, ::-1]) / 2) > 0.5
        self.P = self.cov['bottom'] > 0.5


def carve2(W2):
    S = W2.S[::-1, :]; F = W2.F[::-1, :]; P = W2.P
    return P[:, :, None] & S.T[None, :, :] & F.T[:, None, :]


def sweep(pts, wx, wy, xc):
    """tapering rod along pts [(y, z)] (hull units) at x = xc; wx, wy half widths at the two ends. Returns (mask, t) with t in 0..1 along the rod"""
    m = np.zeros((NX, NY, NZ), bool); tt = np.zeros((NX, NY, NZ))
    pts = np.array(pts, float)
    seg = np.diff(pts, axis=0); ln = np.linalg.norm(seg, axis=1); cum = np.concatenate([[0], np.cumsum(ln)]); tot = cum[-1]
    for i in range(len(seg)):
        for s in np.linspace(0, 1, 24):
            p = pts[i] + seg[i] * s; t = (cum[i] + s * ln[i]) / tot
            hx = wx[0] + (wx[1] - wx[0]) * t; hy = wy[0] + (wy[1] - wy[0]) * t
            hz = 0.45
            c = (np.abs(XH - xc) <= hx) & (np.abs(YHc - p[0]) <= hy) & (np.abs(ZH - p[1]) <= hz)
            tt[c & ~m] = t; m |= c
    return m, tt


def taper(p0, p1, w0, w1, d0, d1):
    """prism from p0 to p1 (x, y, z hull units), width x and depth y tapering"""
    m = np.zeros((NX, NY, NZ), bool)
    for t in np.linspace(0, 1, 40):
        c = [p0[k] + (p1[k] - p0[k]) * t for k in range(3)]
        w = (w0 + (w1 - w0) * t) / 2; d = (d0 + (d1 - d0) * t) / 2
        m |= (np.abs(XH - c[0]) <= w) & (np.abs(YHc - c[1]) <= d) & (np.abs(ZH - c[2]) <= 0.3)
    return m


def main(out):
    V = hc.Views()
    occ1 = hc.carve(V)
    rgb1, seen1, ex1 = hc.paint2(V, occ1)
    W2 = V2(V)
    occ = np.zeros((NX, NY, NZ), bool)
    body = np.repeat(np.repeat(np.repeat(occ1, K2, 0), K2, 1), K2, 2)
    body[:, :YH * K2, :] = False
    carve = carve2(W2); carve[:, YH * K2:, :] = False
    # ---- sculpted head volume (implicit primitives in hull units, x measured from the centre line, y from the nose, z up) ----
    xr = XH - CX
    SNAP = float(os.environ.get("SNAP", 0.5))     # coarse sculpt cell in hull units (1 = the hull grid, 0.5 = the fine grid)
    xs_, ys_, zs_ = [(np.floor(a / SNAP) + 0.5) * SNAP for a in (xr, YHc, ZH)]
    xs1c, ys1c, zs1c = [(np.floor(a) + 0.5) for a in (xr, YHc, ZH)]
    def ell(c, r, p=2.0, fine=False, coarse=False):
        a, b, d = (xr, YHc, ZH) if fine else ((xs1c, ys1c, zs1c) if coarse else (xs_, ys_, zs_))
        return (np.abs((a - c[0]) / r[0]) ** p + np.abs((b - c[1]) / r[1]) ** p + np.abs((d - c[2]) / r[2]) ** p) <= 1.0
    def tube(pts, rx, ry, xc):
        """curved tapering tube along pts [(y, z)] (z must be monotone), elliptical in (x, y); rx, ry = (base, tip); xc = (base, tip) centre"""
        pts = np.array(pts, float); zs = pts[:, 1]
        order = np.argsort(zs); zz = zs[order]; yy = pts[order, 0]
        tz = np.clip((ZH - zz[0]) / (zz[-1] - zz[0]), 0, 1)
        py = np.interp(ZH, zz, yy)
        t = 1 - tz if pts[0, 1] > pts[-1, 1] else tz             # 0 at the first point
        inside = (ZH >= zz[0]) & (ZH <= zz[-1])
        hx = rx[0] + (rx[1] - rx[0]) * t; hy = ry[0] + (ry[1] - ry[0]) * t; cx_ = xc[0] + (xc[1] - xc[0]) * t
        m = inside & (((xr - cx_) / hx) ** 2 + ((YHc - py) / hy) ** 2 <= 1.0)
        return m, np.where(m, t, 0.0)
    skull = ell((0, 18.0, 28.6), (9.6, 9.0, 8.6), 3.6)
    muzzle = ell((0, 6.5, 22.3), (7.2, 5.8, 4.5), 3.8)
    cheeks = ell((-6.4, 12.0, 24.0), (3.6, 4.4, 4.2), 3.8) | ell((6.4, 12.0, 24.0), (3.6, 4.4, 4.2), 3.8)
    brows = ell((-5.4, 10.6, 31.6), (4.4, 2.6, 1.3), 3.8) | ell((5.4, 10.6, 31.6), (4.4, 2.6, 1.3), 3.8)
    # cream chin-ruff wedge under the muzzle: widest at the jaw, narrowing downward, front face slanting back
    chinw = (ZH >= 12.0) & (ZH <= 18.6) & (YHc >= 3.6 + (18.6 - ZH) * 0.45) & (YHc <= 11.5) & (np.abs(xr) <= 1.6 + (ZH - 12.0) * 0.8)
    chinr = chinw & ((np.abs(xr) / (1.6 + (ZH - 12.0) * 0.8)) ** 2 + ((YHc - 8.0) / 4.5) ** 2 <= 1.6)
    # thick curved forward-pointing tusks: from the upper lip down, the belly bowing out, the tip turned forward
    tusk_path = [(3.8, 20.8), (3.1, 17.6), (2.9, 14.0), (2.9, 10.6), (3.0, 8.0)]
    tusk_masks = []
    for sgn in (-1, 1):
        m, tt = tube(tusk_path, (1.9, 0.9), (1.9, 0.9), (sgn * 4.2, sgn * 3.7))
        tusk_masks.append((m, tt, 0)); 
    tusk = tusk_masks[0][0] | tusk_masks[1][0]
    # ears: pointed cones, wide at the skull, apex up and out
    ear_cells = []; ears = np.zeros_like(carve)
    for sgn in (-1, 1):
        e, _ = tube([(17.6, 32.0), (17.0, 38.6)], (3.0, 0.3), (2.0, 0.3), (sgn * 8.2, sgn * 10.8))
        ears |= e; ear_cells.append(e)
    # cheek tufts of the mane (pale spikes pointing out and down) from the hull view as before
    ruff = np.zeros_like(carve)
    for sgn in (-1, 1):
        for i, (zz_, ln_, yy_) in enumerate([(25.0, 4.5, 14.0), (22.0, 5.2, 15.5), (19.0, 5.0, 16.5), (16.0, 4.2, 16.0)]):
            ruff |= taper((CX + sgn * 9.0, yy_, zz_), (CX + sgn * (9.0 + ln_), yy_ + 0.4, zz_ - 2.4), 1.6, 0.6, 2.8, 1.0)
    face_zone = ell((0, 17.0, 28.6), (9.9, 9.2, 8.8), coarse=True)
    env = ell((0, 30.0, 30.0), (17.5, 26.0, 21.0), 2.4, coarse=True)
    sculpt = (skull | muzzle | cheeks | brows | chinw | ears | tusk | 0) & (np.arange(NY)[None, :, None] < YH * K2)
    if os.environ.get('CNT'):
        sys.path.insert(0,'/tmp/claude-501/s/681227793266/scratchpad'); import cnt
        for nm,mk in dict(skull=skull,muzzle=muzzle,cheeks=cheeks,brows=brows,chinw=chinw,ears=ears,tusk=tusk,ruff=ruff,sculpt=sculpt,behind=(carve&~face_zone&env&(YHc>=9.0)),lower=(carve&(ZH<LOWZ)&~(skull|muzzle|cheeks)),carve=carve).items(): print(nm,cnt.quads(mk&(np.arange(NY)[None,:,None]<YH*K2)))
    # behind the face: the hull's mane volume, kept only outside a rounded envelope of the face and rounded at the corners
    behind = (carve & ~face_zone & (env if not os.environ.get('NOENV') else True) & (YHc >= 9.0)) | (carve & (ZH < LOWZ) & ~ell((0, 18.0, 28.6), (9.6, 9.0, 8.6), coarse=True))
    head = (sculpt | behind) & (np.arange(NY)[None, :, None] < YH * K2)
    def front_y():
        any_ = head.any(1); return np.where(any_, head.argmax(1), -1)
    # facial relief: brows, nose, muzzle pads rise one fine cube in front of the carve's surface
    fy = front_y()
    xi = np.arange(NX)[:, None]; zi = np.arange(NZ)[None, :]
    def emboss(cellmask, depth):
        add = np.zeros_like(head)
        for x, z in zip(*np.nonzero(cellmask & (fy >= 0))):
            y0 = fy[x, z]
            add[x, max(0, y0 - depth):y0, z] = True
        return add
    ez = LM['eye_z'] * K2; edx = LM['eye_dx'] * K2; nz_ = LM['nose_z'] * K2
    eye_w = np.zeros((NX, NZ), bool); eye_p = np.zeros((NX, NZ), bool); eye_h = np.zeros((NX, NZ), bool); brow = np.zeros((NX, NZ), bool)
    for sgn in (-1, 1):
        cxe = NX / 2 + sgn * edx
        eye_w |= (np.abs(xi - cxe) < 3.6) & (np.abs(zi - ez) < 3.1)
        pc = cxe - sgn * 0.8
        eye_p |= (np.abs(xi - pc) < 2.1) & (np.abs(zi - ez) < 2.6)
        eye_h |= (np.abs(xi - (pc + sgn * 0.9)) < 0.6) & (np.abs(zi - (ez + 1.6)) < 0.6)
        u = (xi - NX / 2) * sgn                      # distance from the centre line, outward positive
        zb = ez + 3.4 + np.clip((u - (edx - 3.6)) * 0.42, 0, 4)
        brow |= (np.abs(xi - cxe) < 4.4) & (zi >= np.round(zb)) & (zi < np.round(zb) + 2.2)
    nose = (np.abs(xi - NX / 2) < np.select([zi >= nz_ + 0.9, zi >= nz_ - 0.2, zi >= nz_ - 1.2], [4.6, 3.6, 2.6], 1.4)) & (zi >= nz_ - 2.2) & (zi < nz_ + 2.0)
    pads = ((np.abs(xi - NX / 2) >= 1.2) & (np.abs(xi - NX / 2) < 13.5)) & (zi >= 41) & (zi < 47.6)
    lipline = (np.abs(xi - NX / 2) < 13.5) & (zi >= 40) & (zi < 41)
    philt = (np.abs(xi - NX / 2) < 1.2) & (zi >= 40) & (zi < nz_ - 2.2)
    tongue = (np.abs(xi - NX / 2) < 5.0) & (zi >= 36) & (zi < 40)
    emb = emboss(brow, 1) | emboss(nose, 2)
    head |= emb
    fy2 = np.where(head.any(1), head.argmax(1), -1)   # surface after the relief
    # ---- occupancy: body + head ----
    # sweep the mane block back: its width grows with depth (the board's mane fans out behind the face), so the 3/4 view reads a wedge, not a wall
    TA, TB = 99.0, 0.5
    xs1_, ys1_, zs1_ = [(np.floor(a) + 0.5) for a in (xr, YHc, ZH)]
    trim = (np.abs(xs1_) > TA + TB * np.maximum(ys1_ - 8.0, 0)) & (ys1_ < 8 + (17.5 - TA) / TB + 0.01) & (zs1_ >= 13.0) & (ys1_ >= 8.0)
    body &= ~trim
    occ = body | head
    # ---- colour: paint2 on the fine grid for the head faces; the body keeps the hull's colours repeated onto 2x2x2 blocks ----
    rgbF, seenF, exF = hc.paint2(W2, occ)
    rgbB = np.repeat(np.repeat(np.repeat(rgb1, K2, 1), K2, 2), K2, 3)
    seenB = np.repeat(np.repeat(np.repeat(seen1, K2, 1), K2, 2), K2, 3)
    ishead = np.zeros_like(occ); ishead[:, :YH * K2, :] = True; 
    rgbF = rgbF.astype(np.float32); rgbB = rgbB.astype(np.float32)
    rgb = np.where(ishead[None, :, :, :, None], rgbF, rgbB)
    del rgbB
    ex = exF.copy()
    # no colour streaks: the sculpt's side, top and under faces in front of the mane take the fur colour (median of the painted front fur), not a board column dragged through depth
    fy_ = np.arange(NY)[None, :, None]
    furzone = sculpt.astype(bool) & (fy_ < 18)
    cand = rgbF[2][ex[2] & furzone]
    fur = np.median(cand[cand.min(-1) > 205], axis=0)
    for d in (0, 1, 4, 5):
        sel = exF[d] & furzone
        rgb[d][sel] = fur
    # body faces at the cut plane were interior in the hull (no colour): take the nearest painted face of the same direction
    from scipy.spatial import cKDTree
    have = np.where(ishead[None], seenF, seenB)
    for d in range(6):
        need = ex[d] & ~have[d]
        if need.any() and have[d].any():
            src = np.argwhere(have[d]); tree = cKDTree(src); q = np.argwhere(need)
            for c0 in range(0, len(q), 20000):
                qq = q[c0:c0 + 20000]
                _, nn = tree.query(qq, k=min(5, len(src)))
                rgb[d][tuple(qq.T)] = np.median(rgb[d][tuple(src[nn].transpose(2, 0, 1))], axis=1)
    # ---- component colours (read off the board's front figure) ----
    FEAT = {"eye_white": "#f4f2f8", "pupil": "#14101c", "highlight": "#ffffff", "brow": "#1b1624", "nose": "#2a1d33", "pad": "#f3eef2",
            "lip": "#3b2a45", "tongue": "#f0a468", "tusk_hi": "#f6e7b4", "tusk_lo": "#e3c27c", "tusk_edge": "#c9a35a",
            "ear": "#7b5ba8", "ear_in": "#e98aa8", "blush": "#f2a98a", "chin": "#f1e7d0"}
    names = list(FEAT)
    featidx = np.zeros((6, NX, NY, NZ), np.int16)         # feature colour index + 1, per face
    def setf(d, mask, name):
        featidx[d][mask & exF[d]] = names.index(name) + 1
    def front_cells(cell2d, y_is_surface=True):
        """3D mask of the cubes at the front surface of the head for the (x, z) cells"""
        m = np.zeros_like(head)
        for x, z in zip(*np.nonzero(cell2d & (fy2 >= 0))):
            m[x, fy2[x, z], z] = True
        return m
    # -y faces are d = 2
    setf(2, front_cells(pads), "pad")
    setf(2, front_cells(lipline), "lip"); setf(2, front_cells(philt), "lip"); setf(2, front_cells(tongue), "tongue")
    setf(2, front_cells(eye_w), "eye_white"); setf(2, front_cells(eye_p), "pupil"); setf(2, front_cells(eye_h), "highlight")
    blush = np.zeros((NX, NZ), bool)
    for sgn in (-1, 1):
        blush |= (np.abs(xi - (NX / 2 + sgn * (edx + 4.2))) < 2.4) & (np.abs(zi - (ez - 5.0)) < 1.1)
    setf(2, front_cells(blush), "blush")
    # embossed cubes keep their colour on every face
    def allfaces(mask, name):
        for d in range(6):
            setf(d, mask, name)
    allfaces(emboss(brow, 1) & head, "brow"); allfaces(emboss(nose, 2) & head, "nose")
    # tusks: cream, amber toward the tip, darker on the outer edge columns
    for m, tt, xs0 in tusk_masks:
        allfaces(m & (tt < 0.55), "tusk_hi"); allfaces(m & (tt >= 0.55), "tusk_lo")
    for d in (0, 1):   # the side faces get the edge tone
        setf(d, tusk, "tusk_edge")
    allfaces(chinw & head & ~tusk, "chin")
    # ears
    for e in ear_cells:
        allfaces(e, "ear")
        zs = np.nonzero(e.any((0, 1)))[0]
        inner = ndi.binary_erosion(e.any(1), iterations=2) & (np.arange(NZ)[None, :] >= zs.min() + 2)
        im = np.zeros_like(head)
        for x, z in zip(*np.nonzero(inner)):
            ys = np.nonzero(e[x, :, z])[0]
            im[x, ys.min(), z] = True
        setf(2, im, "ear_in")
    # ---- palette: quantise the board colours, then add the exact component colours ----
    sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel/hand")
    import kit
    ncol = 140
    pts = rgb[ex]
    q = Image.fromarray(np.clip(pts, 0, 255).astype(np.uint8).reshape(-1, 1, 3)).quantize(ncol, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    pal = np.array(q.getpalette()[:ncol * 3]).reshape(-1, 3) / 255.0
    idx = np.array(q).reshape(-1)
    palette = {f"c{i}": tuple(p) for i, p in enumerate(pal)}
    for n in names:
        palette["f_" + n] = kit.hexrgb(FEAT[n])
    margin = 3
    g = kit.Grid(NX + 2 * margin, NY + 2 * margin, NZ + 2 * margin, palette)
    g.line_every = 1
    g.face = np.zeros((6,) + g.v.shape, np.int16)
    fi = np.zeros((6, NX, NY, NZ), np.int16); fi[ex] = idx + 1
    fm = featidx > 0
    fi[fm] = ncol + featidx[fm]
    for d in range(6):
        g.face[d][margin:-margin, margin:-margin, margin:-margin] = fi[d]
    cube = np.zeros((NX, NY, NZ), np.int16)
    for d in range(6):
        cube = np.where(cube == 0, fi[d], cube)
    cube = np.where(occ & (cube == 0), 1, cube)
    g.v[margin:-margin, margin:-margin, margin:-margin] = np.where(occ, cube, 0)
    g.part[...] = 0
    g.begin("body"); bi = g.cur; g.begin("head"); hi_ = g.cur
    pm = np.zeros(g.v.shape, np.int16)
    pm[margin:-margin, margin:-margin, margin:-margin] = np.where(ishead, hi_, bi)
    g.part[g.v > 0] = pm[g.v > 0]
    st = hc.finish(g, "i", out, {"head": "centre"})
    st["method"] = "i: hull body (1x) + full 2x sculpted head, e face features; 6000-tri budget test (tools/voxel/method/run_i.py)"
    st["seam_y_hull_cubes"] = YH
    st["landmarks_used"] = {k: round(float(v), 3) for k, v in LM.items()}
    json.dump(st, open(os.path.join(out, "stats.json"), "w"), indent=1)
    print(st["triangles"], st["size_studs"], {k: v["triangles"] for k, v in st["parts"].items()}, "head cubes", int(head.sum()), "body", int(body.sum()))


if __name__ == "__main__":
    main(sys.argv[1])
