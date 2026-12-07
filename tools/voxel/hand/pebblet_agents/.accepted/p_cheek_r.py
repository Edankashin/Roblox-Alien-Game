"""cheek_r: peach cheek stone on the front-right corner (rows 20..22), 2 blocks proud of the face on rows 20-21.
Front face = lowest y per column (x cols 22..25), right face = x max (y cols 3..5). Lit peach family only."""
from .shared import *

_H = {
    "a": "#DE9B6A", "b": "#FED09D", "c": "#FDCB92", "d": "#F7BB82", "e": "#E39F6F", "f": "#F4B87C", "g": "#D29265",
    "h": "#F2C294", "i": "#FCD1A1", "j": "#F0B788", "k": "#E4A375", "l": "#C98B5E",
}
PAL = {"cheek_r_" + k: v for k, v in _H.items()}
for _k, _v in _H.items():
    _c = [int(_v[i:i + 2], 16) for i in (1, 3, 5)]
    _f = 255.0 / max(_c)
    PAL["cheek_r_R" + _k] = "#" + "".join("%02X" % min(255, int(round(c * _f))) for c in _c)

# front face per row (x cols)
FRONT = {20: {22: "a", 23: "b", 24: "c", 25: "d"}, 21: {22: "e", 23: "d", 24: "f", 25: "f"}, 22: {23: "g", 24: "g"}}
# right face (x = XMAX): row -> {y: tone}
RIGHT = {20: {3: "h", 4: "c", 5: "i"}, 21: {3: "j", 4: "f", 5: "i"}, 22: {4: "k", 5: "l"}}
XMAX = {20: 25, 21: 25, 22: 24}
Y0 = {20: 3, 21: 3, 22: 4}


def build(g):
    g.begin("cheek_r")
    for r in (20, 21, 22):
        k = K(r)
        xs = sorted(FRONT[r])
        for x in range(xs[0], XMAX[r] + 1):
            for y in range(Y0[r], 6):
                if y == Y0[r]:
                    t = FRONT[r][x]
                elif x == XMAX[r]:
                    t = "R" + RIGHT[r][y]
                else:
                    t = FRONT[r][x]
                if y == Y0[r] and x == XMAX[r]:
                    t = FRONT[r][x]
                g.cubes([(OX + x, OY + y, k)], "cheek_r_" + t)
