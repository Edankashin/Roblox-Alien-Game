"""Emberfall ring gate after the board: a tall blue-grey basalt arch two blocks thick, orange-red rune panels with bright cores, on a rubble outcrop."""
import math
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from shape import box

T = ["58547A", "625E84", "4A4668", "6A668C"]
MAR, MAR2 = "5A2A3A", "4A2434"
G1, G2, G3 = "3A3646", "2E2B3A", "45414F"
BR = "6A2E2A"
RUNE, CORE, HOT = "FF5A28", "FFC24A", "FF8A2E"


def rune(x, y, w, z):
    return [box([w + 0.9, w + 0.9, 1.0], [x, y, z], BR, "Slate"), box([w, w, 0.5], [x, y, z + 0.7], RUNE, neon=True), box([w * 0.45, w * 0.45, 0.5], [x, y, z + 1.0], CORE, neon=True)]


def ring_gate():
    """Ring 32 wide, 26.5 tall incl. a 4.5 rubble plinth; walls 7.5 thick (3 blocks); opening 17 wide, flat top."""
    out = [box([22, 3.6, 9], [0, 1.8, 0], G2, "Slate", collide=True), box([8, 4.6, 8], [-13, 2.3, 0.5], G1, "Slate", collide=True), box([8, 4.0, 8], [13, 2.0, -0.5], G3, "Slate", collide=True),
           box([5, 2.4, 6], [-8, 4.8, 1], G3, "Slate"), box([5, 2.0, 6], [8.5, 4.6, 1.5], G2, "Slate"),
           box([5, 1.6, 4.4], [-16.5, 0.8, 2.5], G1, "Slate"), box([4, 2.2, 3.6], [16.5, 1.1, 2], G3, "Slate"),
           # lava through the plinth and a pool at its foot
           box([2.0, 3.6, 0.5], [-3.5, 1.8, 4.7], HOT, neon=True), box([1.6, 2.4, 0.5], [3.8, 1.5, 4.7], RUNE, neon=True),
           box([9, 0.7, 4.0], [0, 0.35, 7.0], HOT, neon=True), box([4, 0.7, 2.0], [-2, 0.75, 7.5], CORE, neon=True), box([3, 0.7, 2.4], [5.5, 0.4, 8.4], HOT, neon=True)]
    # legs: three columns (outer, mid, inner) of varied height and depth
    cols = ((-14.2, 3.0, 5.6), (-11.2, 3.0, 6.4), (-8.7, 2.2, 5.2))
    tones = [T[0], T[1], T[2], T[3], MAR]
    for s in (-1, 1):
        for ci, (x, w, d) in enumerate(cols):
            y, k = 4.2, 0
            while y < 19:
                h = (5.0, 4.6, 5.4)[(k + ci) % 3]
                h = min(h, 19 - y)
                c = MAR if (s * (k + 1) * (ci + 2)) % 7 == 3 else tones[(k * 2 + ci + (s > 0)) % 4]
                out.append(box([w, h, d - 0.5 * ((k + ci) % 2)], [s * -x if False else (-s) * x * -1 if False else s * abs(x), y + h / 2, 0.3 * ((k + ci) % 3 - 1)], c, "Slate", collide=(ci < 2)))
                y, k = y + h, k + 1
    # top beam: three rows of blocks, 7.5 thick, flat underside, chamfered corners
    for row, (y, h) in enumerate(((19.0, 2.8), (21.8, 2.6), (24.4, 2.4))):
        xs = (-12.0, -4.0, 4.0, 12.0) if row == 0 else ((-10.0, 0.0, 10.0) if row == 1 else (-7.0, 0.0, 7.0))
        wd = (8.0, 11.0, 8.0)[row]
        for i, x in enumerate(xs):
            out.append(box([wd + (0.6 if i % 2 else 0), h, 5.8 + 0.5 * ((i + row) % 2)], [x, y + h / 2, 0.2 * (i % 2)], tones[(i * 3 + row) % 5], "Slate"))
    out += [box([4.4, 3.4, 5.4], [-7.6, 17.6, 0], T[2], "Slate"), box([4.4, 3.4, 5.4], [7.6, 17.6, 0], MAR2, "Slate")]
    # runes: top cube, one on each shoulder, plus small glyph cutouts
    out += rune(0, 22.2, 4.4, 2.9)
    out += [box([5.4, 5.4, 5.4], [0, 24.4, 0.4], MAR2, "Slate")]
    out += rune(-12.0, 21.8, 3.4, 2.9) + rune(12.0, 21.8, 3.4, 2.9)
    for x, y, w in ((-12.0, 14.0, 2.4), (12.0, 14.0, 2.4), (-12.5, 8.5, 1.8), (12.5, 8.5, 1.8)):
        out += [box([w, w, 0.5], [x, y, 3.2], RUNE, neon=True), box([w * 0.4, w * 0.4, 0.5], [x, y, 3.5], CORE, neon=True)]
    return out


RECIPES = {"RingGate": {"boxes": ring_gate(), "light": {"color": "FF9A40", "range": 36, "brightness": 1.6, "at": [0, 17, 3]}}}
