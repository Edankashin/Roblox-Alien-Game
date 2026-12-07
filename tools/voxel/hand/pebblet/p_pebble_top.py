from .shared import *

# Peach pebble on top of the stack, board rows 0..4 (the dark ring under it is row 5, owned by stone_high).
# Colours sampled from the board: body #F0B57C, highlight #F8C894, lower band #E0A468, lobe #D89A62.
# The Blender light dims right and back faces by about 20 percent, so cubes on the outer right/back shell use
# brighter twins (the "b" tones) to read as the same peach on the board.
PAL = {"pebble_top_hi": "#F9CA96", "pebble_top_lt": "#F5BD86", "pebble_top_md": "#F0B57C", "pebble_top_sh": "#E0A468",
       "pebble_top_lobe": "#D89A62", "pebble_top_cap": "#F8C894",
       "pebble_top_hib": "#FFD6A4", "pebble_top_ltb": "#FFCB92", "pebble_top_mdb": "#FFC38A", "pebble_top_shb": "#F4B576"}

# cube ranges per board row: (x0, x1, y0, y1); measured: front 17..22 (row 1), 16..23, 16..22 (row 4); right 16..23, 17..23
BOX = {1: (17, 22, 16, 23), 2: (16, 23, 16, 23), 3: (16, 23, 16, 23), 4: (16, 22, 17, 23)}


def pick(r, c, d, n):
    """tone family for row r, cube (c, d) in board columns"""
    if (r == 1 and c <= 20 and d <= 19) or (r == 2 and 19 <= c <= 21 and d <= 17):
        return "hi"                      # one soft highlight patch left of centre, upper body
    if r == 4:
        return "sh"                      # darker lower band (rows 3..4)
    if r == 3:
        return "sh" if n < 0.45 else "md"
    base = {1: "lt", 2: "lt"}[r]
    if n > 0.75:
        return "hi" if r == 1 else "lt"
    if n < 0.3:
        return "md"
    return base


def build(g):
    g.begin("pebble_top")
    # row 0: flat cap; front half 4 wide (x 18..21), back half three separate bumps (x 17, 19, 21)
    k0 = K(0)
    for c in range(17, 22):
        for d in range(18, 22):
            if d <= 19 and c == 17:
                continue
            if d >= 20 and c in (18, 20):
                continue
            g.cubes([(OX + c, OY + d, k0)], "pebble_top_cap" if (c + d) % 3 else "pebble_top_hi")
    for r in range(1, 5):
        k = K(r)
        x0, x1, y0, y1 = BOX[r]
        for c in range(x0, x1 + 1):
            for d in range(y0, y1 + 1):
                if r == 1 and d == 16 and c in (17, 22):
                    continue
                t = pick(r, c, d, noise(c, d, r, 3))
                if d == 16 and r >= 2:
                    t = "lobe" if r == 3 and c <= 19 else t     # darker lower-left lobe on the right view
                    if r == 4:
                        t = "sh"
                if t != "lobe" and (c >= 22 or d >= 21):
                    t += "b"
                g.cubes([(OX + c, OY + d, k)], "pebble_top_" + t)
