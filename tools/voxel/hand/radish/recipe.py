"""Radish recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 88 rows.
A creature of parts: round radish body, the sun disc standing behind it, a leaf crown, hanging tassels, a floating orb arm, roots."""
BLOCKS_TALL = 88
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 87, 0, 62), ("right", 0, 87, 0, 45)]
VOLUMES = [
    {"view": "front", "box": (0, 31, 8, 58), "span": (29, 37), "inflate": 0.6},           # sun disc and rays
    {"view": "front", "box": (21, 45, 4, 62), "span": (7, 29), "inflate": 1},           # leaf crown
    {"view": "front", "box": (76, 87, 14, 50), "span": (11, 29), "inflate": 1},           # roots
    {"view": "front", "box": (24, 52, 0, 16), "span": (14, 22), "inflate": 0.5, "outside": True},          # orb arm
    {"view": "front", "box": (59, 87, 0, 13), "span": (13, 21), "inflate": 1, "outside": True},          # lower orb
    {"view": "front", "box": (46, 51, 57, 62), "span": (17, 25), "inflate": 1, "outside": True},         # right curl
    {"view": "front", "box": (64, 72, 56, 62), "span": (17, 25), "inflate": 1, "outside": True},         # right tassel
]
SHAPES = [{"c": (38.5, 20, 61.5), "r": (24.5, 19, 17), "p": 2.0}]   # radish body
