"""cheek_l: peach cheek stone on the left of the face (rows 19..21, front cols 6..9), one block proud of the face.
Explicit rows from the board: r19 top bump 3 wide (cream), r20 4 wide (cream, two darker cubes), r21 bottom 3 wide (tan)."""
from .shared import *
PAL = {"cheek_l_top": "#FADAAA", "cheek_l_mid": "#FCCDA0", "cheek_l_seam": "#FDC68E", "cheek_l_tan": "#E9A670"}
# row -> {front col: colour}
SPR = {
    19: {7: "top", 8: "top"},
    20: {6: "mid", 7: "seam", 8: "mid", 9: "mid"},
    21: {7: "tan", 8: "tan", 9: "tan"},
}
DEPTH = (8, 9)  # cube j: 8 is one block proud of the flat face (j 9); 9..10 anchor it in the body


def build(g):
    g.begin("cheek_l")
    for r, row in SPR.items():
        for c, nm in row.items():
            for j in DEPTH:
                g.cubes([(OX + c, j, K(r))], "cheek_l_" + nm)
