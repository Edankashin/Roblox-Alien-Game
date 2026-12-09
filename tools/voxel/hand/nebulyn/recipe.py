"""Nebulyn recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 44 rows.
A lumpy cloud body (shapes), a gem on top, and a thin tilted ring: front-view volumes that slide in depth along the columns
(front of the body on the lower left, behind it on the upper right)."""
BLOCKS_TALL = 44
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CRUMBS = 0
TRIM = [("front", 0, 43, 0, 57), ("right", 0, 43, 0, 46)]
VOLUMES = [
    {"view": "front", "box": (28, 36, 0, 19), "span": (2, 3), "span_to": (4, 5), "along": "cols", "outside": True},      # ring, front left
    {"view": "front", "box": (32, 36, 20, 31), "span": (5, 6), "outside": True},      # ring, across the face
    {"view": "front", "box": (24, 35, 32, 44), "span": (5, 6), "span_to": (21, 22), "along": "cols", "outside": True},   # ring, round the side
    {"view": "front", "box": (9, 30, 45, 57), "span": (23, 24), "span_to": (38, 39), "along": "cols", "outside": True},   # ring, rising behind
    {"view": "front", "box": (0, 4, 30, 36), "span": (22, 25), "outside": True},       # gem stalk and top
]
SHAPES = [
    {"c": (29, 23, 21), "r": (10, 15, 14), "p": 2.2},     # main lump
    {"c": (29, 22, 9), "r": (8, 10, 5), "p": 2.2},        # upper bump
    {"c": (36, 24, 14), "r": (5, 8, 6), "p": 2.2},        # right bump
    {"c": (23, 14, 22), "r": (4, 6, 6), "p": 2.2},        # left bump
    {"c": (33, 26, 30), "r": (7, 8, 6), "p": 2.2},        # lower bump
]
RELIEF = [
    {"view": "front", "box": (18, 28, 20, 40), "test": lambda r, g, b: r > 200 and g > 150 and b < 140, "amount": 1},   # eyes
    {"view": "front", "box": (8, 20, 26, 36), "test": lambda r, g, b: b > 215 and g > 190, "amount": 1},                # star
]
