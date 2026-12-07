from .shared import *

# one narrow peach family (board: #F7D4A6 lit top, #F0C393 side, #D9A06C underside); three tones per pebble
PAL = {"pebble_mid_top": "#F8D6A8", "pebble_mid_side": "#EEBE8E", "pebble_mid_low": "#D9A06C",
       # the back lump is seen on faces the render dims (right, back): the same family, as bright as the hue allows
       "pebble_mid_btop": "#FFD3A2", "pebble_mid_bside": "#FFC890", "pebble_mid_blow": "#FFBB86"}

# per board row (44-block rows): (x0, x1, y0, y1) in board columns (cube = OX/OY + column); rounded in whole blocks
# front-left lump: 9 wide, rows 10..13 plus one buried row (14) so it sits on the moss
FRONT = {9: (11, 15, 11, 15), 10: (10, 16, 11, 15), 11: (9, 17, 9, 17), 12: (9, 17, 9, 17), 13: (10, 16, 10, 16), 14: (11, 15, 11, 15)}
# back lump (right and left views): 9 long in y, a 3 to 4 block sliver in x from the back
BACK = {10: (28, 29, 24, 28), 11: (27, 29, 21, 29), 12: (27, 29, 22, 29), 13: (28, 29, 23, 28)}


def tone(r, x, y, x0, x1, y0, y1, lastrow, back):
    if r <= 9 or (r == 10 and (x <= x0 + 3 or noise(x, y, r, 2) > 0.5)):
        t = "top"
    elif r >= 13 or (r == 12 and (x >= x1 - 1 or noise(x, y, r, 4) > 0.55)):
        t = "low"
    elif r == 11 and x <= x0 + 2 and noise(x, y, r, 5) > 0.45:
        t = "top"
    else:
        t = "side"
    return ("b" if back else "") + t


def build(g):
    g.begin("pebble_mid")
    for rows in (FRONT, BACK):
        back = rows is BACK
        last = max(rows)
        for r, (x0, x1, y0, y1) in rows.items():
            k = K(r)
            m = ell(g, OX + x0, OX + x1, OY + y0, OY + y1, k, 3.2)
            if back:
                m = np.zeros_like(m)
                m[OX + x0:OX + x1 + 1, OY + y0:OY + y1 + 1] = True
            for i, j in zip(*np.nonzero(m)):
                g.cubes([(i, j, k)], "pebble_mid_" + tone(r, i - OX, j - OY, x0, x1, y0, y1, last, back))
