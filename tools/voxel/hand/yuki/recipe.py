"""Yuki recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 56 rows.
A nine-tailed white fox of painted parts: head with ears, body, four legs, fanned tails behind."""
BLOCKS_TALL = 56
CHUNK = 2
CRUMBS = 6
CALM = 14
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 55, 0, 64), ("right", 0, 55, 0, 90)]
WHITE = "#F3EAEA"
FEET = "#D82832"
dark = lambda r, g, b: r + g + b < 260
VOLUMES = [
    # body
    {"view": "right", "box": (26, 42, 15, 50), "span": (24, 42), "inflate": 0.7},
    # head
    {"view": "right", "box": (10, 27, 3, 32), "span": (22, 46), "inflate": 0.8},
    # ears
    {"view": "right", "box": (1, 12, 18, 33), "span": (22, 30), "inflate": 0.6},
    {"view": "right", "box": (1, 12, 18, 33), "span": (38, 46), "inflate": 0.6},
    # legs
    {"view": "right", "box": (40, 55, 15, 29), "span": (23, 32), "inflate": 0.5},
    {"view": "right", "box": (40, 55, 15, 29), "span": (37, 45), "inflate": 0.5},
    {"view": "right", "box": (40, 55, 42, 56), "span": (23, 32), "inflate": 0.5},
    {"view": "right", "box": (40, 55, 42, 56), "span": (37, 45), "inflate": 0.5},
    # tails: left and right fans (built from the front cells alone)
    {"view": "front", "box": (10, 50, 0, 18), "span": (58, 76), "span_to": (62, 84), "inflate": 1, "outside": True},
    {"view": "front", "box": (10, 50, 47, 64), "span": (58, 76), "span_to": (62, 84), "inflate": 1, "outside": True},
    {"view": "front", "box": (0, 10, 0, 18), "span": (58, 70), "inflate": 1, "outside": True},
    {"view": "front", "box": (0, 10, 47, 64), "span": (58, 70), "inflate": 1, "outside": True},
]
STAMP = [("front", 6, 30, 22, 46, dark)]
SHAPES = [
    {"c": (33, 60, 16), "r": (6, 6, 15), "p": 2.6, "paint": True, "colour": "#F3E6E8", "outside": True},
    {"c": (33, 60, 3), "r": (4, 4, 4), "p": 2.6, "paint": True, "colour": "#D82832", "outside": True},
    {"c": (33, 76, 22), "r": (5, 8, 11), "p": 2.6, "paint": True, "colour": "#F3E6E8", "outside": True},
    {"c": (33, 78, 10), "r": (5, 7, 4), "p": 2.6, "paint": True, "colour": "#D82832", "outside": True},
]
