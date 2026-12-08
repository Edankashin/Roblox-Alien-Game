"""Zapfinch, built by hand as cubes, part by part (board: media/alien-production-v4/aliens/Zapfinch/candidate_board.png;
no grass, no labels, no sparks). Axes: x right, y back (front faces -y), z up. The bird faces -y.
Plain Python prints stats; in Blender: kit.to_blender(zapfinch.build(), "Zapfinch", glow=zapfinch.GLOW).

MEASUREMENTS (second attempt). The board figures were box-downsampled to 58 rows (feet to crest tip), which puts one
cube at 11.3 px on gen_front.png (588 px wide -> 52 cubes) and 11.1 px on gen_right.png (564 px -> 51 cubes).
"map" coordinates: dx = cubes right of the mirror plane (front figure), my = column of the right figure counted from
the beak tip (front -> back), z = row from the ground. Grid: x = CX + dx, y = my + 4, z = z.

  part              front (dx range, z range)        right (my range, z range)       notes
  body egg          -14..14, 8..36                   8..41, 8..36                    centre my 25, z 22
  head              -4.3..4.3, 28..38                6..20, 28..38                   boxy, white cheek panel round the eye
  beak              -3..3, 27..32                    0..9, 28..32                    hooked tip down at my 0-1
  eye (each side)   on the side face                 10..17, 29..34                  white patch 7, dark ring 5, green 3
  legs              +-3.5 centres, shank 3 wide      shank my 25-28, z 4-7           thigh (teal) z 8-12, 5 wide
  feet              8 wide each, z 0..3              my 19..31                       3 toes forward, one back
  collar arch       outer +-14.5, z 14..49.5         my 20..38 above the body        inner hole +-6 up to z 37
                    white band 4 inside, yellow      side face: white crescent       white cap at |dx|<3.5 z 44-47
                    outer; breast bulge u<7.6         my 21-28, yellow to my 33.5     hole widens below z 28
  crest (yellow)    base 8 wide at z 45, tip z 57    my 26..35                       stepped, 2 wide at the tip
  antennae          +-1.5..3 , z 38..50              my 20..24                       cyan 3-cube balls z 47-49
  upper feathers U  root (+-8.5, z 38) tip (+-12, z 56.5)   my 32..39              hw 4.4
  wing W1 up-out    root (+-11, z 29) tip (+-23, z 36)      tip my 49              hw 4
  wing W2 out       root (+-11, z 25) tip (+-27, z 24.5)    tip my 50, yellow tip  hw 3.5
  wing W3 down-out  root (+-11, z 21) tip (+-21, z 15)      tip my 46, yellow tip  hw 3.2
  skirt S           root (+-10, z 16) tip (+-14, z 9)       tip my 40              hw 2, teal
  wing medallions   built at dx +-16.4 (outside the arch), my 26, z 30.5 and 19.5, white buttons ~5 across
  tail plate        +-12.5, z 13..37 behind the body   my 38..42
  back medallions   dx -9, 0, +9 at z 25, 27, 25, diameter 6.5, yellow gear rims (back figure)
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else "tools/voxel/hand")
import numpy as np
import kit
from bob import _noise

PAL = {
    "cyan": "#00D8FF", "cyan_lit": "#3DE8FF", "teal": "#00A9D6", "teal_deep": "#0786B4",
    "yellow": "#FFD21A", "yellow_lit": "#FFF04A", "yellow_shade": "#EDB200",
    "white": "#FFFFFF", "gray": "#E6E8ED", "green": "#3EE25A", "outline": "#0F1A0F",
}
GLOW = ()
HERO_DIR = (-1.0, -0.3, 0.33)
NX, NY, NZ = 60, 60, 62
CX = 30.0
YO = 4  # grid y = map y + YO


def Y(my):
    return my + YO


def sym_noise(g, cell, seed):
    """value noise mirrored across the plane x = CX, so tones are symmetric too"""
    n = _noise(g, cell, seed)
    return np.where(g.x < CX, n[::-1, :, :], n)


def tone(g, mask, lit, shade, seed, cell=2, hi=0.68, lo=0.32, bias=0.0):
    n = sym_noise(g, cell, seed) + bias
    g.paint(mask & (n > hi), lit)
    g.paint(mask & (n < lo), shade)


def mirror_part(g, src, dst):
    """copy every cube of part src mirrored across x = CX into part dst"""
    g.begin(dst)
    si = g.parts.index(src)
    m = g.part == si
    mm = m[::-1, :, :]
    vv = g.v[::-1, :, :]
    g.v[mm] = vv[mm]
    g.part[mm] = g.cur


def feather(g, root, tip, hw, th=2.2, jag=True, plane=None):
    """A pointed leaf drawn in the front plane (x, z) from root to tip, half-width hw, swept back in y from root[1] to
    tip[1] and th cubes thick in y. Drawing the outline in the plane the board shows it in keeps the silhouette clean.
    Returns (mask, t, ds, dy, w): t along 0..1, ds across (cubes)."""
    a = np.array(root, float); b = np.array(tip, float)
    d2 = np.array([b[0] - a[0], b[2] - a[2]]); L = np.linalg.norm(d2); d2 /= L
    s2 = np.array([-d2[1], d2[0]])
    px, pz = g.x - a[0], g.z - a[2]
    t = (px * d2[0] + pz * d2[1]) / L
    ds = px * s2[0] + pz * s2[1]
    tt = np.clip(t, 0, 1)
    w = hw * np.sin(np.pi * (0.22 + 0.78 * tt)) ** 0.75
    w = np.maximum(w, 0.75)
    if jag:  # barbs: every third cube along the feather sticks out one more
        w = w + 0.9 * ((np.floor(t * L) % 3) == 0) * (tt > 0.15) * (tt < 0.85)
    yc = a[1] + (b[1] - a[1]) * tt
    dy = g.y - yc
    m = keep_largest((t >= 0) & (t <= 1) & (np.abs(ds) <= w) & (np.abs(dy) <= th / 2.0))
    return m, t, ds, dy, w


def eye_ring(g, m, t, ds, tc, R, cent="cyan", ring="yellow", dot="teal_deep"):
    """a peacock eye on a feather: diamond ring of yellow around a cyan centre with a dark dot"""
    r = np.abs(t - tc) * 1.0 + np.abs(ds)
    return r


def connected_components(f):
    """6-neighbour components of a boolean grid: returns list of sizes (largest first) and the label grid"""
    lab = np.zeros(f.shape, np.int32)
    sizes = []
    left = f.copy()
    cur = 0
    while left.any():
        cur += 1
        idx = np.argwhere(left)[0]
        reg = np.zeros_like(f)
        reg[tuple(idx)] = True
        while True:
            p = np.pad(reg, 1)
            grow = p[:-2, 1:-1, 1:-1] | p[2:, 1:-1, 1:-1] | p[1:-1, :-2, 1:-1] | p[1:-1, 2:, 1:-1] | p[1:-1, 1:-1, :-2] | p[1:-1, 1:-1, 2:] | reg
            grow &= f
            if grow.sum() == reg.sum():
                break
            reg = grow
        lab[reg] = cur
        sizes.append(int(reg.sum()))
        left &= ~reg
    return sizes, lab


def keep_largest(m):
    """the largest 6-connected piece of a mask (computed in its bounding box)"""
    if not m.any():
        return m
    idx = np.argwhere(m); lo = idx.min(0); hi = idx.max(0) + 1
    sub = m[lo[0]:hi[0], lo[1]:hi[1], lo[2]:hi[2]]
    sizes, lab = connected_components(sub)
    best = int(np.argmax(sizes)) + 1
    out = np.zeros_like(m)
    out[lo[0]:hi[0], lo[1]:hi[1], lo[2]:hi[2]] = lab == best
    return out


def check_connected(g):
    sizes, lab = connected_components(g.v > 0)
    if len(sizes) > 1:
        info = []
        for i, s in enumerate(sizes[1:], start=2):
            c = np.argwhere(lab == i)
            parts = sorted({g.parts[p] for p in g.part[lab == i]})
            info.append(f"{s} cubes near {tuple(c.mean(0).round(1))} parts {parts}")
        raise RuntimeError(f"model has {len(sizes)} connected pieces (main {sizes[0]}): " + "; ".join(info))


def build():
    g = kit.Grid(NX, NY, NZ, PAL)
    x, y, z = g.x, g.y, g.z
    dx = x - CX
    u = np.abs(dx)

    # ---------------- body: a big round egg ----------------
    g.begin("body")
    BC = (CX, Y(24.5), 20.5); BR = (14.0, 15.5, 12.8)
    body = g.ellipsoid(BC, BR, 2.2) & (z >= 8)
    breast = g.ellipsoid((CX, Y(13.0), 18.5), (7.6, 5.0, 8.6), 2.2)  # the round breast bulges ahead of the collar bands
    body = body | breast
    g.put(body, "cyan")
    bsurf = g.surface() & body
    tone(g, body, "cyan_lit", "teal", 11, 2, 0.58, 0.10, bias=(z - 20) / 60.0)
    g.paint(bsurf & (z < 11), "teal")
    flank = bsurf & (u > 9) & (sym_noise(g, 2, 23) > 0.35)
    g.paint(flank, "cyan_lit")
    # scale bumps: single raised cubes scattered over the egg, as on the board
    f = g.v > 0
    pf = np.pad(f, 1)
    touch = pf[:-2, 1:-1, 1:-1] | pf[2:, 1:-1, 1:-1] | pf[1:-1, :-2, 1:-1] | pf[1:-1, 2:, 1:-1] | pf[1:-1, 1:-1, :-2]
    bumps = ~f & touch & g.ellipsoid(BC, (BR[0] + 1.0, BR[1] + 1.0, BR[2] + 1.0), 2.2) & (sym_noise(g, 1, 29) > 0.6) & (z > 10)
    g.put(bumps, "cyan")
    g.paint(bumps & (sym_noise(g, 1, 31) > 0.5), "cyan_lit")

    # ---------------- collar arch (neck / chest plates) ----------------
    g.begin("neck")
    outer = (z >= 15) & (((z < 36) & (u <= 14.6)) | ((u / 14.6) ** 2 + (np.maximum(z - 36, 0) / 9.2) ** 2 <= 1) | ((u < 5.5) & (z < 47)))
    hw_hole = 5.0 + np.maximum(0, 28.0 - z) * 0.32
    hole = (u < hw_hole) & ((z < 34) | (((u / 5.0) ** 2 + ((z - 34) / 3.6) ** 2) < 1))
    shoe = outer & ~hole
    infl = g.ellipsoid(BC, (BR[0] + 1.2, BR[1] + 1.2, BR[2] + 1.2), 2.2)
    # the band hugs the breast near the middle (u < 10) and stands at my >= 20 further out and above the body
    front_ok = (y >= Y(20)) | ((u < 10.5) & infl)
    hole = hole & ~((y >= Y(28)) & (z >= 26))  # the hole around the head is a recess with a back wall, not a tunnel
    shoe = outer & ~hole
    collar = shoe & (y < Y(33.5)) & front_ok & (infl | (z >= 30)) & ~body
    g.put(collar, "yellow")
    # how far a cube is from the hole's edge, along x (u - 6.2) or above it
    inner_d = np.where(z < 34, u - hw_hole, np.sqrt(u ** 2 + ((z - 34) * 5.0 / 3.6) ** 2) - 5.0)
    cm = g.part == g.cur
    g.paint(cm & (inner_d < 4.2) & (z >= 19) & (z < 41.5), "white")
    g.paint(cm & (z >= 43.5) & (z < 47.5) & (u < 3.6), "white")
    g.paint(cm & (g.v == g.idx["white"]) & (sym_noise(g, 2, 5) < 0.25), "gray")
    # side faces (cubes exposed to +-x but not to -y): white panel at the front, yellow behind, cyan zigzag
    f = g.v > 0
    p = np.pad(f, 1)
    open_front = ~p[1:-1, :-2, 1:-1]
    open_side = ~p[:-2, 1:-1, 1:-1] | ~p[2:, 1:-1, 1:-1]
    side = cm & open_side & ~open_front & (u > 12)
    g.paint(side, "yellow")
    # a white crescent panel, raised a cube, widest at mid height, with a cyan zigzag cut into it
    half = 1.0 + 2.6 * np.clip(1 - ((z - 28.0) / 13.0) ** 2, 0, 1)
    cres = (np.abs(y - Y(24.5)) < half) & (z >= 16) & (z < 42)
    g.paint(side & (y >= Y(30.5)) & (y < Y(31.5)) & (z >= 18) & (z < 40) & ((z.astype(int) % 3) == 0), "yellow_shade")
    g.paint(side & (y >= Y(21)) & (y < Y(29)) & (z >= 15) & (z < 43), "cyan")
    sh = np.pad(side & cres, 1)
    out_r = sh[:-2, 1:-1, 1:-1] & (x > CX)
    out_l = sh[2:, 1:-1, 1:-1] & (x < CX)
    raised = (out_r | out_l) & ~(g.v > 0)
    g.put(raised, "white")
    g.paint(raised & (np.abs(y - Y(25.5)) < 0.5) & (z >= 22) & (z < 34) & ((z.astype(int) % 4) != 0), "teal")
    g.paint(raised & (sym_noise(g, 2, 9) < 0.15), "gray")
    # back face of the arch above the body: cyan, with a raised yellow W
    open_back = ~p[1:-1, 2:, 1:-1]
    g.paint(cm & open_back, "cyan")
    tone(g, cm & open_back, "cyan_lit", "teal", 17, 2, 0.62, 0.3)
    def bar(p0, p1, r=0.9):
        a_ = np.array(p0, float); b_ = np.array(p1, float); ab = b_ - a_
        t_ = np.clip(((u - a_[0]) * ab[0] + (z - a_[1]) * ab[1]) / (ab @ ab), 0, 1)
        return (u - a_[0] - t_ * ab[0]) ** 2 + (z - a_[1] - t_ * ab[1]) ** 2 <= r * r
    W = bar((12.0, 43.0), (5.0, 36.0)) | bar((5.0, 36.0), (0.0, 41.5)) | bar((12.0, 43.0), (8.0, 47.0)) | bar((3.5, 45.5), (0.0, 41.5))
    yb = int(Y(33.5))
    for i, k in zip(*np.nonzero(W[:, yb, :])):
        if g.v[i, yb - 1, k]:
            g.cubes([(i, yb, k)], "yellow")
    tone(g, cm & (g.v == g.idx["yellow"]), "yellow_lit", "yellow_shade", 13, 2, 0.74, 0.26)
    bodyc = (g.part == g.parts.index("body"))
    f = g.v > 0
    p = np.pad(f, 1)
    fopen = ~p[1:-1, :-2, 1:-1]
    xin = p[:-2, 1:-1, 1:-1] & p[2:, 1:-1, 1:-1]
    g.paint(bodyc & fopen & xin & outer & (u >= 9.0) & (y < Y(20)) & (z >= 15), "yellow")
    # a yellow rim along the bottom of the breast
    g.paint(bodyc & fopen & (u < 8.5) & (np.abs(z - (11.0 + 0.06 * u * u)) < 0.8) & (y < Y(16)), "yellow")

    # ---------------- head ----------------
    g.begin("head")
    HC = (CX, Y(13.0), 33.0)
    head = g.ellipsoid(HC, (4.3, 7.6, 5.4), 4.0) & ~((z >= 37) & (y < Y(7.5)))
    g.put(head, "cyan")
    hm = g.part == g.cur
    tone(g, hm, "cyan_lit", "teal", 21, 2, 0.66, 0.22, bias=(z - 33) / 14.0)
    g.paint(hm & (z >= 37.5), "cyan_lit")
    g.paint(hm & g.surface() & (z < 29.5), "teal")
    # white cheek panel around the eye on each side
    g.paint(hm & g.surface() & (u > 3.5) & ((((y - Y(13.0)) / 4.6) ** 2 + ((z - 31.5) / 3.6) ** 2) <= 1), "white")

    # ---------------- eyes (built on the right side, mirrored) ----------------
    g.begin("eyes")
    EYE = [".WWWWW...",
           "WWKKKWW.K",
           "WKGGGKWK.",
           "WKGKGKW..",
           "WKGGGKW..",
           "WWKKKWW..",
           ".WWWWW..."]
    # right face of the head: screen right = +y, origin at the bottom-left pixel
    xe = int(np.max(np.nonzero(g.v[:, int(Y(13.5)), 32])[0])) + 1
    cells = []
    for r, row in enumerate(EYE):
        for c, ch in enumerate(row):
            if ch == ".":
                continue
            cells.append((xe, int(Y(10.0)) + c, 29 + (len(EYE) - 1 - r), {"W": "white", "K": "outline", "G": "green"}[ch]))
    for i, j, k, col in cells:
        g.cubes([(i, j, k)], col)
        g.cubes([(NX - 1 - i, j, k)], col)
    # one cube deeper behind every eye cube so the module sits in the head
    for i, j, k, col in cells:
        for ii in (i - 1, NX - i):
            if g.v[ii, j, k] == 0:
                g.cubes([(ii, j, k)], "white")

    # ---------------- beak ----------------
    g.begin("beak")
    # (my, half-width, z top, z bottom)
    upper = [(0, 1, 30, 28), (1, 1, 31, 28), (2, 2, 32, 29), (3, 2, 32, 30), (4, 2, 33, 30), (5, 3, 33, 30), (6, 3, 33, 30), (7, 3, 33, 30), (8, 3, 33, 30), (9, 3, 33, 30)]
    for my, hw, zt, zb in upper:
        j = int(Y(my))
        for i in range(int(CX) - hw, int(CX) + hw):
            for k in range(zb, zt + 1):
                g.cubes([(i, j, k)], "yellow_lit" if k == zt else ("yellow_shade" if k == zb else "yellow"))
    for my in range(3, 10):  # lower bill, under and behind the hook
        j = int(Y(my))
        for i in range(int(CX) - 2, int(CX) + 2):
            g.cubes([(i, j, 28)], "yellow_shade")
            g.cubes([(i, j, 29)], "yellow")
    for my in range(5, 10):  # the mouth line along each side
        g.cubes([(int(CX) - 3, int(Y(my)), 29), (int(CX) + 2, int(Y(my)), 29)], "outline")

    # ---------------- crest: stepped yellow spike over the arch, white cap at its foot ----------------
    g.begin("crest")
    steps = [(45, 4, 26, 34), (46, 4, 26, 34), (47, 4, 27, 35), (48, 4, 28, 35), (49, 4, 28, 35), (50, 4, 29, 35), (51, 3, 29, 35),
             (52, 3, 29, 35), (53, 3, 30, 35), (54, 2, 30, 34), (55, 2, 30, 34), (56, 1, 31, 34), (57, 1, 31, 33)]
    for k, hw, y0, y1 in steps:
        for i in range(int(CX) - hw, int(CX) + hw):
            for j in range(int(Y(y0)), int(Y(y1))):
                e = abs(i + 0.5 - CX)
                g.cubes([(i, j, k)], "yellow_lit" if e < 1 else ("yellow_shade" if e > hw - 1 and hw > 1 else "yellow"))
    cap = g.ellipsoid((CX, Y(19.0), 45.5), (3.6, 2.2, 2.6), 2.2) & ~g.filled()
    g.put(cap, "white")
    g.paint((g.part == g.cur) & (g.v == g.idx["white"]) & (z < 44), "gray")

    # ---------------- antennae ----------------
    g.begin("antR")
    a = (CX + 1.6, Y(21.0), 37.0); b = (CX + 3.0, Y(20.0), 46.0)
    g.put(g.capsule(a, b, 0.75) & ~g.filled(), "yellow")
    bc = (int(b[0]) + 0.5, int(b[1]) + 0.5, int(b[2]) + 2.5)
    orb = g.box((bc[0] - 1.5, bc[1] - 1.5, bc[2] - 1.5), (bc[0] + 1.5, bc[1] + 1.5, bc[2] + 1.5))
    g.put(orb, "cyan")
    g.paint(orb & (z > bc[2] + 0.6), "cyan_lit")
    g.paint(orb & (z < bc[2] - 0.6), "teal")
    mirror_part(g, "antR", "antL")

    # ---------------- feathers ----------------
    def build_feather(root, tip, hw, colour="cyan", tipcol=None, ringpos=0.55, ringR=2.4, rim=False, th=2.2, plane=(0, 1, 0), yfrom=0.8, rimw=1.0):
        m, t, ds, dn, w = feather(g, root, tip, hw, th, plane=plane)
        m &= ~g.filled()
        g.put(m, colour)
        tone(g, m, "cyan_lit" if colour != "cyan_lit" else "cyan", "teal", int(abs(root[2] * 7 + tip[0])), 2, 0.72, 0.14)
        if rim:
            g.paint(m & (np.abs(ds) > w - rimw) & (t > 0.2), "yellow")
        # peacock eye: a yellow diamond ring with a cyan centre and a dark dot
        L = np.linalg.norm(np.array(tip) - np.array(root))
        r = np.abs((t - ringpos) * L) + np.abs(ds)
        g.paint(m & (r <= ringR) & (r > ringR - 1.5), "yellow")
        g.paint(m & (r <= ringR - 1.5), "cyan_lit")
        g.paint(m & (r < 0.8), "teal_deep")
        if tipcol:
            g.paint(m & (t > yfrom), tipcol)
            g.paint(m & (t > yfrom) & (np.abs(ds) < 0.6), "yellow_lit")
            if yfrom < 0.7:  # a cyan diamond eye inside the yellow tip, as on the board
                r2 = np.abs((t - (yfrom + 1) / 2) * L) + np.abs(ds)
                g.paint(m & (r2 <= 2.2) & (r2 > 1.0), "cyan")
                g.paint(m & (r2 <= 1.0), "teal_deep")
        return m

    def side_feathers(sgn):
        Fx = lambda d_: CX + sgn * d_
        # upper feathers flanking the crest
        build_feather((Fx(8.5), Y(32), 38), (Fx(12.0), Y(39), 56.5), 4.4, ringpos=0.58, ringR=2.8, rim=True, rimw=1.2)
        pl = None
        # wing base: a rounded cyan pad behind the feathers so the cluster reads as one dense mass
        pad = (((g.x - Fx(17.0)) / 6.5) ** 2 + ((z - 26.0) / 10.0) ** 2 <= 1) & (y >= Y(35)) & (y < Y(37.5)) & ~g.filled()
        g.put(pad, "cyan")
        tone(g, pad, "cyan_lit", "teal", 61, 2, 0.6, 0.35)
        # W1 up-out
        build_feather((Fx(12), Y(32), 30.0), (Fx(22.5), Y(45), 37.5), 5.2, ringpos=0.55, ringR=3.4, rim=True, th=4.0, plane=pl, rimw=1.5)
        # W2 out, yellow tip
        build_feather((Fx(12), Y(33.5), 25), (Fx(25.8), Y(48), 24.5), 4.6, tipcol="yellow", ringpos=0.3, ringR=2.6, th=4.0, plane=pl, yfrom=0.5)
        # W3 down-out, yellow tip
        build_feather((Fx(12), Y(32.5), 20.5), (Fx(22.0), Y(42), 13.5), 4.6, tipcol="yellow", ringpos=0.4, ringR=2.8, rim=True, th=4.0, plane=pl, yfrom=0.65, rimw=1.5)
        # skirt
        m = build_feather((Fx(10), Y(34), 16), (Fx(14.5), Y(39), 8.5), 2.2, ringpos=0.5, ringR=0.0)
        g.paint(m, "teal")

    g.begin("wingR")
    side_feathers(1)
    # medallions where the wing meets the collar: short white drums along x with a yellow core
    # medallions on the arch's outer edge: white buttons with a yellow core on the front face and on the outer face
    for zc in (30.5, 19.5):
        mc = (CX + 16.4, Y(26.0), zc)
        btn = g.ellipsoid(mc, (2.2, 3.0, 3.0), 2.6)
        g.put(btn, "white")
        bm = btn & g.surface()
        g.paint(bm & (sym_noise(g, 2, 3) < 0.2), "gray")
        fr = np.sqrt((x - mc[0]) ** 2 + (z - zc) ** 2)
        so = np.sqrt((y - mc[1]) ** 2 + (z - zc) ** 2)
        g.paint(btn & (y < mc[1] - 1.0) & (fr < 1.0), "yellow")
        g.paint(btn & (x > mc[0] + 1.0) & (so < 1.2), "yellow")
        g.put((y >= mc[1] - 4.0) & (y < mc[1] - 3.0) & (fr < 0.8), "yellow")
        g.put((x >= mc[0] + 2.6) & (x < mc[0] + 3.6) & (so < 0.8), "yellow")
    mirror_part(g, "wingR", "wingL")

    # ---------------- tail: the plate behind the body and its three medallions ----------------
    g.begin("tail")
    for ang in np.linspace(-80, 80, 7):
        a_ = np.radians(ang)
        m, t, ds, dn, w = feather(g, (CX, Y(39.5), 16.0), (CX + 14.0 * np.sin(a_), Y(41.0), 16.0 + 14.0 * np.cos(a_)), 3.4, 2.2)
        g.put(m & ~g.filled(), "cyan")
    tone(g, g.part == g.cur, "cyan_lit", "teal", 77, 2, 0.6, 0.35)
    # yellow spokes under the medallions
    for sx in (-1, 1):
        sp = (np.abs((dx - sx * 4.5) + sx * 0.5 * (z - 18)) < 1.0) & (z >= 14) & (z < 22) & (y >= Y(41)) & (y < Y(42))
        g.paint(sp, "yellow")
    for (mx, mz) in ((-9.0, 25.0), (0.0, 27.5), (9.0, 25.0)):
        rr = np.sqrt((dx - mx) ** 2 + (z - mz) ** 2)
        ang = np.arctan2(z - mz, dx - mx)
        gear = (rr <= 4.6) & (rr > 3.4) & (np.cos(ang * 8) > -0.2) & (y >= Y(41.5)) & (y < Y(43))
        g.put(gear, "yellow")
        disc = (rr <= 3.6) & (y >= Y(41.5)) & (y < Y(44))
        g.put(disc, "white")
        g.paint(disc & (rr > 3.0) & (y >= Y(43)), "gray")
        core = (rr <= 1.9) & (y >= Y(41.5)) & (y < Y(45))
        g.put(core, "yellow")
        g.paint(core & (rr <= 0.8), "yellow_lit")

    # ---------------- legs (right built, left mirrored) ----------------
    g.begin("legR")
    L0 = int(CX + 2)  # x 32..34
    for i in range(L0 - 1, L0 + 4):  # thigh, teal feathered
        for j in range(int(Y(23)), int(Y(29))):
            for k in range(8, 13):
                if g.v[i, j, k] == 0:
                    g.cubes([(i, j, k)], "teal" if (i + j + k) % 3 else "cyan")
    for i in range(L0, L0 + 3):
        for j in range(int(Y(24)), int(Y(27))):
            for k in range(4, 8):
                g.cubes([(i, j, k)], "yellow_shade" if (i == L0 and j == int(Y(24))) else "yellow")
            g.cubes([(i, j, 6)], "cyan")
    for i in range(L0 - 1, L0 + 4):  # ankle cuff
        for j in range(int(Y(23)), int(Y(28))):
            g.cubes([(i, j, 3)], "yellow")
    for i in range(L0 - 1, L0 + 4):
        for j in range(int(Y(22)), int(Y(28))):
            g.cubes([(i, j, 2)], "cyan" if (i + j) % 2 else "teal")
    for i in range(L0 - 1, L0 + 4):  # the foot pad, then three toes forward with cyan claws
        for j in range(int(Y(21)), int(Y(26))):
            g.cubes([(i, j, 0)], "yellow_shade")
            g.cubes([(i, j, 1)], "yellow" if (i + j) % 3 else "cyan")
    for i, reach in ((L0 - 1, 19), (L0 + 1, 18), (L0 + 3, 19)):
        for di in (0,):
            for j in range(int(Y(reach)), int(Y(21))):
                g.cubes([(i + di, j, 0)], "yellow_shade")
                g.cubes([(i + di, j, 1)], "yellow")
            g.cubes([(i + di, int(Y(reach)) - 1, 0)], "cyan")
            g.cubes([(i + di, int(Y(reach)) - 1, 1)], "teal")
    for j in range(int(Y(26)), int(Y(31))):  # back toe
        g.cubes([(L0 + 1, j, 0)], "yellow")
        g.cubes([(L0 + 1, j, 1)], "yellow_shade")
    mirror_part(g, "legR", "legL")

    # ---------------- body pattern: breast chevrons, flank wing stripes, white diamonds ----------------
    g.begin("body")
    fr = g.surface() & (g.part == g.parts.index("body"))
    for z0 in (14.5, 18.5, 22.5):
        chev = (np.abs(z - (z0 + 0.55 * u)) < 0.5) & (u < 6.0) & (u > 0.5)
        g.paint(fr & chev & (y < Y(20)), "teal")
    shell = g.ellipsoid(BC, (BR[0] + 1.0, BR[1] + 1.0, BR[2] + 1.0), 2.2) & ~g.filled()
    # a curved yellow stripe on each lower flank, front-low, raised a cube
    my_ = y - YO
    arc = np.abs(np.sqrt(((my_ - 22.0) / 1.0) ** 2 + ((z - 24.0) / 1.0) ** 2) - 10.5) < 1.0
    stripe = shell & arc & (my_ < 24) & (z < 22) & (z > 11) & (u > 6.5)
    g.put(stripe, "yellow")
    g.paint(stripe & (z < 15), "yellow_shade")
    dia = (((np.abs(my_ - 25) + np.abs(z - 15)) % 3) < 1.0) & (my_ > 20) & (my_ < 30) & (z > 12) & (z < 18) & (u > 11)
    g.paint(g.surface() & (g.part == g.parts.index("body")) & dia, "white")

    check_connected(g)
    return g


if __name__ == "__main__":
    print(build().stats())
