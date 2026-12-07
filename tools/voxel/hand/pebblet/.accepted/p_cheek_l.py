"""cheek_l: peach cheek stone on the left of the face (rows 19..21, front cols 6..9), one block proud of the face.
Explicit rows from the board: r19 top bump 3 wide (cream), r20 4 wide (cream, two darker cubes), r21 bottom 3 wide (tan)."""
from .shared import *
PAL = {"cheek_l_top": "#F8E0B0", "cheek_l_mid": "#F3D9A6", "cheek_l_seam": "#E8CC96", "cheek_l_tan": "#E8BE84"}
# row -> {front col: colour}
SPR = {
    19: {7: "top", 8: "top", 9: "top"},
    20: {6: "mid", 7: "seam", 8: "mid", 9: "seam"},
    21: {7: "tan", 8: "tan", 9: "tan"},
}
DEPTH = (8, 9, 10)  # cube j: 8 is one block proud of the flat face (j 9); 9..10 anchor it in the body


def build(g):
    g.begin("cheek_l")
    for r, row in SPR.items():
        for c, nm in row.items():
            for j in DEPTH:
                g.cubes([(OX + c, j, K(r))], "cheek_l_" + nm)
