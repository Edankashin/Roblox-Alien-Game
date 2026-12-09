"""Shimmerlynx recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 66 rows.
A lynx of parts: head, crystal fan on the back, chest ruff, torso, curled tail and four legs are VOLUMES."""
BLOCKS_TALL = 66
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 65, 0, 61), ("right", 0, 65, 0, 74)]
CLEAR = [("right", 64, 65, 0, 74), ("right", 64, 65, 0, 17), ("right", 64, 64, 32, 36), ("right", 64, 65, 55, 74), ("front", 64, 65, 0, 61), ("front", 64, 65, 0, 15), ("front", 64, 65, 48, 61)]   # ground shadow and claw marks
VOLUMES = [
    {"view": "right", "box": (22, 42, 2, 27), "span": (11, 50), "inflate": 0.5},       # head
    {"view": "front", "box": (0, 21, 7, 54), "span": (12, 40), "inflate": 1},      # crystal fan
    {"view": "right", "box": (30, 50, 4, 26), "span": (9, 52), "inflate": 1},         # chest ruff
    {"view": "right", "box": (36, 56, 10, 56), "span": (12, 50), "inflate": 0.6},     # torso
    {"view": "right", "box": (20, 50, 50, 74), "span": (46, 58), "inflate": 1},       # curled tail
    {"view": "right", "box": (54, 65, 12, 32), "span": (16, 30), "inflate": 0.4},     # front legs
    {"view": "right", "box": (54, 65, 12, 32), "span": (33, 47), "inflate": 0.4},
    {"view": "right", "box": (54, 65, 36, 56), "span": (16, 30), "inflate": 0.4},     # back legs
    {"view": "right", "box": (54, 65, 36, 56), "span": (33, 47), "inflate": 0.4},
]
