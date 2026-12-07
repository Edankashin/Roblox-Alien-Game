"""eye: white round frame flat on the face (front cols 16..22, rows 13..19, 2 cubes proud), lime iris with black rim and a
small black pupil standing out 4 cubes (to y = OY+1). Read off the board front zoom (gen_front) and board_front_31."""
from .shared import *

W, S, K_, L, Y, H = "W", "S", "K", "L", "Y", "H"  # white, shaded white, black, lime, yellow-lime, highlight
# front cols 16..22, rows 13..19
ROWS = {
    13: ".SWWWS.",
    14: "WWKKKWW",
    15: "WLKHKLW",
    16: "WLKKKLW",
    17: "WYKKKYW",
    18: "WWLLLWW",
    19: ".SWWWS.",
}
# right-side column (col 21) rim colours so the side view reads black / lime / black
SIDE = {15: K_, 16: L, 17: K_}
COL = {W: "eye_white", S: "eye_white_shade", K_: "eye_black", L: "eye_lime", Y: "eye_lime_hi", H: "eye_glint"}
PAL = {"eye_white": "#FFFFFF", "eye_white_shade": "#EDEAF0", "eye_black": "#14100C", "eye_lime": "#9BE000",
       "eye_lime_hi": "#C8F020", "eye_glint": "#F4F4E8"}
IRIS = {L, Y, K_, H}


def build(g):
    g.begin("eye")
    for r, row in ROWS.items():
        for n, ch in enumerate(row):
            if ch == ".":
                continue
            c = 16 + n
            if ch in IRIS:
                y0 = 2 if r in (14, 18) else 1
                if c == 17:
                    y0 += 1
                name = COL[ch]
                if c == 21 and r in SIDE:
                    name = COL[SIDE[r]]
                if c == 17 and r in SIDE and ch == L:
                    name = COL[L]
            else:
                y0 = 4 if c == 16 else 3
                name = COL[ch]
            g.cubes([(OX + c, OY + y, K(r)) for y in range(y0, 5)], name)
