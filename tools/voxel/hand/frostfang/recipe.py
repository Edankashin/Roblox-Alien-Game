"""Frostfang recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 50 rows.
A sabre-toothed ice beast: head with ruff, torso, four legs, two tusks, tail and a crest of crystals are volumes."""
BLOCKS_TALL = 50
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 49, 0, 41), ("right", 0, 49, 0, 71)]
VOLUMES = [
    {"view": "right", "box": (19, 40, 10, 26), "span": (6, 35), "inflate": 0.6},       # head and ruff
    {"view": "right", "box": (21, 40, 0, 9), "span": (11, 30), "inflate": 0.5},        # muzzle
    {"view": "right", "box": (21, 46, 14, 58), "span": (9, 32), "inflate": 0.8},       # torso
    {"view": "right", "box": (31, 45, 56, 71), "span": (16, 25), "inflate": 1},        # tail
    {"view": "right", "box": (32, 40, 0, 7), "span": (12, 16)},                        # tusk left
    {"view": "right", "box": (32, 40, 0, 7), "span": (25, 29)},                        # tusk right
    {"view": "right", "box": (0, 20, 11, 56), "span": (15, 26), "outside": True, "inflate": 1},      # crystal crest
    {"view": "right", "box": (44, 49, 12, 26), "span": (5, 15), "inflate": 0.4},       # front legs
    {"view": "right", "box": (44, 49, 12, 26), "span": (26, 36), "inflate": 0.4},
    {"view": "right", "box": (44, 49, 38, 53), "span": (7, 15), "inflate": 0.4},       # back legs
    {"view": "right", "box": (44, 49, 38, 53), "span": (26, 34), "inflate": 0.4},
]
