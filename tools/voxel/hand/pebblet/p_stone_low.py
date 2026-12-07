from .shared import *

# tones from the board: T top highlight, L light, M mid face, N lower face, D underside band
TONES = {"T": "#D8D0EA", "L": "#C4BBDC", "M": "#A89FC4", "N": "#8C84A8", "D": "#7C7494"}
PAL = {f"stone_low_{k}": v for k, v in TONES.items()}

# board tone classes per view and row: (first column, letters), '.' = not this part (beige, moss, nothing); measured
# from gen_<view>.png at 44 blocks (brightness bands of the block median)
T = {
    "front": {
        10: (18, "DNMMLTTTTT....."), 11: (18, ".NMMMMMMMMM...."), 12: (18, ".DNNNMMMMMM...."),
        13: (18, "..DDDDDDDD....."), 14: (18, ".....DDDD......"), 15: (18, "....LTTTTT....."),
        16: (18, "..LLLLTTTTTTLM."),
    },
    "right": {
        10: (5, ".......TTNDDDDDDDD.."), 11: (5, "......MMMMLLLLLL...."), 12: (5, ".....NNMMMNNNMNMN..."),
        13: (5, "......DDDDDNNNNNN..."), 15: (5, "...M................"), 16: (5, ".MMM................"),
    },
    "back": {
        10: (8, "...TT.DDDDDDDDDDD....."), 11: (8, "...MMMMLMMLLMMLLMMLL.."),
        12: (8, ".NMMNMMMNMLMMMMMMNMM.."), 13: (8, "..........NNND........"),
    },
    "left": {
        10: (11, "..DDDDDDDDDDD...."), 11: (11, "...MMLLL........."), 12: (11, "...NMMML........."),
        13: (11, "...NNMMMD........"), 14: (11, "........D........"),
    },
}
# per row: (x0, x1, y0, y1) front columns / right columns of the main lozenge, and the extension behind
MAIN = {10: (20, 28, 12, 21), 11: (19, 29, 11, 22), 12: (19, 29, 11, 22), 13: (21, 27, 8, 21), 14: (22, 27, 8, 19)}
BACK = {10: (15, 28, 18, 24), 11: (13, 29, 16, 25), 12: (13, 29, 16, 25), 13: (14, 28, 17, 24)}
# pale slab sitting on the moss at the front right: rows 15, 16 (x0, x1, y0, y1)
SLAB = {15: (22, 27, 6, 12), 16: (20, 31, 6, 12)}
FOOT = {15: (32, 33, 6, 8), 16: (30, 33, 6, 8)}


def build(g):
    g.begin("stone_low")
    n = g.n
    for r, (x0, x1, y0, y1) in MAIN.items():
        row_fill(g, r, x0, x1, y0, y1, lambda i, j, k, r: "stone_low_M", p=3.2 if r < 13 else 7.0)
    for r, (x0, x1, y0, y1) in BACK.items():
        row_fill(g, r, x0, x1, y0, y1, lambda i, j, k, r: "stone_low_M", p=3.2)
    for r, (x0, x1, y0, y1) in SLAB.items():
        row_fill(g, r, x0, x1, y0, y1, lambda i, j, k, r: "stone_low_L", p=5.0)
    for r, (x0, x1, y0, y1) in FOOT.items():
        row_fill(g, r, x0, x1, y0, y1, lambda i, j, k, r: "stone_low_L", p=8.0)
    own = g.part == g.cur
    # default tones: top face light, band below dark, grain from noise
    for r in range(10, 17):
        k = K(r)
        for i, j in zip(*np.nonzero(own[:, :, k])):
            t = {10: "L", 11: "M", 12: "M", 13: "N", 14: "D", 15: "L", 16: "L"}[r]
            if noise(i, j, k, 7) > 0.8:
                t = {"L": "T", "M": "L", "N": "D"}.get(t, t)
            g.cubes([(i, j, k)], "stone_low_" + t)
    # topmost cubes of each column get the highlight
    for i, j in zip(*np.nonzero(own.any(2))):
        ks = np.nonzero(own[i, j])[0]
        if own[i, j, K(10)] and not own[i, j, K(10) + 1]:
            g.cubes([(i, j, K(10))], "stone_low_" + ("T" if noise(i, j, 0, 3) > 0.35 else "L"))
    # side faces from the board, row by row
    for view, rows in T.items():
        for r, (c0, s) in rows.items():
            k = K(r)
            for d, ch in enumerate(s):
                if ch == ".":
                    continue
                c = c0 + d
                col = "stone_low_" + ch
                if view == "front":
                    i = OX + c
                    js = np.nonzero(own[i, :, k])[0]
                    if len(js):
                        g.cubes([(i, int(js[0]), k)], col)
                elif view == "right":
                    j = OY + c
                    is_ = np.nonzero(own[:, j, k])[0]
                    if len(is_):
                        g.cubes([(int(is_[-1]), j, k)], col)
                elif view == "back":
                    i = OX + 40 - c
                    js = np.nonzero(own[i, :, k])[0] if 0 <= i < n[0] else []
                    if len(js):
                        g.cubes([(i, int(js[-1]), k)], col)
                else:
                    j = OY + 37 - c
                    is_ = np.nonzero(own[:, j, k])[0] if 0 <= j < n[1] else []
                    if len(is_):
                        g.cubes([(int(is_[0]), j, k)], col)
