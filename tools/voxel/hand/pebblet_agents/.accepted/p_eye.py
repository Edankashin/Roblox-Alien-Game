"""eye: white round frame flat on the face (front cols 16..22, rows 13..19, 2 cubes proud), lime iris with black rim and a
small black pupil standing out 4 cubes (to y = OY+1). Read off the board front zoom (gen_front) and board_front_31."""
from .shared import *

W, S, K_, L, Y, H, N = "W", "S", "K", "L", "Y", "H", "N"
D, G, M = "D", "G", "M"  # white, shaded white, black, lime, yellow-lime, highlight
# front cols 16..22, rows 13..19
ROWS = {
    13: "..WWWW.",
    14: "DWSKKWS",
    15: "WWGHGLW",
    16: "WNMKKGW",
    17: "WWYKKYW",
    18: "DWWLLWW",
    19: ".DWWWW.",
}
# right-side column (col 21) rim colours so the side view reads black / lime / black
SIDE = {15: "#1E2B07", 16: "#2A6D03", 17: "#84AC04"}
SIDE2 = {15: "#386E06", 16: "#214504", 17: "#85B605"}
COL = {N: "eye_sage", D: "eye_dark", G: "eye_green_dk", M: "eye_green_md", W: "eye_white", S: "eye_white_shade", K_: "eye_black", L: "eye_lime", Y: "eye_lime_hi", H: "eye_glint"}
PAL = {"eye_sage": "#B4BEB0", "#1E2B07": "#1E2B07", "#2A6D03": "#2A6D03", "#84AC04": "#84AC04", "#6B9454": "#6B9454", "#121401": "#121401", "#8CC303": "#8CC303", "#386E06": "#386E06", "#214504": "#214504", "#85B605": "#85B605", "eye_dark": "#63526C", "eye_green_dk": "#2A6C06", "eye_green_md": "#508E01", "eye_white": "#FFFFFF", "eye_white_shade": "#B7AABC", "eye_black": "#14100C", "eye_lime": "#9BE000",
       "eye_lime_hi": "#C8F020", "eye_glint": "#F4F4E8", "eye_side_w": "#E3CDD8"}
IRIS = {L, Y, K_, H, G, M}


def build(g):
    g.begin("eye")
    for r, row in ROWS.items():
        for n, ch in enumerate(row):
            if ch == ".":
                continue
            c = 16 + n
            if ch in IRIS:
                y0 = 2 if r in (14, 18) else 1
                if c in (18, 19, 20) and ch not in (K_, H):
                    y0 = 2
                if c == 17:
                    y0 += 1
                name = COL[ch]
            else:
                y0 = 4 if (c == 22 or r in (13, 19)) else (2 if c in (16, 17) else 3)
                name = COL[ch]
            if c == 21 and r in SIDE:
                g.cubes([(OX + c, OY + 1, K(r))], SIDE[r])
                g.cubes([(OX + c, OY + 2, K(r))], SIDE2[r])
                g.cubes([(OX + c, OY + y, K(r)) for y in (3, 4)], "eye_side_w")
                continue
            g.cubes([(OX + c, OY + y, K(r)) for y in range(y0, max(5, y0 + 1))], name)
