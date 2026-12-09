"""Opal recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 72 rows.
A galaxy jellyfish: a kept round bell, a tilted gold ring (built as a RING), and tentacles as pillowed volumes."""
BLOCKS_TALL = 72
ROUND = 2.6
CHUNK = 2
SMOOTH = 4
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [
    ("front", 29, 41, 0, 10), ("front", 13, 40, 80, 86),
    ("front", 41, 71, 0, 18), ("front", 41, 71, 63, 86), ("front", 41, 71, 0, 86),
    ("right", 36, 41, 0, 10), ("right", 13, 35, 65, 73),
    ("right", 38, 71, 0, 17), ("right", 41, 71, 63, 73), ("right", 41, 71, 0, 73),
]
RINGS = [{"c": (43, 33, 31), "r": (41, 33), "tilt": 25, "dip": 0, "arc": (22, 186), "t": 1.0, "colour": "#F5C030"}]
VOLUMES = [
    {"view": "front", "box": (41, 71, 19, 62), "span": (22, 58), "span_to": (28, 50), "inflate": 0, "inflate_reach": 3},
    {"view": "front", "box": (41, 69, 11, 24), "span": (24, 34), "inflate": 0},
    {"view": "front", "box": (41, 69, 64, 78), "span": (40, 50), "span_to": (50, 60), "inflate": 0},
    {"view": "right", "box": (41, 69, 12, 21), "span": (22, 32), "inflate": 0},
    {"view": "right", "box": (54, 70, 23, 34), "span": (37, 49), "inflate": 0},
    {"view": "right", "box": (54, 70, 43, 53), "span": (51, 60), "inflate": 0},
    {"view": "right", "box": (41, 69, 56, 68), "span": (36, 46), "inflate": 0},
]
SPIKES = [
    {"a": (24, 29, 67), "b": (24, 29, 80), "r": 3, "r_tip": 3, "square": True, "colour": "#9fe6ff", "colour_to": "#5cd0f2"},
    {"a": (44, 49, 68), "b": (44, 49, 82), "r": 3, "r_tip": 3, "square": True, "colour": "#9fe6ff", "colour_to": "#5cd0f2"},
    {"a": (72, 55, 66), "b": (72, 55, 78), "r": 3, "r_tip": 3, "square": True, "colour": "#e8a6f5", "colour_to": "#c07ae8"},
]
FINE = 4
PARTS = [
    {"name": "tentacle1", "front": (8, 19), "right": (0, 70), "rows": (52, 90), "pivot": "top"},
    {"name": "tentacle2", "front": (20, 34), "right": (0, 70), "rows": (52, 90), "pivot": "top"},
    {"name": "tentacle3", "front": (35, 50), "right": (0, 70), "rows": (52, 90), "pivot": "top"},
    {"name": "tentacle4", "front": (53, 64), "right": (0, 70), "rows": (52, 90), "pivot": "top"},
    {"name": "tentacle5", "front": (66, 82), "right": (0, 70), "rows": (52, 90), "pivot": "top"},
]
