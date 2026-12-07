"""mouth: open dark-maroon recess round the tongue (board front rows 20..21, cols 12..17), sampled from board_front_31:
row 20 a 6-wide band of very dark maroon (the top lip), row 21 one dark-red cell on each side of the tongue."""
from .shared import *
PAL = {"mouth_a": "#3C0914", "mouth_b": "#27080F", "mouth_c": "#1F060B", "mouth_d": "#23060C", "mouth_e": "#2D0911",
       "mouth_f": "#300710", "mouth_l": "#4C0F1E", "mouth_r": "#3B0F19", "mouth_back": "#4A1A22", "mouth_corner": "#3A0B16", "mouth_pink": "#FB84A7"}

TOP = ["mouth_a", "mouth_b", "mouth_c", "mouth_d", "mouth_e", "mouth_f"]  # row 20, cols 12..17


def build(g):
    g.begin("mouth")
    for n, col in enumerate(TOP):
        g.cubes([(OX + 12 + n, OY + y, K(20)) for y in ((4,) if n == 5 else (3, 4))], col)
    g.cubes([(OX + 12, OY + 4, K(21))], "mouth_l")
    g.cubes([(OX + 17, OY + 4, K(21))], "mouth_r")
    # dark recess behind the tongue, in the body face plane (y 5), shows at the sides and under it
    for c in range(13, 17):
        g.cubes([(OX + c, OY + 5, K(21))], "mouth_back")
    for c in range(13, 17):
        g.cubes([(OX + c, OY + 5, K(22))], "mouth_back")
    # wider smile: right corner cube on row 20 (board row 20 col 17 is dark plum)
    g.cubes([(OX + 17, OY + 3, K(21))], "mouth_r")
    g.cubes([(OX + 17, OY + 4, K(20))], "mouth_corner")
    g.cubes([(OX + 16, OY + 5, K(21))], "mouth_pink")
