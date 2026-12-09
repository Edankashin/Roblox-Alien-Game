"""Spookum recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 36 rows.
A round pumpkin (the base keeps it) with a witch hat (disc brim shape, cone volume bending to its tip) and two thin wings."""
BLOCKS_TALL = 36
ROUND = 2.3
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 7, 0, 45), ("right", 0, 7, 0, 29),
        ("front", 14, 30, 0, 9), ("front", 14, 30, 37, 45)]
VOLUMES = [
    {"view": "front", "box": (0, 9, 20, 40), "span": (20, 28), "span_to": (6, 22), "inflate": 0.4, "carve": False, "outside": True},   # hat cone
    {"view": "front", "box": (14, 30, 0, 10), "span": (11, 17), "inflate": 1, "carve": False},      # wing, viewer's left
    {"view": "front", "box": (14, 30, 36, 45), "span": (11, 17), "inflate": 1, "carve": False},     # wing, viewer's right
]
SHAPES = [{"c": (22, 13, 10), "r": (12.5, 10.5, 0.8), "p": 2.3, "outside": True}]   # hat brim disc
