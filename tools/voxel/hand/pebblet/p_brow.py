"""brow: closed-eye arch on the left of the face, flush with the face (board front: 3 rows, stepped, near-black)."""
from .shared import *
PAL = {"brow_black": "#0E0C0E", "brow_top": "#413A44"}

# (row, first col, last col) front columns; feet drop to row 18, shoulders row 17, crown row 16
ARCH = [(16, 10, 10), (17, 8, 12)]


def build(g):
    g.begin("brow")
    y = OY + FACE_Y0[17]
    for r, c0, c1 in ARCH:
        for c in range(c0, c1 + 1):
            fy = g.front_y(OX + c, K(r))
            g.cubes([(OX + c, y if fy is None else fy, K(r))], "brow_top" if r == 16 else "brow_black")
