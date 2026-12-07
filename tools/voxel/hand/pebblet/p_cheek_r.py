from .shared import *

# Front-right cheek: raised peach pad, a rounded plus. Measured on gen_front / gen_right (4x zoom):
# front: top row cols 33..36, rows 29-30 cols 32..37, bottom row cols 33..36 (rows 28..31);
# right: top and bottom rows cols 5..8, middle rows cols 4..9. Front of the middle band is 1 cube proud of the face (y 4).
# row -> (x0, x1, y0, y1)
SPAN = {28: (33, 36, 5, 8), 29: (32, 37, 4, 9), 30: (32, 37, 4, 9), 31: (33, 36, 5, 8)}

MAIN, TOP, BOT, DARK, LIGHT, RIM = "F0C58E", "FBE3B8", "E6BA84", "E8B87E", "F6D3A0", "5E5470"
# explicit tone overrides: front columns per row, and right columns per row (mild block-to-block mottling)
FRONT_TONE = {28: {33: DARK}, 29: {32: LIGHT, 35: DARK}, 30: {34: DARK, 35: DARK, 37: LIGHT}, 31: {35: DARK}}
RIGHT_TONE = {29: {5: LIGHT, 8: DARK}, 30: {6: DARK, 7: DARK}, 31: {7: DARK}}

# the lit render keeps front faces near their colour but darkens right faces: gain per face
GAINS = {"f": 1.0, "c": 1.06, "r": 1.14}
PAL = {}


def _col(h, k):
    n = "cheek_r_%s_%s" % (h, k)
    PAL[n] = "#" + "".join("%02X" % min(255, int(int(h[i:i + 2], 16) * GAINS[k])) for i in (0, 2, 4))
    return n


for _h in (MAIN, TOP, BOT, DARK, LIGHT, RIM):
    for _k in GAINS:
        _col(_h, _k)


def build(g):
    g.begin("cheek_r")
    for r, (x0, x1, y0, y1) in SPAN.items():
        for x in range(x0, x1 + 1):
            for y in range(y0, y1 + 1):
                if y == y0 or (x1 - x) >= (y - y0):
                    h = FRONT_TONE.get(r, {}).get(x, MAIN)
                else:
                    h = RIGHT_TONE.get(r, {}).get(y, MAIN)
                if r == 28:
                    h = TOP if h == MAIN else h
                if r == 31:
                    h = BOT if h == MAIN else h
                k = "f" if y == y0 and x < x1 else ("c" if y == y0 else "r")
                g.cubes([(OX + x, OY + y, K(r))], _col(h, k))
    # dark rim ring on the face (flush cells) below and to the lower left of the pad
    for (x, y, r) in [(33, 5, 32), (34, 5, 32), (35, 5, 32), (36, 5, 32), (32, 5, 32), (31, 5, 31), (31, 5, 30), (31, 5, 29),
                      (32, 5, 31) if False else (31, 5, 28)]:
        g.cubes([(OX + x, OY + y, K(r))], _col(RIM, "f"))
