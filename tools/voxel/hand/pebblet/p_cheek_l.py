from .shared import *

# Peach blob left of the mouth, front cols 8..13, rows 27..31 (cap, 3 wide rows, bottom). Row-by-row sprite.
# Tones: light top, mid orange, light-orange bottom, faint darker ring on the side edges (board crops, 4x zoom).
_TOP, _MID, _BOT, _RING = "#FBD9A0", "#F6C98A", "#F0B872", "#D9A262"
_SIDE = "#E6B070"   # side-face tone seen from the left: peach, not brown
# row: (first col, last col, colour, front-most yc); the face plane is yc 5.
_ROWS = {
    27: (9, 12, _TOP, 4),
    28: (8, 13, _TOP, 3),
    29: (8, 13, _MID, 2),
    30: (8, 13, _MID, 2),
    31: (9, 12, _BOT, 3),
}
_BACK_YC = 6

PAL = {
    "cheek_l_top": _TOP, "cheek_l_mid": _MID, "cheek_l_bot": _BOT, "cheek_l_ring": _RING, "cheek_l_side": _SIDE,
}


def build(g):
    g.begin("cheek_l")
    for r, (c0, c1, col, yf) in _ROWS.items():
        k = K(r)
        name = {_TOP: "cheek_l_top", _MID: "cheek_l_mid", _BOT: "cheek_l_bot"}[col]
        for c in range(c0, c1 + 1):
            edge = c in (c0, c1)
            for yc in range(yf, _BACK_YC + 1):
                if edge and r != 31 and yc == yf:
                    n = "cheek_l_ring"
                elif edge and r != 31:
                    n = "cheek_l_side"
                elif edge:
                    n = "cheek_l_ring" if yc == yf else "cheek_l_side"
                else:
                    n = name
                g.cubes([(OX + c, OY + yc, k)], n)
