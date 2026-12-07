"""brow: closed-eye arch on the left of the face, flush with the face (board front: crown row 16 col 10, bar row 17 cols 8..12, left foot row 18 col 8)."""
from .shared import *
PAL = {"brow_black": "#130F10", "brow_dark": "#2B272C", "brow_soft": "#332C35", "brow_top": "#413A44", "brow_foot": "#8D8492"}

# (row, col, colour)
ARCH = [(16, 10, "top"), (17, 8, "dark"), (17, 9, "black"), (17, 10, "soft"), (17, 11, "black"), (17, 12, "black"),
        (18, 8, "foot")]


def build(g):
    g.begin("brow")
    y = OY + FACE_Y0[17]
    for r, c, nm in ARCH:
        fy = g.front_y(OX + c, K(r))
        g.cubes([(OX + c, y if fy is None else fy, K(r))], "brow_" + nm)
