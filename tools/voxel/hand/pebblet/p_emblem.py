import numpy as np
from .shared import *

PAL = {"emblem_peach": "#FFE4B2", "emblem_peach_hi": "#FFEEC4", "emblem_peach_lo": "#FFDCA4",
       "emblem_gap": "#A090B8", "emblem_hole": "#8C7CA4"}

# Back view (board 44), columns 13..24, rows 23..31, measured cell by cell from the board.
# P peach, H lighter top rim, L slightly darker (shadow side / bottom), g purple groove, h centre slot, . body
ART = {23: "..HHHHHHHHH.",
       24: ".PPggggggg PP".replace(" ", "g")[:12],
       25: "PPLggggggggPP"[:12],
       26: "PPLgPPPPPgPP",
       27: "PPLgPhhPPgPP",
       28: "PPLgPPPPPgPP",
       29: "PPLggggggggPP"[:12],
       30: ".PPPPPPPPPPP"[:12],
       31: "..LLLLLLLLL."}
# fix widths explicitly (12 chars, cols 13..24)
ART = {23: "..HHHHHHHHH.",
       24: ".PPgggggggPP",
       25: "PPLgggggggPP",
       26: "PPLgPPPPPgPP",
       27: "PPLgPhhPPgPP",
       28: "PPLgPPPPPgPP",
       29: "PPLgggggggPP",
       30: ".PPPPPPPPPP.",
       31: "..LLLLLLLL.."}
COL = {"H": "emblem_peach_hi", "P": "emblem_peach", "L": "emblem_peach_lo", "g": "emblem_gap", "h": "emblem_hole"}
C0 = 13
MIRROR = 37


def build(g):
    g.begin("emblem")
    ny, nz, nx = g.n[1], g.n[2], g.n[0]
    for r, row in ART.items():
        k = K(r)
        cells = [(OX + MIRROR - (C0 + b), ch) for b, ch in enumerate(row) if ch != "."]
        tops = {}
        for i, ch in cells:
            col = np.nonzero(g.v[i, :, k])[0]
            if len(col):
                tops[i] = int(col.max())
        if not tops:
            continue
        yp = int(max(tops.values()))      # flat per row at the outermost cube
        for i, ch in cells:
            if i not in tops:
                continue
            lvl = {"g": yp - 1, "h": yp - 2}.get(ch, yp)
            cut = np.zeros(g.n, dtype=bool)
            cut[i, lvl + 1:ny, k] = True
            g.cut(cut)
            lo = min(tops[i], lvl) - 1
            lo = max(lo, lvl - 3)
            g.cubes([(i, y, k) for y in range(lo, lvl + 1)], COL[ch])
