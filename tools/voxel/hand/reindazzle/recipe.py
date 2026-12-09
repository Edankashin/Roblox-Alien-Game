"""Reindazzle recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A creature of parts: base trimmed, head, nose, ears, antlers, cloud puffs, fluff collar, torso, tail and legs are VOLUMES."""
BLOCKS_TALL = 60
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 44), ("right", 0, 59, 0, 48)]
VOLUMES = [
    {"view": "right", "box": (15, 34, 8, 29), "span": (11, 33)},      # head
    {"view": "right", "box": (25, 32, 0, 8), "span": (19, 24)},       # red nose
    {"view": "front", "box": (17, 25, 0, 13), "span": (11, 18)},      # left ear, thin
    {"view": "front", "box": (17, 25, 31, 44), "span": (11, 18)},     # right ear
    {"view": "front", "box": (0, 14, 7, 37), "span": (21, 25), "outside": True},       # antlers
    {"view": "right", "box": (35, 47, 6, 26), "span": (13, 31)},       # fluff collar
    {"view": "right", "box": (36, 49, 18, 48), "span": (14, 30)},     # torso, narrower than the collar
    {"view": "right", "box": (32, 36, 39, 48), "span": (15, 29)},     # tail puff
    {"view": "right", "box": (50, 59, 16, 24), "span": (13, 20)},     # front legs
    {"view": "right", "box": (50, 59, 16, 24), "span": (25, 32)},
    {"view": "right", "box": (50, 59, 35, 43), "span": (13, 20)},     # back legs
    {"view": "right", "box": (50, 59, 35, 43), "span": (25, 32)},
]
SHAPES = [{"c": (3, 13, 11), "r": (3.2, 3.2, 3), "p": 2.3}, {"c": (41, 13, 11), "r": (3.2, 3.2, 3), "p": 2.3}]   # snow-cloud puffs
