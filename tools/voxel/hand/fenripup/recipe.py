"""Fenripup recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 62 rows.
A four-legged wolf made of parts: base trimmed, head, ruff, torso, tail, ears and four legs are volumes."""
BLOCKS_TALL = 62
CHUNK = 2
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 61, 0, 47), ("right", 0, 61, 0, 76)]
VOLUMES = [
    {"view": "right", "box": (5, 31, 0, 36), "span": (17, 30)},      # head, ears, horn-like crest
    {"view": "right", "box": (26, 47, 6, 34), "span": (10, 37)},      # mane and chest ruff, full width
    {"view": "right", "box": (27, 54, 30, 62), "span": (15, 32)},     # torso, narrower than the ruff
    {"view": "right", "box": (26, 50, 58, 76), "span": (19, 27)},    # curled tail and crystal spike
    {"view": "right", "box": (46, 61, 4, 36), "span": (9, 17)},      # front legs
    {"view": "right", "box": (46, 61, 4, 36), "span": (30, 38)},
    {"view": "right", "box": (46, 61, 38, 60), "span": (9, 17)},     # hind legs
    {"view": "right", "box": (46, 61, 38, 60), "span": (30, 38)},
]
