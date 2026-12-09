"""Capybubble recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A long low side-on capybara: base trimmed away; head, body, lemon block topper, ears and four legs are separate volumes."""
BLOCKS_TALL = 40
ROUND = 3.6
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 27), ("right", 0, 39, 0, 49)]
VOLUMES = [
    {"view": "right", "box": (12, 35, 0, 15), "span": (4, 23), "inflate": 0.5},        # head
    {"view": "right", "box": (12, 35, 15, 49), "span": (6, 21), "inflate": 0.5},       # body, narrower than the head
    {"view": "right", "box": (0, 9, 17, 32), "span": (7, 20), "inflate": 0.3},
    {"view": "right", "box": (10, 11, 18, 31), "span": (8, 19)},        # lemon block
    {"view": "right", "box": (36, 39, 17, 24), "span": (3, 9)},
    {"view": "right", "box": (36, 39, 17, 24), "span": (18, 24)},
    {"view": "right", "box": (36, 39, 36, 44), "span": (3, 9)},
    {"view": "right", "box": (36, 39, 36, 44), "span": (18, 24)},
]
SHAPES = [
    {"c": (4, 19, 12), "r": (2.6, 3, 2.8), "p": 3.5, "paint": True, "colour": "#8a5638", "outside": True},
    {"c": (23, 19, 12), "r": (2.6, 3, 2.8), "p": 3.5, "paint": True, "colour": "#8a5638", "outside": True},
]
FINE = 4
