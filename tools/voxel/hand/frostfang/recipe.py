"""Frostfang recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 50 rows.
A sabre-toothed ice beast: head, muzzle, ears, torso, four legs, two tusks, tail and one volume per crystal spike."""
BLOCKS_TALL = 50
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 49, 0, 41), ("right", 0, 49, 0, 71)]
NOT_CRYSTAL = lambda r, g, b: (g - r) < 18
EAR = lambda r, g, b: g < r - 15
VOLUMES = [
    {"view": "right", "box": (24, 40, 10, 26), "span": (8, 33), "inflate": 0.7, "test": NOT_CRYSTAL, "paint": "#e8e4f4", "mix": 0.65},   # head below the crystals
    {"view": "right", "box": (24, 40, 0, 9), "span": (12, 29), "inflate": 0.5},                          # muzzle
    {"view": "right", "box": (2, 12, 22, 34), "span": (9, 14), "span_to": (8, 16), "inflate": 0.5, "outside": True, "test": EAR},    # ear, alien's right
    {"view": "right", "box": (2, 12, 22, 34), "span": (27, 32), "span_to": (25, 33), "inflate": 0.5, "outside": True, "test": EAR},  # ear, alien's left
    {"view": "right", "box": (21, 46, 14, 58), "span": (8, 33), "span_to": (14, 27), "along": "cols", "inflate": 0.8, "paint": "#9a86cc", "mix": 0.75},   # torso, narrowing to the hips
    {"view": "right", "box": (32, 45, 56, 71), "span": (15, 26), "span_to": (18, 23), "along": "cols", "inflate": 1},    # tail
    {"view": "right", "box": (25, 34, 58, 71), "span": (17, 24), "span_to": (20, 21), "along": "cols", "outside": True, "inflate": 1},   # tail spike
    # crystal spikes: tip row first (narrow, leaning), base row last (wide)
    {"view": "right", "box": (15, 22, 11, 17), "span": (13, 15), "span_to": (9, 20), "outside": True},
    {"view": "right", "box": (14, 22, 18, 24), "span": (29, 31), "span_to": (10, 31), "outside": True},
    {"view": "right", "box": (14, 22, 25, 31), "span": (13, 15), "span_to": (9, 32), "outside": True},
    {"view": "right", "box": (14, 20, 32, 38), "span": (29, 31), "span_to": (10, 31), "outside": True},
    {"view": "right", "box": (14, 20, 39, 45), "span": (7, 9), "span_to": (10, 29), "outside": True},
    {"view": "right", "box": (15, 22, 46, 52), "span": (26, 28), "span_to": (12, 28), "outside": True},
    {"view": "right", "box": (19, 30, 53, 59), "span": (14, 16), "span_to": (14, 26), "outside": True},
    {"view": "right", "box": (44, 49, 12, 26), "span": (5, 15), "inflate": 0.4},       # front legs
    {"view": "right", "box": (44, 49, 12, 26), "span": (26, 36), "inflate": 0.4},
    {"view": "right", "box": (44, 49, 38, 53), "span": (6, 15), "inflate": 0.4},       # back legs
    {"view": "right", "box": (44, 49, 38, 53), "span": (26, 35), "inflate": 0.4},
]
FINE = 4
CHUNK = 2
SPIKES = [
    {"a": (13, 5, 31), "b": (13, 1, 44), "r": 1.7, "r_tip": 0.6, "colour": "#ecd08e", "colour_to": "#fff0c4", "square": True},   # tusk
    {"a": (28, 5, 31), "b": (28, 1, 44), "r": 1.7, "r_tip": 0.6, "colour": "#ecd08e", "colour_to": "#fff0c4", "square": True},
    {"a": (16, 20, 18), "b": (14, 28, 1), "r": 3.8, "r_tip": 1.0, "colour": "#4fc8ff", "colour_to": "#bdeeff", "square": True},   # tall crystal spikes, leaning back
    {"a": (22, 28, 18), "b": (24, 38, 0), "r": 4.2, "r_tip": 1.0, "colour": "#38b8f0", "colour_to": "#c9a8ff", "square": True},
    {"a": (18, 36, 18), "b": (16, 47, 3), "r": 3.4, "r_tip": 0.8, "colour": "#8fa0ff", "colour_to": "#b8f0ff", "square": True},
    {"a": (24, 44, 18), "b": (26, 56, 6), "r": 3.0, "r_tip": 0.8, "colour": "#45d0e8", "colour_to": "#c8f8f0", "square": True},
    {"a": (20, 20, 20), "b": (21, 12, 7), "r": 2.6, "r_tip": 0.7, "colour": "#58b8ff", "colour_to": "#d0f0ff", "square": True},
    {"a": (22, 50, 16), "b": (21, 58, 8), "r": 2.5, "r_tip": 0.7, "colour": "#a8c8ff", "colour_to": "#7ff0ff", "square": True},
]
STAMP = [("front", 22, 38, 3, 38, lambda r, g, b: (r + g + b < 200) or (r > 200 and g < 160 and b > 120))]
# moving parts, in 50-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "legFR", "front": (5, 18), "right": (10, 31), "rows": (45, 51), "pivot": "top"},   # the alien's right is the viewer's left
    {"name": "legFL", "front": (25, 40), "right": (10, 31), "rows": (45, 51), "pivot": "top"},
    {"name": "legBR", "front": (5, 18), "right": (36, 55), "rows": (45, 51), "pivot": "top"},
    {"name": "legBL", "front": (25, 40), "right": (36, 55), "rows": (45, 51), "pivot": "top"},
    {"name": "tailR", "front": (0, 42), "right": (57, 74), "rows": (31, 47), "pivot": "centre"},
    {"name": "tuskR", "front": (8, 17), "right": (0, 9), "rows": (30, 47), "pivot": "top"},
    {"name": "tuskL", "front": (22, 31), "right": (0, 9), "rows": (30, 47), "pivot": "top"},
]
