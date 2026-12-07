"""emblem: peach square spiral on the back face (back cols 10..17, rows 16..21), measured from board_back_31 and gen_back.
Back column c -> cube i = OX + 26 - c (the back view is mirrored). Ring cubes stand one cube proud of the outermost body cube
of their column and row; gap and hole cells are recoloured body cubes (recessed). Outer ring corners are cut off.
The board's inner ring (about 3.5 x 2.5 blocks) cannot get a gap above and below in the 4 interior rows, so it sits on rows
17..19 with one gap row below."""
from .shared import *
PAL = {"emblem_T": "#FBE6C2", "emblem_S": "#F5DCAE", "emblem_B": "#EFCF9E", "emblem_I": "#F2D9A8",
       "emblem_G": "#9C90B4", "emblem_H": "#857A9C",
       "emblem_F1": "#F2C59D", "emblem_F2": "#F0C5A5", "emblem_F3": "#F3C29D", "emblem_F4": "#C09A82",
       "emblem_F5": "#C89270", "emblem_F6": "#A68E86", "emblem_F7": "#A07E78", "emblem_F8": "#9C7E7C"}
# flank spiral on the front-left corner: (board row, front col) -> colour; recolours the frontmost cube of the column, flush
FLANK = {(20, 2): "F1", (20, 3): "F2", (21, 2): "F4", (21, 3): "F3", (22, 1): "F6", (22, 2): "F5", (23, 2): "F7", (23, 3): "F8"}
# ring cells stand proud (raised); lowercase g/h are recessed lavender (gap, shaded top of gap and hole)
MAP = {16: ".TTTTTT.",
       17: "SHGGGGIS",
       18: "SGIIIGIS",
       19: "SGIGIGIS",
       20: "SGGGGGIS",
       21: ".BBBBBB."}
RAISED = set("TSBI")


def build(g):
    g.begin("emblem")
    for r, s in MAP.items():
        k = K(r)
        for n, ch in enumerate(s):
            if ch == ".":
                continue
            i = OX + 26 - (10 + n)
            js = [j for j in range(g.n[1]) if g.v[i, j, k] > 0]
            if not js:
                continue
            col = {"h": "H"}.get(ch, ch)
            j = js[-1]
            g.cubes([(i, j, k)], "emblem_" + col)
    for (r, c), nm in FLANK.items():
        i, k = OX + c, K(r)
        js = [j for j in range(g.n[1]) if g.v[i, j, k] > 0]
        if js:
            g.cubes([(i, js[0], k)], "emblem_" + nm)
