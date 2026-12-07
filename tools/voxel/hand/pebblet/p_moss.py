"""moss: the green cap (rows 10..12), row 9 patches and the drips, painted from the board's own colour maps.
MAPS holds the green cells (K L N P R, from measure.py Pebblet 31, rows 9..21) per view; a cube of the body's outer shell is moss
when a view in which it is the outermost cube of its line of sight shows green at that cell; the colour comes from the view
that faces it most squarely (front col = x, right col = y, back col = 26 - x, left col = 26 - y). Eye iris cells on the
front and right maps are cut out (they belong to the eye part)."""
from .shared import *
PAL = {"moss_K": "#9ED20E", "moss_L": "#9ED20E", "moss_N": "#9ED20E", "moss_P": "#8CC00C", "moss_R": "#B8E820"}
NAME = {c: "moss_" + c for c in "KLNPR"}
MAPS = {
    "front": {
        9: ".....L.....NKK......N......",
        10: "....KNKNNLLRKKKN...NKKL....",
        11: "...NPLRLRRLLN.........N....",
        12: "..N.KLLPKKN................",
        13: "....NLN....................",
        14: "....LPP....................",
        15: "....K.............P.P......",
        16: "..KNK.............P..P.....",
        17: "NNN...............L..K.....",
        18: "KKP................RL......",
        19: "KP.........................",
        20: "P..........................",
        21: "N..........................",
    },
    "right": {
        9: ".....LL...................",
        10: "....NNKKLLKKKKLLLKKNKN....",
        11: "....N..NRRRRRRLKRRRKKKL...",
        12: "........NRRRLNNPPLNNPKLR..",
        13: ".........KKKP....N....NL..",
        14: "..........KR...........PL.",
        15: "..P.......PR...........PK.",
        16: "..........PL.............K",
        17: ".KK......LKK.............N",
        18: "..........P..............P",
        19: "..........................",
        20: "..........................",
        21: "..........................",
    },
    "back": {
        9: ".....NNN..KK.....N.NNK.....",
        10: "....KLNLRRLLKKKKKLRRKKK....",
        11: "....KKPLLNPLRRRLNNLRPNPL...",
        12: "....N..NN..PPRPPP..K..PN...",
        13: "...NN.......PR.........PN..",
        14: ".............L...........L.",
        15: "..N......................K.",
        16: ".........................N.",
        17: ".........................KK",
        18: "L........................KK",
        19: "N........................NK",
        20: "P.........................N",
        21: "P.........................N",
    },
    "left": {
        9: "....................KK.....",
        10: ".....KPNKLLKKPNNNNKKLNK....",
        11: "....LNKRRKKLRRRRRRRKRLN....",
        12: "...LNPNLLP.LLPLRRRKPLL.....",
        13: "..KLP........PLLLK.........",
        14: "..P...........PKRP.........",
        15: ".KP.............RN.........",
        16: ".NK.............L..........",
        17: ".P.........LLLLLP..........",
        18: "...........NLKP.P..........",
        19: "N...........LL.............",
        20: "P..........................",
        21: "...........................",
    },
}


# explicit drips hanging from the cap: (column, length), starting at row 13; patches: (col0, col1, row0, row1)
DRIPS = {
    "back": [(6, 2), (8, 3), (11, 2), (13, 4), (16, 2), (18, 3), (21, 2)],
    "right": [(6, 2), (9, 3), (12, 4), (15, 2), (18, 3), (21, 3)],
    "left": [(5, 3), (8, 2), (11, 3), (14, 4), (17, 2), (20, 3)],
    "front": [(7, 2), (9, 3), (12, 2)],
}
PATCH = {"back": [(2, 3, 13, 15), (23, 24, 13, 15)], "left": [(1, 3, 14, 15)], "front": [(1, 3, 13, 17)]}
for _v, _ds in DRIPS.items():
    for _c, _n in _ds:
        PATCH.setdefault(_v, []).append((_c, _c + 1, 13, 12 + _n))
for _v, _c0, _c1 in (("back", 5, 22), ("right", 4, 22), ("left", 4, 22)):
    PATCH[_v].append((_c0, _c1, 11, 12))  # continuous cap band
# the old cross-shaped blob on the left face goes (replaced by the drips)
MAPS["left"] = {r: (row[:9] + "." * 9 + row[18:] if 17 <= r <= 19 else row) for r, row in MAPS["left"].items()}


def cell(view, r, c):
    for c0, c1, r0, r1 in PATCH.get(view, ()):
        if c0 <= c <= c1 and r0 <= r <= r1:
            return "L"
    row = MAPS[view].get(r)
    if row is None or c < 0 or c >= len(row):
        return None
    ch = row[c]
    if ch == ".":
        return None
    if r >= 13 and ((view == "front" and c > 6) or (view == "right" and c <= 3)):
        return None  # eye iris
    return ch


def build(g):
    g.begin("moss")
    body = (g.part == g.parts.index("body")) & (g.v > 0)
    nx, ny, nz = body.shape
    # outermost body cube along each line of sight
    vis = {}
    anyx = body.any(axis=0)  # (ny, nz)
    anyy = body.any(axis=1)  # (nx, nz)
    first_y = np.where(body.any(axis=1), body.argmax(axis=1), -1)  # (nx, nz) min y
    last_y = np.where(body.any(axis=1), ny - 1 - body[:, ::-1, :].argmax(axis=1), -1)
    first_x = np.where(body.any(axis=0), body.argmax(axis=0), -1)  # (ny, nz) min x
    last_x = np.where(body.any(axis=0), nx - 1 - body[::-1, :, :].argmax(axis=0), -1)
    cx = OX + 13.0
    cy = OY + 12.5
    for r in range(9, 22):
        k = K(r)
        for i in range(nx):
            for j in range(ny):
                if not body[i, j, k]:
                    continue
                x, y = i - OX, j - OY
                dx, dy = i + 0.5 - cx - 0.5, j + 0.5 - cy - 0.5
                views = []  # (view, col, is_visible)
                views.append(("front", x, first_y[i, k] == j))
                views.append(("back", 26 - x, last_y[i, k] == j))
                views.append(("right", y, last_x[j, k] == i))
                views.append(("left", 26 - y, first_x[j, k] == i))
                # facing view first
                if abs(dx) * 0.8 > abs(dy):
                    pref = "right" if dx > 0 else "left"
                else:
                    pref = "back" if dy > 0 else "front"
                best = None
                for v, c, ok in views:
                    if not ok:
                        continue
                    ch = cell(v, r, c)
                    if ch and (best is None or v == pref):
                        best = ch
                if best is None and 10 <= r <= 12:
                    # the cap is continuous: dark filler where the quantised map lost a shaded cell, except the lilac
                    # front-right face
                    front_lilac = y < 8 and x >= {10: 16, 11: 13, 12: 11}[r] and (r != 10 or x <= 18)
                    if not front_lilac:
                        best = "K"
                if best:
                    g.cubes([(i, j, k)], NAME[best])
                    # proud layer: one more cube outward on the cap's lowest row and on drips (rows 12..), when free
                    if r >= 12 or (r == 11 and best in "RL"):
                        di, dj = {"front": (0, -1), "back": (0, 1), "right": (1, 0), "left": (-1, 0)}[pref]
                        a, b = i + di, j + dj
                        if 0 <= a < nx and 0 <= b < ny and g.v[a, b, k] == 0 and cell(pref, r, {"front": x, "back": 26 - x, "right": y, "left": 26 - y}[pref]):
                            g.cubes([(a, b, k)], NAME[best])
