"""Lanternewt recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A newt made of parts: wide head, narrower torso, four legs, a tail that curls up and over a hanging lantern, back lamps."""
BLOCKS_TALL = 40
CHUNK = 2
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 23), ("right", 0, 39, 0, 54)]
CLEAR = [("right", 35, 39, 18, 36)]
FILL = [("right", 21, 33, 14, 46, "#7a2fc0", lambda r, g, b: r > 200 and g > 150 and b < 140)]
VOLUMES = [
    {"view": "right", "box": (17, 33, 0, 14), "span": (2, 21), "inflate": 0.6},       # head
    {"view": "right", "box": (21, 34, 12, 46), "span": (3, 20), "inflate": 1, "inflate_reach": 8},        # torso
    {"view": "right", "box": (14, 20, 15, 24), "span": (9, 14), "inflate": 1},        # back lamps, separate bumps
    {"view": "right", "box": (17, 20, 25, 31), "span": (9, 14), "inflate": 1},
    {"view": "right", "box": (0, 31, 36, 54), "span": (9, 14), "inflate": 1},         # tail
    {"view": "right", "box": (4, 18, 30, 42), "span": (7, 16), "inflate": 0.5},       # lantern
    {"view": "right", "box": (33, 39, 6, 19), "span": (1, 7), "inflate": 1},          # front legs
    {"view": "right", "box": (33, 39, 6, 19), "span": (16, 22), "inflate": 1},
    {"view": "right", "box": (31, 39, 36, 46), "span": (0, 7), "inflate": 1},         # hind legs
    {"view": "right", "box": (31, 39, 36, 46), "span": (16, 23), "inflate": 1},
    {"view": "front", "box": (0, 16, 8, 17), "span": (36, 50)},       # tail tip glow / lantern from front
]
FINE = 4
