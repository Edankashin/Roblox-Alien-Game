"""mouth: open dark-maroon recess round the tongue (board front rows 20..21, cols 12..17), sampled from board_front_31:
row 20 a 6-wide band of very dark maroon (the top lip), row 21 one dark-red cell on each side of the tongue."""
from .shared import *
PAL = {"mouth_a": "#5A2028", "mouth_b": "#4A1A22", "mouth_c": "#4A1A22", "mouth_d": "#4A1A22", "mouth_e": "#4A1A22",
       "mouth_f": "#5A2028", "mouth_l": "#5A2028", "mouth_r": "#4A1A22", "mouth_back": "#4A1A22"}

TOP = ["mouth_a", "mouth_b", "mouth_c", "mouth_d", "mouth_e", "mouth_f"]  # row 20, cols 12..17


def build(g):
    g.begin("mouth")
    for n, col in enumerate(TOP):
        g.cubes([(OX + 12 + n, OY + y, K(20)) for y in (3, 4)], col)
    g.cubes([(OX + 12, OY + 4, K(21))], "mouth_l")
    g.cubes([(OX + 17, OY + 4, K(21)), (OX + 17, OY + 3, K(21))], "mouth_r")
    # dark recess behind the tongue, in the body face plane (y 5), shows at the sides and under it
    for c in range(13, 17):
        g.cubes([(OX + c, OY + 5, K(21))], "mouth_back")
    for c in range(13, 17):
        g.cubes([(OX + c, OY + 5, K(22))], "mouth_back")
    g.cubes([(OX + 17, OY + 4, K(22))], "mouth_r")
