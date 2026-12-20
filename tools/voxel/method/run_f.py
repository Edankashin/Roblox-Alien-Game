"""Method (f) = method (e) plus: sabre tusks, stepped rounded cheeks (muzzle protrudes, cheeks recessed on a quarter-ellipse), recessed eyes under overhanging brows, rounded plan corners, painted crown without riser bands, no seam ledge.
python3 -I tools/voxel/method/run_f.py <outdir>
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

MUZ, STEP, KC = 15.0, 3, 24.0
RC0, RK = 14.0, 18.0   # rounded outer corner: starts RC0 fine cubes off the centre line, falls back RK fine cubes at the edge   # muzzle half width (fine cubes), first cheek step, cheek set-back at the head's edge (fine cubes)
YH = 22                       # head/body seam in hull cubes from the nose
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
    head = carve2(W2); head[:, YH * K2:, :] = False
    # ---- face shaping: the muzzle (|dx| < 14 fine cubes) keeps the front plane, the cheeks fall back on a stepped quarter-ellipse (rounded
    # head corners, muzzle in front of the cheeks); only the cheek columns are cut, so the side silhouette (min y over x) is unchanged ----
    dxf = np.abs(np.arange(NX) + 0.5 - NX / 2.0)
    tc = np.clip((dxf - MUZ) / (np.array([dxf[head.any((1, 2))].max()]) - MUZ), 0, 1)
    ycut = np.where(dxf > MUZ, np.round(STEP + (KC - STEP) * (1 - np.sqrt(1 - tc ** 2))), 0).astype(int)
    dmax = dxf[head.any((1, 2))].max()
    t2 = np.clip((dxf - RC0) / (dmax - RC0), 0, 1)
    ycut = np.maximum(ycut, np.where(dxf > RC0, 23 + np.round(RK * (1 - np.sqrt(1 - t2 ** 2))), 0).astype(int))   # outer corner: quarter-ellipse past the cheek plane (y = 23)
    yy_ = np.arange(NY)[None, :, None]
    head &= ~(yy_ < ycut[:, None, None])
    # ---- head components (hand placed at landmarks; sizes read off the board's front and side figures) ----
    comps = {}
    fixc = {}      # name -> (mask of cubes, colour hex)  every face of these cubes
    facec = []     # (direction index, mask of cubes, colour)  front faces painted on the existing surface
    # surface depth per (x, z) column of the head carve: first occupied y
    def front_y():
        any_ = head.any(1); fy = np.where(any_, head.argmax(1), -1); return fy
    # tusks: long thin curved sabres from the muzzle corners, down and slightly forward, tapering 3x3 -> 1x1 fine cubes, clear gap between them
    tusk_path = [(1.6, 21.6), (1.1, 19.0), (0.7, 16.0), (0.5, 13.0), (0.7, 10.0), (1.2, 7.4), (1.9, 5.6)]
    tusk_masks = []
    for sgn in (-1, 1):
        xs0 = CX + sgn * 4.9; xs1 = CX + sgn * 3.9
        m = np.zeros((NX, NY, NZ), bool); tt = np.zeros((NX, NY, NZ))
        pts = np.array(tusk_path, float); seg = np.diff(pts, axis=0); ln = np.linalg.norm(seg, axis=1); cum = np.concatenate([[0], np.cumsum(ln)]); tot = cum[-1]
        for i in range(len(seg)):
            for s_ in np.linspace(0, 1, 40):
                p = pts[i] + seg[i] * s_; t = (cum[i] + s_ * ln[i]) / tot
                xc = xs0 + (xs1 - xs0) * t
                w = np.interp(t, [0, 0.35, 0.7, 1.0], [0.78, 0.62, 0.40, 0.2])      # half width in hull units: 3 -> 2 -> 1 fine cubes
                c = (np.abs(XH - xc) <= w) & (np.abs(YHc - p[0]) <= w) & (np.abs(ZH - p[1]) <= 0.3)
                tt[c & ~m] = t; m |= c
        tusk_masks.append((m, tt, xs0))
    tusk = tusk_masks[0][0] | tusk_masks[1][0]
    # ears: purple prisms leaning out, pink inside on the front face
    ears = np.zeros_like(head)
    ear_cells = []
    for sgn in (-1, 1):
        e = taper((CX + sgn * 9.6, 17.4, 29.0), (CX + sgn * 11.4, 17.0, 37.2), 5.6, 1.2, 4.6, 1.8)
        ears |= e; ear_cells.append(e)
    # cheek ruff: pale tufts pointing out and down; chin ruff: spikes pointing down
    ruff = np.zeros_like(head)
    for sgn in (-1, 1):
        for i, (zz, ln_, yy) in enumerate([(25.0, 4.5, 13.0), (22.0, 5.2, 15.0), (19.0, 5.0, 16.0), (16.0, 4.2, 15.0)]):
            ruff |= taper((CX + sgn * 9.5, yy, zz), (CX + sgn * (9.5 + ln_), yy + 0.4, zz - 2.4), 1.6, 0.6, 2.8, 1.0)
    for i, xx in enumerate(np.linspace(-6.0, 6.0, 5)):
        ruff |= taper((CX + xx, 6.0 + (1.2 if i % 2 else 0), 12.6), (CX + xx * 1.05, 6.4 + (1.2 if i % 2 else 0), 8.4 - (0.8 if i % 2 else 0)), 2.2, 0.8, 2.6, 1.0)
    head |= ears | ruff | tusk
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
    sock = eye_w & ~brow
    for x, z in zip(*np.nonzero(sock & (fy >= 0))):        # eyes sit in sockets under overhanging brows
        head[x, fy[x, z]:fy[x, z] + 2, z] = False
    fy = front_y()
    nose = (np.abs(xi - NX / 2) < np.select([zi >= nz_ + 0.9, zi >= nz_ - 0.2, zi >= nz_ - 1.2], [4.6, 3.6, 2.6], 1.4)) & (zi >= nz_ - 2.2) & (zi < nz_ + 2.0)
    pads = ((np.abs(xi - NX / 2) >= 1.2) & (np.abs(xi - NX / 2) < 13.5)) & (zi >= 41) & (zi < 47.6)
    lipline = (np.abs(xi - NX / 2) < 13.5) & (zi >= 40) & (zi < 41)
    philt = (np.abs(xi - NX / 2) < 1.2) & (zi >= 40) & (zi < nz_ - 2.2)
    tongue = (np.abs(xi - NX / 2) < 5.0) & (zi >= 36) & (zi < 40)
    emb = emboss(brow, 2) | emboss(nose, 2)
    head |= emb
    fy2 = np.where(head.any(1), head.argmax(1), -1)   # surface after the relief
    head &= ~(np.arange(NY)[None, :, None] >= YH * K2)
    # ---- occupancy: body + head ----
    occ = body | head
    # ---- colour: paint2 on the fine grid for the head faces; the body keeps the hull's colours repeated onto 2x2x2 blocks ----
    rgbF, seenF, exF = hc.paint2(W2, occ, w_raw=0.0)     # w_raw 0: a crown riser takes the colour of the slope it belongs to (no alternating riser/tread bands)
    # chin and jaw below the mouth: every face takes the front view's colour (the bottom view's dark belly colour was painting the chin lavender)
    zc = np.arange(NZ)[None, None, :]; xc_ = np.arange(NX)[:, None, None]; yc_ = np.arange(NY)[None, :, None]
    jaw = (zc < 44) & (np.abs(xc_ + 0.5 - NX / 2) < MUZ + 4) & (yc_ < 36)
    fcol, fcov = W2.col['front'], W2.cov['front']
    chin = np.array([236.0, 231.0, 243.0])
    for d in (2, 4, 5, 0, 1):
        sel = exF[d] & jaw
        if d in (0, 1):
            continue
        if d in (4, 5):
            rgbF[d][sel] = chin       # step risers on the receding jaw: one pale chin colour (the front colour smeared along them read as bands)
            continue
        ii = np.nonzero(sel)
        r_ = np.clip(NZ - 1 - ii[2], 0, fcol.shape[0] - 1); c_ = np.clip(ii[0], 0, fcol.shape[1] - 1)
        ok = fcov[r_, c_] > 0.4
        rgbF[d][tuple(a[ok] for a in ii)] = fcol[r_[ok], c_[ok]]
    rgbB = np.repeat(np.repeat(np.repeat(rgb1, K2, 1), K2, 2), K2, 3)
    seenB = np.repeat(np.repeat(np.repeat(seen1, K2, 1), K2, 2), K2, 3)
    ishead = np.zeros_like(occ); ishead[:, :YH * K2, :] = True
    rgb = np.where(ishead[None, :, :, :, None], rgbF, rgbB)
    ex = exF.copy()
    # body faces at the cut plane were interior in the hull (no colour): take the nearest painted face of the same direction
    from scipy.spatial import cKDTree
    have = np.where(ishead[None], seenF, seenB)
    for d in range(6):
        need = ex[d] & ~have[d]
        if d == 2:
            ledge = np.zeros(occ.shape, bool); ledge[:, YH * K2:YH * K2 + 2, :] = True      # the cut-plane rows of the body
            need = ex[d] & ~ishead & ledge
        if d == 2 and need.any():
            # the ledge where the head ends and the body begins faces the front but belongs to the body's side: take the colour of the nearest
            # painted body faces of any direction (not the muzzle's pale front colour: that was the pale seam)
            pool = np.zeros(occ.shape, bool); pool[:, YH * K2:YH * K2 + 14, :] = True
            srcs = []
            for dd in (0, 1, 5):
                a_ = np.argwhere(have[dd] & ex[dd] & pool); srcs.append((a_, rgb[dd][tuple(a_.T)]))
            pos = np.concatenate([a for a, _ in srcs]); col_ = np.concatenate([c for _, c in srcs])
            q = np.argwhere(need); tree = cKDTree(pos); _, nn = tree.query(q, k=min(6, len(pos)))
            rgb[d][tuple(q.T)] = np.median(col_[nn], axis=1)
            continue
        if need.any() and have[d].any():
            src = np.argwhere(have[d]); tree = cKDTree(src); q = np.argwhere(need)
            _, nn = tree.query(q, k=min(5, len(src)))
            rgb[d][tuple(q.T)] = np.median(rgb[d][tuple(src[nn].transpose(2, 0, 1))], axis=1)
    # ---- component colours (read off the board's front figure) ----
    FEAT = {"eye_white": "#f4f2f8", "pupil": "#14101c", "highlight": "#ffffff", "brow": "#1b1624", "nose": "#2a1d33", "pad": "#f3eef2",
            "lip": "#3b2a45", "tongue": "#f0a468", "tusk_hi": "#f6e7b4", "tusk_lo": "#e3c27c", "tusk_edge": "#c9a35a",
            "ear": "#7b5ba8", "ear_in": "#e98aa8", "blush": "#f2a98a"}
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
    allfaces(emboss(brow, 2) & head, "brow"); allfaces(emboss(nose, 2) & head, "nose")
    # tusks: cream, amber toward the tip, darker on the outer edge columns
    for m, tt, xs0 in tusk_masks:
        allfaces(m & (tt < 0.6), "tusk_hi"); allfaces(m & (tt >= 0.6), "tusk_lo")
        for d in (0, 1):
            setf(d, m & (tt >= 0.8), "tusk_edge")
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
    st = hc.finish(g, "f", out, {"head": "centre"})
    st["method"] = "f: method e + sabre tusks, rounded stepped cheeks, eye sockets under brows, seam and banding fixes (tools/voxel/method/run_f.py)"
    st["seam_y_hull_cubes"] = YH
    st["landmarks_used"] = {k: round(float(v), 3) for k, v in LM.items()}
    json.dump(st, open(os.path.join(out, "stats.json"), "w"), indent=1)
    print(st["triangles"], st["size_studs"], {k: v["triangles"] for k, v in st["parts"].items()}, "head cubes", int(head.sum()), "body", int(body.sum()))


if __name__ == "__main__":
    main(sys.argv[1])
