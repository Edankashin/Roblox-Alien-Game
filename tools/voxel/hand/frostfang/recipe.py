"""Frostfang recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 50 rows.
A sabre-toothed ice beast: head, muzzle, ears, torso, four legs, two tusks, tail and one volume per crystal spike."""
BLOCKS_TALL = 50
COLOURS = 72
CHUNK = 2
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 49, 0, 41), ("right", 0, 49, 0, 71)]
NOT_CRYSTAL = lambda r, g, b: (g - r) < 18
EAR = lambda r, g, b: g < r - 15
VOLUMES = [
    {"view": "right", "box": (24, 40, 10, 26), "span": (8, 33), "inflate": 0.7, "test": NOT_CRYSTAL},   # head below the crystals
    {"view": "right", "box": (24, 40, 0, 9), "span": (12, 29), "inflate": 0.5},                          # muzzle
    {"view": "right", "box": (2, 12, 22, 34), "span": (9, 14), "span_to": (8, 16), "inflate": 0.5, "outside": True, "test": EAR},    # ear, alien's right
    {"view": "right", "box": (2, 12, 22, 34), "span": (27, 32), "span_to": (25, 33), "inflate": 0.5, "outside": True, "test": EAR},  # ear, alien's left
    {"view": "right", "box": (21, 46, 14, 58), "span": (8, 33), "span_to": (12, 29), "along": "cols", "inflate": 0.8},   # torso, narrowing to the hips
    {"view": "right", "box": (32, 45, 56, 71), "span": (15, 26), "span_to": (18, 23), "along": "cols", "inflate": 1},    # tail
    {"view": "right", "box": (25, 34, 58, 71), "span": (17, 24), "span_to": (20, 21), "along": "cols", "outside": True, "inflate": 1},   # tail spike
    {"view": "right", "box": (32, 40, 0, 7), "span": (12, 16)},                        # tusk left
    {"view": "right", "box": (32, 40, 0, 7), "span": (25, 29)},                        # tusk right
    # crystal spikes: tip row first (narrow, leaning), base row last (wide)
    {"view": "right", "box": (11, 22, 11, 17), "span": (13, 15), "span_to": (9, 20), "outside": True},
    {"view": "right", "box": (7, 22, 18, 24), "span": (28, 30), "span_to": (11, 30), "outside": True},
    {"view": "right", "box": (2, 22, 25, 31), "span": (15, 17), "span_to": (9, 32), "outside": True},
    {"view": "right", "box": (0, 20, 32, 38), "span": (28, 30), "span_to": (11, 30), "outside": True},
    {"view": "right", "box": (3, 20, 39, 45), "span": (7, 9), "span_to": (10, 29), "outside": True},
    {"view": "right", "box": (13, 22, 46, 52), "span": (26, 28), "span_to": (12, 28), "outside": True},
    {"view": "right", "box": (19, 30, 53, 59), "span": (14, 16), "span_to": (14, 26), "outside": True},
    {"view": "right", "box": (44, 49, 12, 26), "span": (5, 15), "inflate": 0.4},       # front legs
    {"view": "right", "box": (44, 49, 12, 26), "span": (26, 36), "inflate": 0.4},
    {"view": "right", "box": (44, 49, 38, 53), "span": (6, 15), "inflate": 0.4},       # back legs
    {"view": "right", "box": (44, 49, 38, 53), "span": (26, 35), "inflate": 0.4},
]
