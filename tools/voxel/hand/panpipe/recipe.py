"""Panpipe recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 34 rows.
A goat made of parts: base trimmed, every part its own volume (head, pipes, horns, torso, legs, tail, hanging charm bar)."""
BLOCKS_TALL = 34
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 33, 0, 27), ("right", 0, 33, 0, 41)]
CLEAR = [("right", 29, 33, 21, 30)]
horn = lambda r, g, b: not (r > 190 and b > 225)
charm = lambda r, g, b: r > 190 and b > 225
wool = lambda r, g, b: r > 200 and g > 185 and b > 165
VOLUMES = [
    {"view": "right", "box": (15, 23, 0, 17), "span": (8, 19), "inflate": 0.5},   # head
    {"view": "right", "box": (17, 28, 0, 6), "span": (7, 20)},       # reed pipes under the chin
    {"view": "front", "box": (3, 14, 0, 9), "span": (8, 22), "test": horn},    # left horn, tucked on the head
    {"view": "front", "box": (3, 14, 18, 27), "span": (8, 22), "test": horn},  # right horn
    {"view": "right", "box": (19, 28, 9, 36), "span": (6, 21), "inflate": 0.5},      # torso
    {"view": "right", "box": (20, 28, 4, 15), "span": (4, 23), "test": wool, "inflate": 1},  # chest wool, a little deeper
    {"view": "right", "box": (13, 22, 32, 41), "span": (11, 15), "inflate": 1},    # tail
    {"view": "right", "box": (24, 33, 12, 20), "span": (5, 10), "inflate": 0.3},   # front legs
    {"view": "right", "box": (24, 33, 12, 20), "span": (17, 22), "inflate": 0.3},
    {"view": "right", "box": (24, 33, 30, 38), "span": (5, 10), "inflate": 0.3},   # back legs
    {"view": "right", "box": (24, 33, 30, 38), "span": (17, 22), "inflate": 0.3},
    {"view": "right", "box": (0, 2, 18, 38), "span": (12, 15)},      # charm bar, one arm
    {"view": "front", "box": (0, 2, 0, 27), "span": (27, 29)},       # the other arm
    {"view": "right", "box": (3, 14, 27, 32), "span": (12, 15)},     # post
    {"view": "front", "box": (3, 14, 11, 16), "span": (27, 29)},
    {"view": "right", "box": (3, 9, 18, 21), "span": (12, 15)},      # charms
    {"view": "right", "box": (3, 9, 34, 38), "span": (12, 15)},
    {"view": "front", "box": (3, 9, 0, 27), "span": (26, 30), "test": charm},
]
