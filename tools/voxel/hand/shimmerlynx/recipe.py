"""Shimmerlynx recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 66 rows.
A lynx of parts: head, crystal fan on the back, chest ruff, torso, curled tail and four legs are VOLUMES."""
BLOCKS_TALL = 66
COLOURS = 56
SMOOTH = 2
CHUNK = 2
NOGREY = lambda r, g, b: not (abs(r - g) < 30 and b > r + 6 and 100 < r < 205)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 65, 0, 61), ("right", 0, 65, 0, 74)]
VOLUMES = [
    {"view": "right", "box": (22, 42, 2, 27), "span": (11, 50), "inflate": 0.5},       # head
    {"view": "front", "box": (0, 21, 7, 19), "span": (18, 28), "inflate": 1},       # crystal, left
    {"view": "front", "box": (0, 21, 20, 31), "span": (12, 32), "inflate": 1},      # crystal, centre left
    {"view": "front", "box": (0, 21, 32, 43), "span": (18, 38), "inflate": 1},      # crystal, centre right
    {"view": "front", "box": (0, 21, 44, 54), "span": (14, 26), "inflate": 1},      # crystal, right
    {"view": "front", "box": (3, 13, 19, 31), "span": (8, 16), "test": lambda r, g, b: r + g + b < 330 and b > g},    # left ear
    {"view": "front", "box": (3, 13, 32, 44), "span": (8, 16), "test": lambda r, g, b: r + g + b < 330 and b > g},    # right ear
    {"view": "right", "box": (30, 50, 4, 26), "span": (9, 52), "inflate": 0.5},         # chest ruff
    {"view": "right", "box": (36, 56, 10, 56), "span": (12, 50), "inflate": 0.6},     # torso
    {"view": "right", "box": (20, 50, 50, 74), "span": (46, 58), "inflate": 1},       # curled tail
    {"view": "right", "box": (54, 65, 12, 32), "span": (16, 30), "inflate": 0.4, "test": NOGREY},     # front legs
    {"view": "right", "box": (54, 65, 12, 32), "span": (33, 47), "inflate": 0.4, "test": NOGREY},
    {"view": "right", "box": (54, 65, 36, 56), "span": (16, 30), "inflate": 0.4, "test": NOGREY},     # back legs
    {"view": "right", "box": (54, 65, 36, 56), "span": (33, 47), "inflate": 0.4, "test": NOGREY},
]
FINE = 4
