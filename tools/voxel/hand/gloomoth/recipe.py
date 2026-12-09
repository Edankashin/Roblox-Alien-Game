"""Gloomoth recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 46 rows.
A creature of parts: base trimmed; head, fluffy torso, four legs, two thin wing plates swept back, feather antennae and tassels are volumes."""
BLOCKS_TALL = 46
CHUNK = 2
SMOOTH = 1
COLOURS = 40
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 45, 0, 63), ("right", 0, 45, 0, 30)]
VOLUMES = [
    {"view": "right", "box": (4, 17, 1, 13), "span": (27, 38), "inflate": 1},       # head
    {"view": "front", "box": (0, 9, 17, 29), "span": (8, 15), "outside": True},        # antenna left
    {"view": "front", "box": (0, 9, 35, 46), "span": (8, 15), "outside": True},        # antenna right
    {"view": "right", "box": (16, 26, 1, 21), "span": (21, 43), "inflate": 1},   # fluffy collar
    {"view": "right", "box": (27, 36, 4, 22), "span": (25, 39), "span_to": (27, 37), "inflate": 1},   # torso narrowing to hips
    {"view": "front", "box": (6, 30, 0, 26), "span": (26, 30), "span_to": (20, 25), "inflate": 0.5},     # left wing plate
    {"view": "front", "box": (6, 30, 38, 63), "span": (26, 30), "span_to": (20, 25), "inflate": 0.5},    # right wing plate
    {"view": "front", "box": (28, 45, 0, 21), "span": (19, 26), "outside": True},     # left tassels
    {"view": "front", "box": (28, 45, 43, 63), "span": (19, 26), "outside": True},    # right tassels
    {"view": "right", "box": (34, 45, 6, 14), "span": (24, 30), "inflate": 0.4},       # front legs
    {"view": "right", "box": (34, 45, 6, 14), "span": (34, 40), "inflate": 0.4},
    {"view": "right", "box": (34, 45, 17, 27), "span": (24, 30), "inflate": 0.4},      # back legs
    {"view": "right", "box": (34, 45, 17, 27), "span": (34, 40), "inflate": 0.4},
]
