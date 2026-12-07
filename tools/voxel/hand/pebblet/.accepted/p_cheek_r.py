"""cheek_r: peach cheek stone on the front-right corner (rows 19..22), a rounded plus, 1 block proud of the face (y 4).
Front face = y 4 (x cols 22..25), right face = x 25 (y cols 4..8). Lit peach family only, no dark underside."""
from .shared import *

_H = {
    "hi": "#FBE0B8", "base": "#F6CF9C", "mid": "#F2C794", "soft": "#EBC08C", "low": "#E8B880", "bot": "#EDBD88",
}
PAL = {"cheek_r_" + k: v for k, v in _H.items()}
# the lit render darkens right faces: lighter, warmer sources for them so they read as the board peach
for _k, _v in _H.items():
    _c = [int(_v[i:i + 2], 16) for i in (1, 3, 5)]
    _f = 255.0 / max(_c)  # hue-preserving lift to full red: no channel clamps, so no green cast
    PAL["cheek_r_R" + _k] = "#" + "".join("%02X" % min(255, int(round(c * _f))) for c in _c)

# front face per row (x cols): row -> {col: tone}
FRONT = {
    19: {23: "hi", 24: "base"},
    20: {22: "base", 23: "hi", 24: "hi", 25: "base"},
    21: {22: "base", 23: "mid", 24: "soft", 25: "soft"},
    22: {23: "bot", 24: "bot"},
}
# right face (x = 25; row 22 uses x = 24): row -> {y: tone}
RIGHT = {
    19: {5: "hi", 6: "base"},
    20: {4: "hi", 5: "hi", 6: "base", 7: "base", 8: "base"},
    21: {4: "base", 5: "base", 6: "mid", 7: "soft", 8: "soft"},
    22: {4: "bot", 5: "bot"},
}
XMAX = {19: 24, 20: 25, 21: 25, 22: 24}


def build(g):
    g.begin("cheek_r")
    for r in (19, 20, 21, 22):
        k = K(r)
        xs = sorted(FRONT[r])
        ys = sorted(RIGHT[r])
        for x in range(xs[0], XMAX[r] + 1):
            for y in range(4, ys[-1] + 1):
                if y == 4 and x in FRONT[r]:
                    t = FRONT[r][x]
                elif x == XMAX[r] and y in RIGHT[r]:
                    t = "R" + RIGHT[r][y]
                else:
                    t = "base" if r < 21 else ("soft" if r == 21 else "bot")
                    if x == XMAX[r]:
                        t = "R" + t
                if y < ys[0] and r in (19, 22):
                    continue
                g.cubes([(OX + x, OY + y, k)], "cheek_r_" + t)
