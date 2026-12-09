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
SHAPES = [
    {"c": (34, 23, 4), "r": (3, 2.5, 3), "p": 2.2, "outside": True, "colour": "#B9A8FF"},     # gem on top
    {"c": (29, 23, 21), "r": (10, 15, 14), "p": 2.2},     # main lump
    {"c": (29, 22, 9), "r": (8, 10, 5), "p": 2.2},        # upper bump
    {"c": (36, 24, 14), "r": (5, 8, 6), "p": 2.2},        # right bump
    {"c": (23, 14, 22), "r": (4, 6, 6), "p": 2.2},        # left bump
    {"c": (33, 26, 30), "r": (7, 8, 6), "p": 2.2},        # lower bump
]
RINGS = [{"c": (28.5, 23.5, 25), "r": (27.5, 13), "tilt": 22, "dip": 25, "t": 1.2, "colour": "#E65CE6"}]
RELIEF = [
    {"view": "front", "box": (18, 28, 20, 40), "test": lambda r, g, b: r > 200 and g > 150 and b < 140, "amount": 1},   # eyes
    {"view": "front", "box": (8, 20, 26, 36), "test": lambda r, g, b: b > 215 and g > 190, "amount": 1},                # star
]
FINE = 4
