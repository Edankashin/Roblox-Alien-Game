"""tongue: hot pink tongue lolling out of the mouth, drooping outward. Board front rows 21..23: widths 5, 4, 3 (stepped in),
stands out 4 cubes (y = 1..4); the outer layers sit one row lower (droop), the tip edge is ragged."""
from .shared import *
PAL = {"tongue_lip": "#FF8FB0", "tongue_top": "#FF86A8", "tongue_main": "#FF6E96", "tongue_alt": "#F0608A",
       "tongue_side": "#E8507A", "tongue_edge": "#D84C78", "tongue_dark": "#C03060", "tongue_red": "#DD5271", "tongue_deep": "#E23B6E", "tongue_sh1": "#822F4F", "tongue_sh2": "#7D3D5A", "tongue_sh3": "#6E5676", "tongue_sh4": "#86748D", "tongue_l1": "#E23B6E", "tongue_l2": "#907280", "tongue_l3": "#927D7C", "tongue_l4": "#98869F", "tongue_l5": "#543B58", "tongue_g": "#88768F"}

# layers by depth y: {row: (first col, last col)}; row 21 is the top
LAYERS = {
    4: {21: (13, 15), 22: (13, 15), 23: (14, 15)},
    3: {21: (13, 15), 22: (13, 16), 23: (14, 15)},
    2: {21: (13, 15), 22: (13, 16), 23: (14, 15)},
    1: {21: (13, 15), 22: (13, 16), 23: (14, 15)},
}


def tone(r, c, y, lo, hi):
    if r >= 23:
        return "tongue_dark" if y > 1 and c in (lo, hi) else "tongue_edge"
    if r == 22 and c == lo and y == 1:
        return "tongue_red"
    if r == 21:
        return "tongue_lip" if (c + y) % 4 == 0 else "tongue_alt"
    if c in (lo, hi) and y > 1:
        return "tongue_side"
    return "tongue_alt" if (c + y) % 3 == 0 else ("tongue_top" if c % 2 else "tongue_main")


SIDE = {(2, 21): "tongue_sh1", (2, 22): "tongue_sh2", (3, 22): "tongue_sh4", (2, 23): "tongue_sh3", (3, 23): "tongue_g", (4, 23): "tongue_g"}
LEFT = {(2, 21): "tongue_l1", (3, 21): "tongue_l2", (4, 22): "tongue_l3", (3, 22): "tongue_l4", (2, 23): "tongue_l5", (3, 23): "tongue_g", (4, 23): "tongue_g"}


def build(g):
    g.begin("tongue")
    for y, rows in LAYERS.items():
        for r, (lo, hi) in rows.items():
            for c in range(lo, hi + 1):
                t = tone(r, c, y, lo, hi)
                if c == hi and (y, r) in SIDE:
                    t = SIDE[(y, r)]
                if c == lo and (y, r) in LEFT:
                    t = LEFT[(y, r)]
                g.cubes([(OX + c, OY + y, K(r))], t)
