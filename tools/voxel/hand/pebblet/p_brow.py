from .shared import *

PAL = {"brow_black": "#1C1C1C", "brow_soft": "#262626", "brow_rim": "#D9CCE6", "brow_rim2": "#CFC1DB"}

# Closed-eye arch measured from gen_front at N = 44: row 23 bar 14..16, row 24 step 13..17, row 25 ends at 12 (left) and
# 17..18 (right), row 26 second drop on the outer end of each side.
ROWS = {
    23: [13, 14, 15, 16],
    24: [12, 13, 14, 15, 16, 17],
    25: [11, 17, 18],
    26: [11, 18],
}
RIM = {25: [13, 14, 15, 16]}   # thin light lavender rim just under the black bar
SOFT = {(23, 14), (23, 15), (24, 14), (24, 15)}


def _fy(g, i, k):
    f = g.front_y(i, k)
    return OY + 5 if f is None else f


def build(g):
    g.begin("brow")
    for r, cs in RIM.items():
        for c in cs:
            i, k = OX + c, K(r)
            g.cubes([(i, _fy(g, i, k), k)], "brow_rim" if (c + r) % 2 else "brow_rim2")
    for r, cs in ROWS.items():
        for c in cs:
            i, k = OX + c, K(r)
            j = _fy(g, i, k)
            g.cubes([(i, j, k)], "brow_soft" if (r, c) in SOFT else "brow_black")
            # ends stand proud: a stair seen from the side
            if c == 12 and r == 24:
                g.cubes([(i, j - 1, k)], "brow_black")
            if c == 11:
                for d in range(1, 2 if r == 25 else 3):
                    g.cubes([(i, j - d, k)], "brow_black")
            if c == 18 and r >= 25:
                g.cubes([(i, j - 1, k)], "brow_black")
