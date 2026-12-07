from .shared import *

# Sampled from board_front_44 (cols 23..32, rows 19..27): flat white sclera, iris tones as drawn.
HEX = {"W": "#FFFFFF", "g": "#D6D1D2", "h": "#756C6E", "i": "#60565A", "j": "#9F999D", "K": "#1A1A1A",
       "d": "#2E6B12", "m": "#588038", "n": "#334318", "o": "#5C8534", "l": "#9CD600", "L": "#82C102",
       "M": "#B3DC02", "y": "#D8E81C", "G": "#2F8908", "b": "#B5E61D", "p": "#BCD984", "q": "#7FD01A"}
PAL = {"eye_" + k: v for k, v in HEX.items()}

# one char per cube, columns 23..32; '.' = none. Rounded ring, iris centred, pupil with highlight at upper left.
SPR = {19: "..WWWWWWW.",
       20: ".WWghiijWW",
       21: ".WWKKKKKjW",
       22: "WWKdmWddKW",
       23: "WWnmdKKldW",
       24: "WWolLKKyGW",
       25: ".WWlLMMdjW",
       26: "..WWpppWW.",
       27: "...WWWWWW."}
C0 = 23


def prot(ch, c, r):
    """cubes standing out of the local face: iris centre 4, iris edge 3, inner ring 2, outer ring 1"""
    if ch in "dmnolLMyGKlpb" and 27 <= c <= 30 and 22 <= r <= 25:
        return 4
    if ch in "dmnolLMyGKlpbghijq":
        return 3
    if r in (19, 27) or c in (23, 32) or (r in (20, 26) and c in (24, 31)):
        return 1
    return 2


def build(g):
    g.begin("eye")
    for r, s in SPR.items():
        for n, ch in enumerate(s):
            if ch == ".":
                continue
            c = C0 + n
            f = g.front_y(OX + c, K(r))
            f = OY + 5 if f is None else f
            for j in range(max(OY + 1, f - prot(ch, c, r)), max(f + 2, OY + 7)):
                g.cubes([(OX + c, j, K(r))], "eye_" + ch)
