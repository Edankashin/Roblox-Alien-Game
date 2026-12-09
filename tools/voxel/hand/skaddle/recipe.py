"""Skaddle recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 32 rows.
A bird of parts: round head, egg body, thin spread wings, scarf, legs, skis. Base trimmed; every part is a volume."""
BLOCKS_TALL = 32
CHUNK = 2
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 31, 0, 51), ("right", 0, 31, 0, 24)]
VOLUMES = [
    {"view": "front", "box": (0, 4, 20, 32), "span": (7, 13)},       # crest
    {"view": "front", "box": (16, 20, 15, 36), "span": (3, 17)},     # scarf wrap
    {"view": "front", "box": (21, 24, 12, 22), "span": (3, 8)},      # scarf tails
    {"view": "front", "box": (5, 19, 0, 15), "span": (11, 15)},      # left wing, thin
    {"view": "front", "box": (5, 19, 37, 51), "span": (11, 15)},     # right wing, thin
    {"view": "right", "box": (21, 28, 17, 24), "span": (20, 28)},    # tail
    {"view": "front", "box": (26, 29, 20, 25), "span": (8, 13)},     # legs
    {"view": "front", "box": (26, 29, 27, 32), "span": (8, 13)},
    {"view": "right", "box": (29, 31, 0, 24), "span": (18, 24)},     # skis: long and narrow
    {"view": "right", "box": (29, 31, 0, 24), "span": (27, 33)},
]
SHAPES = [
    {"c": (25.5, 10, 10), "r": (10.5, 9, 7.5), "p": 2.4},     # head
    {"c": (26, 13, 22), "r": (8.5, 8.5, 6.5), "p": 2.4},      # body
]
