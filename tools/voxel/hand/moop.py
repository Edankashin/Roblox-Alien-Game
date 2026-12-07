"""Moop, built by hand (board: media/alien-production-v4/aliens/Moop/candidate_board.png).
Measured on the board's front and right figures: the body is 16 blocks wide, 14 deep and 11 tall on feet 2 blocks tall, with a
2-block stem and leaves 4 blocks above it; the eyes, nose and flowers are drawn at half a block. So the grid is half-blocks
("fine" cubes): every body block is 2x2x2 fine cubes with its own tone, and the details are single fine cubes."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else "tools/voxel/hand")
import numpy as np
import kit

def _hex(rgb):
    return "#%02X%02X%02X" % tuple(int(max(0, min(255, round(c)))) for c in rgb)

def _tones(name, hexc, pal, n=3, spread=0.04):
    r, g, b = (int(hexc[i:i + 2], 16) for i in (1, 3, 5))
    for t in range(n):
        k = 1 + spread * (t - (n - 1) / 2)
        pal[f"{name}{t}"] = _hex((r * k, g * k, b * k))

PAL = {
    "foot": "#2F7D12", "foot_d": "#266A0E", "stem": "#5FA818", "stem_d": "#4C8E14",
    "leaf_top": "#B4E21C", "leaf_rib": "#D2F03C", "leaf_side": "#8CCB18", "leaf_under": "#6FB014",
    "white": "#FFFFFF", "white_s": "#EADFD9", "yellow": "#FFD21E", "orange": "#FF9E1A",
    "pink": "#FFB8CC", "pink_s": "#EE8FAE", "brown": "#C48A50",
    "eye": "#22105E", "eye_lit": "#3A2488", "glint": "#FFFFFF", "frame": "#FFFDF8", "frame_s": "#E9DED4",
}
for _n, _h in (("g0", "#2A780C"), ("g1", "#429A10"), ("g2", "#5CB410"), ("g3", "#8ACB10"), ("g4", "#B6DE12")):
    _tones(_n, _h, PAL)
GLOW = ()
HERO_DIR = (0.62, -1, 0.22)
OX, OY, OZ = 6, 6, 4
NX, NY, NZ = 44, 44, 48
BW, BD, BH = 16, 14, 10          # body, in blocks
ROW_W = [10, 14, 16, 16, 16, 16, 14, 14, 10, 6]   # block width of each body row, bottom to top (board front figure)
ROW_D = [8, 12, 14, 14, 14, 14, 12, 12, 10, 6]     # and depth (board right figure)
ZBODY = 4                        # fine z of the body's underside above the feet


def mir(i):  # fine x mirrored about the body's middle
    return 31 - i


def build():
    g = kit.Grid(NX, NY, NZ, PAL)
    g.line_every = 2
    rng = np.random.default_rng(11)

    def setc(cells, col):
        for (i, j, k) in cells:
            g.cubes([(i + OX, j + OY, k + OZ)], col)

    def filled(i, j, k):
        return g.v[i + OX, j + OY, k + OZ] > 0

    # --- feet: four dark blocks under the body ---
    for nm, x0, y0 in (("footFL", 8, 5), ("footFR", 20, 5), ("footBL", 8, 19), ("footBR", 20, 19)):
        g.begin(nm)
        setc([(x0 + a, y0 + b, c) for a in range(4) for b in range(5) for c in range(ZBODY + 1)], "foot")
        setc([(x0 + a, y0 + b, 0) for a in range(4) for b in range(5)], "foot_d")

    # --- body: blocks, row by row, a squarish rounded section ---
    g.begin("body")
    C = np.zeros((BW, BD, BH), bool)
    for k in range(BH):
        a, b = ROW_W[k] / 2.0, ROW_D[k] / 2.0
        for i in range(BW):
            for j in range(BD):
                u, v = (i + 0.5 - BW / 2) / a, (j + 0.5 - BD / 2) / b
                C[i, j, k] = abs(u) ** 3.2 + abs(v) ** 3.2 <= 1.0
    # tone per block: darker low, brighter high and where the top is open, in loose patches
    R = rng.random((BW, BD, BH))
    Rs = R.copy()
    for ax in range(3):
        Rs = (Rs + np.roll(Rs, 1, ax) + np.roll(Rs, -1, ax)) / 3.0
    Rs = (Rs - Rs.min()) / (Rs.max() - Rs.min())
    tone = np.zeros((BW, BD, BH), int)
    for i, j, k in zip(*np.nonzero(C)):
        open_top = k == BH - 1 or not C[i, j, k + 1]
        s = 0.55 * Rs[i, j, k] + 0.45 * (k / (BH - 1)) + (0.04 if open_top else 0) + 0.10 * (R[i, j, k] - 0.5)
        t = 0 if (k == 0 or s < 0.30) else 1 if s < 0.50 else 2 if s < 0.64 else 3 if s < 0.80 else 4
        if k <= 1:
            t = min(t, 1)
        tone[i, j, k] = t
    def block(i, j, k, t, jit=None):
        col = f"g{t}{rng.integers(0, 3) if jit is None else jit}"
        setc([(2 * i + a, 2 * j + b, ZBODY + 2 * k + c) for a in range(2) for b in range(2) for c in range(2)], col)
    for i, j, k in zip(*np.nonzero(C)):
        block(i, j, k, tone[i, j, k])
    # relief: a slab one fine cube thick over some open block faces, one tone brighter (the lumpy moss)
    dirs = ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1))
    for i, j, k in zip(*np.nonzero(C)):
        for d in dirs:
            q = (i + d[0], j + d[1], k + d[2])
            inside = all(0 <= q[a] < (BW, BD, BH)[a] for a in range(3))
            if inside and C[q]:
                continue
            face_zone = d == (0, -1, 0) and 1 <= k <= 4 and 3 <= i <= 12   # the face stays flat
            if face_zone or k == 0 or rng.random() > (0.30 if d[2] else 0.20):
                continue
            t = min(4, tone[i, j, k] + 1)
            if d[2] and t == 4 and rng.random() < 0.6:
                t = 3
            col = f"g{t}{rng.integers(0, 3)}"
            cells = []
            for a in range(2):
                for b in range(2):
                    base = [2 * i, 2 * j, ZBODY + 2 * k]
                    ax = [n for n in range(3) if d[n]][0]
                    o = [n for n in range(3) if n != ax]
                    base[o[0]] += a; base[o[1]] += b
                    base[ax] += 2 if d[ax] > 0 else -1
                    cells.append(tuple(base))
            cells = [c for c in cells if not filled(*c)]
            setc(cells, col)
    # brow: a shelf one fine cube proud across the front above the eyes
    for i in range(3, 13):
        k = 5
        j0 = next(j for j in range(BD) if C[i, j, k])
        col = f"g{min(4, tone[i, j0, k] + 1)}{rng.integers(0, 3)}"
        setc([(2 * i + a, 2 * j0 - 1, ZBODY + 2 * k + c) for a in range(2) for c in range(2) if not filled(2 * i + a, 2 * j0 - 1, ZBODY + 2 * k + c)], col)

    def front(i, k):  # fine y of the first filled cube from the front at fine (i, k), body-relative
        f = g.front_y(i + OX, k + OZ)
        return None if f is None else f - OY

    # --- eyes: a 7x8 white frame with rounded corners, a dark purple pupil set one back, a white glint ---
    EYE = [".WWWWW.",
           "WPPPPPW",
           "WPGPPPW",
           "WPPPPPW",
           "WPPPPPW",
           "WPPPLPW",
           "WPPPPPW",
           ".WWWWW."]
    ez = 7  # fine z of the eye's bottom row
    yf = min(front(i, ez + r) for i in range(7, 14) for r in range(8))
    for side, nm in ((-1, "eyeL"), (1, "eyeR")):
        g.begin("body")
        for c in range(7):
            for r in range(8):
                i = 7 + c if side < 0 else mir(7 + c)
                f = front(i, ez + r)
                setc([(i, j, ez + r) for j in range(yf, f)], "g10")
        g.begin(nm)
        for r, row in enumerate(EYE):
            for c, ch in enumerate(row):
                if ch == ".":
                    continue
                i = 7 + c if side < 0 else mir(7 + (6 - c))   # the glint stays upper-left on both eyes
                k = ez + 7 - r
                if ch == "W":
                    setc([(i, yf - 1, k), (i, yf - 2, k)], "frame" if r < 6 else "frame_s")
                else:
                    setc([(i, yf - 1, k)], {"P": "eye", "G": "glint", "L": "eye_lit"}[ch])
    # --- nose: a small brown block between the eyes, low ---
    g.begin("nose")
    for i in (15, 16):
        f = front(i, 7)
        setc([(i, f - 1, 7)], "brown")

    # --- stem and the two leaves ---
    g.begin("stem")
    top = ZBODY + 2 * BH
    setc([(i, j, k) for i in (15, 16) for j in (13, 14) for k in range(top - 1, top + 5)], "stem")
    setc([(i, 14, k) for i in (15, 16) for k in range(top - 1, top + 5)], "stem_d")

    def leaf(name, cx, cy, rx, ry, zfun, bridge):
        g.begin(name)
        cells = {}
        for i in range(0, 34):
            for j in range(0, 30):
                bi, bj = 2 * (i // 2) + 1.0, 2 * (j // 2) + 1.0      # block centres: the outline steps in blocks
                if ((bi - cx) / rx) ** 2 + ((bj - cy) / ry) ** 2 <= 1.0:
                    cells[(i, j)] = zfun(bi, bj)
        for (i, j) in bridge:
            cells[(i, j)] = top + 3
        for (i, j), z in cells.items():
            rib = abs((j - cy) * rx - (i - cx) * ry * 0.0) < 0 # placeholder, replaced below
            setc([(i, j, z + 3)], "leaf_top")
            setc([(i, j, z + 2)], "leaf_top")
            setc([(i, j, z + 1)], "leaf_side")
            setc([(i, j, z)], "leaf_under")
        return cells

    big = leaf("leafBig", 24.0, 18.0, 6.6, 7.6,
               lambda x, y: top + 3 + 2 * int((0.50 * (x - 17) + 0.30 * (y - 11)) // 2),
               [(i, j) for i in (16, 17, 18) for j in (13, 14, 15)])
    small = leaf("leafSmall", 11.5, 13.0, 4.6, 4.2,
                 lambda x, y: top + 3 + 2 * int(max(0.0, 0.40 * (15 - x) + 0.20 * (y - 10)) // 2),
                 [(14, 13), (14, 14)])
    # midribs and lit edges: a brighter line from the stem to the tip, darker open sides
    for cells, (x0, y0, x1, y1), part in ((big, (17, 14, 30, 24), "leafBig"), (small, (15, 13, 7, 13), "leafSmall")):
        g.begin(part)
        for (i, j), z in cells.items():
            # distance from the stem-to-tip line, in fine cubes
            dx, dy = x1 - x0, y1 - y0
            d = abs((i - x0) * dy - (j - y0) * dx) / (dx * dx + dy * dy) ** 0.5
            if d < 1.0:
                g.v[i + OX, j + OY, z + 3 + OZ] = g.idx["leaf_rib"]
            # a riser (the next cell toward the front or the stem is lower): its lower cube shows as the leaf's side
            for (a, b) in ((i, j - 1), (i - 1, j), (i + 1, j), (i, j + 1)):
                if (a, b) not in cells or cells[(a, b)] < z:
                    g.v[i + OX, j + OY, z + 2 + OZ] = g.idx["leaf_side"]

    # --- flowers: seven fine cubes across, petals one cube proud of the moss, the middle two ---
    FL = ["..WWW..",
          "..WWW..",
          "WWsWsWW",
          "WWWYWWW",
          "WWsWsWW",
          "..sss..",
          "..sss.."]
    def flower(name, axis, sign, ca, cb, pet, shade, mid):
        """axis: the normal's axis (0 x, 1 y); sign: -1 toward lower coordinates. (ca, cb): the middle on the other axis and z."""
        g.begin(name)
        hits = {}
        for r, row in enumerate(FL):
            for c, ch in enumerate(row):
                if ch == ".":
                    continue
                a, k = ca - 3 + c, cb + 3 - r
                line = [(a, t, k) if axis == 1 else (t, a, k) for t in (range(-4, 34) if sign < 0 else range(35, -5, -1))]
                hit = next((p for p in line if 0 <= p[0] + OX < NX and 0 <= p[1] + OY < NY and filled(*p)), None)
                if hit is not None:
                    hits[(r, c, ch)] = hit
        if not hits:
            return
        for r in range(len(FL)):                     # each flower row lies flat at that row's outermost moss, so the flower leans with the body
            row = {k: h for k, h in hits.items() if k[0] == r}
            if not row:
                continue
            ds = [h[axis] for h in row.values()]
            plane = (min(ds) if sign < 0 else max(ds)) + 2 * sign
            for (_, c, ch), hit in row.items():
                p = list(hit)
                col = {"W": pet, "s": shade, "Y": mid}[ch]
                t, n = plane, 0
                while (t - hit[axis]) * sign > 0 and n < 4:
                    p[axis] = t
                    if not filled(*p):
                        setc([tuple(p)], col if n == 0 else shade)
                    t -= sign; n += 1
                if ch == "Y":
                    p[axis] = plane + sign
                    setc([tuple(p)], mid)
    flower("flowerFront", 1, -1, 16, 19, "white", "white_s", "yellow")
    flower("flowerFrontL", 1, -1, 4, 18, "pink", "pink_s", "orange")
    flower("flowerFrontR", 1, -1, 27, 18, "pink", "pink_s", "orange")
    flower("flowerSideL", 0, -1, 15, 18, "pink", "pink_s", "yellow")
    flower("flowerSideR", 0, 1, 15, 18, "pink", "pink_s", "yellow")
    flower("flowerBack", 1, 1, 22, 18, "yellow", "orange", "orange")
    flower("flowerBackL", 1, 1, 6, 18, "white", "white_s", "yellow")
    return g


if __name__ == "__main__":
    print(build().stats())
