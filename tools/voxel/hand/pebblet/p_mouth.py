from .shared import *

PAL = {"mouth_black": "#1a1014", "mouth_rim": "#4a0418", "mouth_in": "#560a22", "mouth_deep": "#340414",
       "mouth_lit": "#640e28", "mouth_side": "#561c26", "mouth_side2": "#5a4038", "mouth_side3": "#4c3747"}

# Board front (gen_front, 44 rows): open smile cols 17..25. Rows 28 and 29 (two blocks) are the full-width cavity above the
# tongue, the lower row 30 keeps only the end blocks (left cols 17..18, right col 25) because the tongue covers the middle
# and the bottom corners are cut round. Row 28 darkest (black only at the top-left corner), left interior lighter maroon.
R, I, D, L, B = "mouth_rim", "mouth_in", "mouth_deep", "mouth_lit", "mouth_black"
ROWS = {
    28: [(17, B), (18, R), (19, D), (20, R), (21, D), (22, R), (23, D), (24, R), (25, D)],
    29: [(17, L), (18, R), (19, D), (20, D), (21, R), (22, D), (23, D), (24, D), (25, R)],
    30: [(17, L), (18, I), (19, D), (20, D), (21, D), (22, D), (23, D), (24, D), (25, R)],
}
# front-most cubes (right view cols 2..4 at row 28: brown-maroon sliver; row 29 col 4 below it)
PROUD = {28: range(17, 26), 29: (17, 25), 30: (17, 25)}
SIDE = {2: "mouth_side", 3: "mouth_side", 4: "mouth_side3"}


def build(g):
    g.begin("mouth")
    for r, cells in ROWS.items():
        for c, col in cells:
            for j in (OY + 4, OY + 5):
                g.cubes([(OX + c, j, K(r))], col)
    for r, cs in PROUD.items():
        for c in cs:
            col = "mouth_black" if (r, c) == (28, 17) else ("mouth_rim" if c < 25 else "mouth_side")
            g.cubes([(OX + c, OY + 3, K(r))], col)
    # right end column: sliver of the lip seen from the right (2 wide, 2 tall)
    g.cubes([(OX + 25, OY + 2, K(28))], "mouth_side")
    g.cubes([(OX + 25, OY + 4, K(28))], "mouth_side3")
    g.cubes([(OX + 25, OY + 4, K(29))], "mouth_side2")
