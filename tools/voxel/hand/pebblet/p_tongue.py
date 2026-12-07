"""tongue: hot pink tongue lolling out of the mouth, drooping outward. Board front rows 21..23: widths 5, 4, 3 (stepped in),
stands out 4 cubes (y = 1..4); the outer layers sit one row lower (droop), the tip edge is ragged."""
from .shared import *
PAL = {"tongue_lip": "#FF8FB0", "tongue_top": "#FF86A8", "tongue_main": "#FF6E96", "tongue_alt": "#F0608A",
       "tongue_side": "#E8507A", "tongue_edge": "#D84C78", "tongue_dark": "#C03060"}

# layers by depth y: {row: (first col, last col)}; row 21 is the top
LAYERS = {
    4: {21: (13, 15), 22: (13, 15)},
    3: {21: (12, 16), 22: (13, 16)},
    2: {21: (12, 16), 22: (13, 16), 23: (13, 15)},
    1: {22: (13, 16), 23: (13, 15), 24: (14, 14)},
}


def tone(r, c, y, lo, hi):
    if r >= 23:
        return "tongue_dark" if y > 1 and c in (lo, hi) else "tongue_edge"
    if r == 21:
        return "tongue_lip"
    if c in (lo, hi) and y > 1:
        return "tongue_side"
    return "tongue_alt" if (c + y) % 3 == 0 else ("tongue_top" if c % 2 else "tongue_main")


def build(g):
    g.begin("tongue")
    for y, rows in LAYERS.items():
        for r, (lo, hi) in rows.items():
            for c in range(lo, hi + 1):
                g.cubes([(OX + c, OY + y, K(r))], tone(r, c, y, lo, hi))
