"""Method (g) = (e) + head carved from the board's 3/4 front and 3/4 back silhouettes (b3 cameras), rounded muzzle in front of a recessed eye plane, cream chin, taller pointed ears, mid-length clean tusks.
python3 -I tools/voxel/method/run_g.py <outdir>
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
import hullcore as hc, threeq as tq
CAMS = {"q_front": dict(az=40, el=10, s=2.943335242792615, tx=-17.80294080832408, ty=153.40060283220078),
        "q_back": dict(az=70, el=15, s=2.875851980464705, tx=43.91400257487665, ty=123.65693026835365)}   # b3 fits (cams.json)
BLK = int(os.environ.get("BLK", 8))
GROW = int(os.environ.get("GROW", 1))

MUZ_RX, MUZ_CZ, MUZ_RZ, RECESS = 15.0, 45.0, 11.0, 3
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
    # ---- 3/4 carve of the head volume: drop fine cubes whose centre projects outside the board's 3/4 figure (cams in hull units) ----
    class _O:  # adapter: tq.carve_with works on argwhere(occ)+0.5 in hull units; here fine cubes /K2
        pass
    n0 = int(head.sum())
    for nm in ('q_front', 'q_back'):
        a_, m_ = tq.qview(nm)
        from scipy import ndimage as _ndi
        mg = _ndi.binary_dilation(m_, iterations=GROW)
        idx = np.argwhere(head); pts = (np.floor(idx / BLK) * BLK + BLK / 2.0) / K2        # decide per BLK-fine-cube block (coarser steps, fewer triangles)
        px, py, _ = tq.project(pts, nm, CAMS[nm]['az'], CAMS[nm]['el'])
        xs = np.round(px * CAMS[nm]['s'] + CAMS[nm]['tx']).astype(int); ys = np.round(py * CAMS[nm]['s'] + CAMS[nm]['ty']).astype(int)
        ok = (xs >= 0) & (xs < m_.shape[1]) & (ys >= 0) & (ys < m_.shape[0]); inside = np.zeros(len(pts), bool); inside[ok] = mg[ys[ok], xs[ok]]
        head[tuple(idx[~inside].T)] = False
    print("3/4 carve removed", n0 - int(head.sum()), "of", n0, "head cubes; head z extent", np.nonzero(head.any((0, 1)))[0][[0, -1]])
    # ---- muzzle in front of a recessed eye plane: columns outside an ellipse (x, z) are cut back by up to RECESS fine cubes ----
    gfy = int(np.where(head.any((0, 2)))[0].min())
    _x = (np.arange(NX)[:, None] + 0.5 - NX / 2.0); _z = np.arange(NZ)[None, :] + 0.5
    _r = np.sqrt((_x / MUZ_RX) ** 2 + ((_z - MUZ_CZ) / MUZ_RZ) ** 2)
    _cut = np.round(np.clip((_r - 1.0) * 5.0, 0, 1) * RECESS).astype(int) * (_z >= 34)
    _yy = np.arange(NY)[None, :, None]
    head &= ~(_yy < (gfy + _cut)[:, None, :])
    print("front plane y (fine)", gfy)
    # ---- head components (hand placed at landmarks; sizes read off the board's front and side figures) ----
    comps = {}
    fixc = {}      # name -> (mask of cubes, colour hex)  every face of these cubes
    facec = []     # (direction index, mask of cubes, colour)  front faces painted on the existing surface
    # surface depth per (x, z) column of the head carve: first occupied y
    def front_y():
        any_ = head.any(1); fy = np.where(any_, head.argmax(1), -1); return fy
    # tusks: two sabres, set apart (+-0.09 W at the centroid), curved: top at the lip, belly forward, tip back and down
    tusk_path = [(2.0, 20.6), (1.6, 18.2), (1.2, 15.8), (1.0, 13.4), (1.1, 11.2), (1.4, 9.4), (1.8, 8.2)]
    tusk_masks = []
    for sgn in (-1, 1):
        xs0 = CX + sgn * 4.8; xs1 = CX + sgn * 3.9
        m = np.zeros((NX, NY, NZ), bool); tt = np.zeros((NX, NY, NZ))
        pts = np.array(tusk_path, float); seg = np.diff(pts, axis=0); ln = np.linalg.norm(seg, axis=1); cum = np.concatenate([[0], np.cumsum(ln)]); tot = cum[-1]
        for i in range(len(seg)):
            for s in np.linspace(0, 1, 40):
                p = pts[i] + seg[i] * s; t = (cum[i] + s * ln[i]) / tot
                xc = xs0 + (xs1 - xs0) * t
                hx = np.interp(t, [0, 0.4, 0.75, 1.0], [0.95, 0.75, 0.5, 0.25]); hy = np.interp(t, [0, 0.4, 0.75, 1.0], [0.95, 0.75, 0.5, 0.25])
                c = (np.abs(XH - xc) <= hx) & (np.abs(YHc - p[0]) <= hy) & (np.abs(ZH - p[1]) <= 0.3)
                tt[c & ~m] = t; m |= c
        tusk_masks.append((m, tt, xs0))
    tusk = tusk_masks[0][0] | tusk_masks[1][0]
    # ears: purple prisms leaning out, pink inside on the front face
    ears = np.zeros_like(head)
    ear_cells = []
    for sgn in (-1, 1):
        e = taper((CX + sgn * 9.4, 17.4, 28.0), (CX + sgn * 11.8, 17.0, 40.0), 6.0, 0.6, 5.0, 1.2)
        ears |= e; ear_cells.append(e)
    # cheek ruff: pale tufts pointing out and down; chin ruff: spikes pointing down
    ruff = np.zeros_like(head)
    for sgn in (-1, 1):
        for i, (zz, ln_, yy) in enumerate([(25.0, 4.5, 13.0), (22.0, 5.2, 15.0), (19.0, 5.0, 16.0), (16.0, 4.2, 15.0)]):
            ruff |= taper((CX + sgn * 9.5, yy, zz), (CX + sgn * (9.5 + ln_), yy + 0.4, zz - 2.4), 1.6, 0.6, 2.8, 1.0)
    chinr = np.zeros_like(head)
    for i, xx in enumerate(np.linspace(-2.4, 2.4, 3)):
        chinr |= taper((CX + xx, 6.0 + (1.2 if i % 2 else 0), 13.4), (CX + xx * 1.05, 6.4 + (1.2 if i % 2 else 0), 10.2 - (0.8 if i % 2 else 0)), 2.2, 0.8, 2.6, 1.0)
        ruff |= taper((CX + xx, 6.0 + (1.2 if i % 2 else 0), 13.4), (CX + xx * 1.05, 6.4 + (1.2 if i % 2 else 0), 10.2 - (0.8 if i % 2 else 0)), 2.2, 0.8, 2.6, 1.0)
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
    nose = (np.abs(xi - NX / 2) < np.select([zi >= nz_ + 0.9, zi >= nz_ - 0.2, zi >= nz_ - 1.2], [4.6, 3.6, 2.6], 1.4)) & (zi >= nz_ - 2.2) & (zi < nz_ + 2.0)
    pads = ((np.abs(xi - NX / 2) >= 1.2) & (np.abs(xi - NX / 2) < 13.5)) & (zi >= 41) & (zi < 47.6)
    lipline = (np.abs(xi - NX / 2) < 13.5) & (zi >= 40) & (zi < 41)
    philt = (np.abs(xi - NX / 2) < 1.2) & (zi >= 40) & (zi < nz_ - 2.2)
    tongue = (np.abs(xi - NX / 2) < 5.0) & (zi >= 36) & (zi < 40)
    emb = emboss(brow, 1) | emboss(nose, 2)
    head |= emb
    fy2 = np.where(head.any(1), head.argmax(1), -1)   # surface after the relief
    head &= ~(np.arange(NY)[None, :, None] >= YH * K2)
    # ---- occupancy: body + head ----
    occ = body | head
    # ---- colour: paint2 on the fine grid for the head faces; the body keeps the hull's colours repeated onto 2x2x2 blocks ----
    rgbF, seenF, exF = hc.paint2(W2, occ)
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
        if need.any() and have[d].any():
            src = np.argwhere(have[d]); tree = cKDTree(src); q = np.argwhere(need)
            _, nn = tree.query(q, k=min(5, len(src)))
            rgb[d][tuple(q.T)] = np.median(rgb[d][tuple(src[nn].transpose(2, 0, 1))], axis=1)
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
    # cream chin: the ruff under the jaw and the jaw's front and underside faces below the lip line
    allfaces(chinr & head, "chin")
    jawm = np.zeros_like(head); jawm[(np.abs(np.arange(NX)[:, None, None] + 0.5 - NX / 2) < MUZ_RX - 5) & (np.arange(NZ)[None, None, :] < 39) & (np.arange(NZ)[None, None, :] >= 30) & (np.arange(NY)[None, :, None] < 40)] = True
    setf(4, jawm & head & ~tusk, "chin")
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
    st = hc.finish(g, "e", out, {"head": "centre"})
    st["method"] = "e: calibrated hull body (1x) + hand-placed head at 2x (tools/voxel/method/run_e.py)"
    st["seam_y_hull_cubes"] = YH
    st["landmarks_used"] = {k: round(float(v), 3) for k, v in LM.items()}
    json.dump(st, open(os.path.join(out, "stats.json"), "w"), indent=1)
    print(st["triangles"], st["size_studs"], {k: v["triangles"] for k, v in st["parts"].items()}, "head cubes", int(head.sum()), "body", int(body.sum()))


if __name__ == "__main__":
    main(sys.argv[1])
