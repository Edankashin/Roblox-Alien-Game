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
VOLUMES = [
    {"view": "right", "box": (17, 33, 0, 14), "span": (2, 21)},       # head
    {"view": "right", "box": (19, 34, 12, 46), "span": (6, 17)},      # torso
    {"view": "right", "box": (14, 22, 15, 32), "span": (9, 14)},      # back lamps
    {"view": "right", "box": (0, 31, 36, 54), "span": (9, 14)},       # tail
    {"view": "right", "box": (4, 18, 30, 42), "span": (8, 15)},       # lantern
    {"view": "right", "box": (33, 39, 6, 19), "span": (1, 6)},        # front legs
    {"view": "right", "box": (33, 39, 6, 19), "span": (17, 22)},
    {"view": "right", "box": (33, 39, 36, 45), "span": (1, 6)},       # hind legs
    {"view": "right", "box": (33, 39, 36, 45), "span": (17, 22)},
    {"view": "front", "box": (0, 16, 8, 17), "span": (36, 50)},       # tail tip glow / lantern from front
]
