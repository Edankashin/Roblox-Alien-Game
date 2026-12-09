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
    {"view": "right", "box": (21, 46, 14, 58), "span": (8, 33), "span_to": (14, 27), "along": "cols", "inflate": 0.8, "paint": "#9a86cc", "mix": 0.75},   # torso, narrowing to the hips
    {"view": "right", "box": (32, 45, 56, 71), "span": (15, 26), "span_to": (18, 23), "along": "cols", "inflate": 1},    # tail
    {"view": "right", "box": (25, 34, 58, 71), "span": (17, 24), "span_to": (20, 21), "along": "cols", "outside": True, "inflate": 1},   # tail spike
    # crystal spikes: tip row first (narrow, leaning), base row last (wide)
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
    {"a": (20, 22, 23), "b": (20, 36, 4), "r": 2.6, "r_tip": 0.5, "colour": "#b8f0ff", "colour_to": "#4fd8ff", "square": True},
    {"a": (20, 36, 23), "b": (20, 56, 3), "r": 2.8, "r_tip": 0.5, "colour": "#9fe4ff", "colour_to": "#c8a8ff", "square": True},
    {"a": (20, 50, 24), "b": (20, 72, 10), "r": 2.8, "r_tip": 0.5, "colour": "#9fe4ff", "colour_to": "#c8a8ff", "square": True},
    {"a": (12, 28, 25), "b": (5, 44, 9), "r": 2.8, "r_tip": 0.5, "colour": "#b8f0ff", "colour_to": "#4fd8ff", "square": True},
    {"a": (12, 44, 26), "b": (5, 66, 14), "r": 2.5, "r_tip": 0.5, "colour": "#8fd0ff", "colour_to": "#6fe8ff", "square": True},
    {"a": (28, 28, 25), "b": (35, 44, 9), "r": 2.8, "r_tip": 0.5, "colour": "#b8f0ff", "colour_to": "#4fd8ff", "square": True},
    {"a": (28, 44, 26), "b": (36, 66, 14), "r": 2.5, "r_tip": 0.5, "colour": "#8fd0ff", "colour_to": "#6fe8ff", "square": True},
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
