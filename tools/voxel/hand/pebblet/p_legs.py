import numpy as np
from .shared import *

PAL = {"legs_top": "#7A728C", "legs_topl": "#867E98", "legs_topd": "#6C6480",
       "legs_g": "#6B6280", "legs_gd": "#5E5674", "legs_gl": "#756D89",
       "legs_moss": "#A8E01C", "legs_mossh": "#B4EA28", "legs_mossd": "#9BD218",
       "legs_toe": "#F6D6C2"}

# moss band per face (viewer's left to right across 8 columns), key = (face, leg index from the viewer's left)
# rows 39 (ragged top), 40 (full), 41 (notches); '#' moss, '.' grey
MOSS = {
    ("front", 0): {39: ".#####..", 40: "########", 41: "###..###"},
    ("front", 1): {39: "..#####.", 40: "########", 41: "##..####"},
    ("right", 0): {39: "..####..", 40: "########", 41: "##.##.##"},
    ("right", 1): {39: ".#####..", 40: "########", 41: "###.####"},
    ("back", 0): {39: "..####..", 40: "########", 41: "##....##"},
    ("back", 1): {39: "..###...", 40: "########", 41: "##....##"},
    ("left", 0): {39: ".####...", 40: "########", 41: "#.##.###"},
    ("left", 1): {39: "..#####.", 40: "########", 41: "##.#.###"},
}
TOE = "TT.TT.TT"   # three 2x2 toe blocks per face (the 4th is round the corner), 1-column grey gaps


def build(g):
    g.begin("legs")
    for li in range(2):
        xa, xb = ((8, 15), (24, 32))[li]
        for bi in range(2):
            ya, yb = ((8, 15), (24, 31))[bi]
            for r in range(38, 44):
                if li == 0:
                    x0, x1 = 8, (16 if r <= 40 else 15)
                else:
                    x0, x1 = (23 if r == 38 else 24), 32
                if bi == 0:
                    y0, y1 = (9 if r <= 41 else 8), (16 if r <= 40 else 15)
                else:
                    y0, y1 = (23 if r <= 41 else 24), 31
                k = K(r)
                for cx in range(x0, x1 + 1):
                    for cy in range(y0, y1 + 1):
                        i, j = OX + cx, OY + cy
                        n = noise(i, j, k, 3)
                        faces = []
                        if cy == y0: faces.append("front")
                        if cy == y1: faces.append("back")
                        if cx == x1: faces.append("right")
                        if cx == x0: faces.append("left")
                        if not faces:
                            g.cubes([(i, j, k)], "legs_g")
                            continue
                        kinds = []
                        for f in faces:
                            if f == "front":   # viewer left = -x ; leg index from the viewer's left
                                pos, idx, w0 = cx - xa, li, 0
                            elif f == "back":  # viewer from behind: left of the picture is +x
                                pos, idx, w0 = xb - cx, 1 - li, 0
                            elif f == "right":  # front at the left: left of the picture is -y
                                pos, idx, w0 = cy - ya, bi, 0
                            else:               # left view: front at the right, left of picture is +y
                                pos, idx, w0 = yb - cy, 1 - bi, 0
                            c = min(7, max(0, pos))
                            if r in (39, 40, 41):
                                kinds.append("m" if MOSS[(f, idx)][r][c] == "#" else "g")
                            elif r >= 42:
                                kinds.append("t" if TOE[c] == "T" else "g")
                            else:
                                kinds.append("g")
                        corner = len(faces) > 1
                        if "m" in kinds:
                            col = "legs_mossh" if n < 0.18 else ("legs_mossd" if n > 0.88 else "legs_moss")
                        elif "t" in kinds:
                            col = "legs_toe"
                        else:
                            if r <= 39:
                                col = "legs_topl" if n < 0.3 else ("legs_topd" if n > 0.8 else "legs_top")
                            else:
                                col = "legs_g" if n < 0.6 else ("legs_gd" if n < 0.8 else "legs_gl")
                            # grey gaps between toes and in the moss notches sit one block back
                            if not corner and r >= 39 and not (r == 39 and False):
                                if (r >= 41) and cx not in (x0, x1) or (r >= 41 and cy not in (y0, y1)):
                                    continue
                        g.cubes([(i, j, k)], col)
