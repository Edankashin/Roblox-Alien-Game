"""Sparkfox recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A fox made of parts: head, two big ears, torso, four legs, a fire tail. The base is trimmed and each part is a volume."""
BLOCKS_TALL = 60
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 33), ("right", 0, 59, 0, 52)]
VOLUMES = [
    {"view": "front", "box": (0, 17, 0, 33), "span": (5, 26), "inflate": 0.6},        # ears: the side outline gives lean and depth
    {"view": "right", "box": (18, 34, 0, 25), "span": (6, 26), "inflate": 0.6, "inflate_reach": 4},       # head
    {"view": "right", "box": (35, 52, 6, 36), "span": (9, 24), "inflate": 0.4},      # torso, narrower than the head
    {"view": "right", "box": (19, 50, 26, 52), "span": (10, 26), "span_to": (16, 33), "along": "cols", "inflate": 1, "inflate_reach": 5},     # tail: a round plume that starts behind the rump and swings to the alien's left
    {"view": "right", "box": (51, 59, 12, 22), "span": (6, 14)},      # front legs
    {"view": "right", "box": (51, 59, 12, 22), "span": (17, 25)},
    {"view": "right", "box": (51, 59, 23, 34), "span": (6, 14)},      # back legs
    {"view": "right", "box": (51, 59, 23, 34), "span": (17, 25)},
]
CLEAR = [("front", 58, 59, 14, 16)]
RELIEF = [
    {"view": "front", "box": (18, 27, 3, 30), "test": lambda r, g, b: b > 170 and r < 150, "amount": 2},   # eyes
    {"view": "front", "box": (28, 40, 9, 24), "test": lambda r, g, b: b > 170 and r < 150, "amount": 2},   # chest gem
    {"view": "front", "box": (24, 30, 3, 30), "test": lambda r, g, b: r > 225 and g > 215 and b > 200, "amount": 1},  # cheeks
]
