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
    {"view": "right", "box": (22, 40, 8, 26), "span": (9, 32), "inflate": 0.6, "test": NOT_CRYSTAL, "paint": "#ece6f6", "mix": 0.5},   # head
    {"view": "right", "box": (24, 34, 0, 9), "span": (12, 29), "inflate": 0.5, "paint": "#f0ebf6", "mix": 0.5},                          # muzzle
    {"view": "right", "box": (28, 46, 22, 58), "span": (11, 30), "span_to": (13, 28), "along": "cols", "inflate": 0.8, "test": NOT_CRYSTAL, "paint": "#a698d6", "mix": 0.5},   # long low body
    {"view": "right", "box": (32, 45, 56, 71), "span": (15, 26), "span_to": (18, 23), "along": "cols", "inflate": 1, "paint": "#7a5cc0", "mix": 0.5},    # tail
    {"view": "right", "box": (42, 49, 12, 26), "span": (7, 15), "paint": "#58b4f0", "mix": 0.4},       # front legs
    {"view": "right", "box": (42, 49, 12, 26), "span": (26, 34), "paint": "#58b4f0", "mix": 0.4},
    {"view": "right", "box": (42, 49, 38, 53), "span": (8, 15), "paint": "#58b4f0", "mix": 0.4},       # back legs
    {"view": "right", "box": (42, 49, 38, 53), "span": (26, 33), "paint": "#58b4f0", "mix": 0.4},
]
CREAM = "#f3dfae"
SPIKES = [
    {"a": (14, 3, 34), "b": (14, 1, 43), "r": 1.8, "r_tip": 0.4, "colour": CREAM},   # tusk
    {"a": (27, 3, 34), "b": (27, 1, 43), "r": 1.8, "r_tip": 0.4, "colour": CREAM},
    {"a": (20, 18, 26), "b": (19, 12, 6), "r": 2.7, "r_tip": 0.5, "colour": "#c9a8f2", "colour_to": "#8fd8ff"},
    {"a": (16, 24, 26), "b": (15, 22, 3), "r": 2.7, "r_tip": 0.5, "colour": "#9ad8ff", "colour_to": "#c9a8f2"},
    {"a": (25, 24, 26), "b": (26, 24, 5), "r": 2.7, "r_tip": 0.5, "colour": "#7fe0ff", "colour_to": "#b8b0ff"},
    {"a": (20, 30, 27), "b": (20, 34, 1), "r": 2.9, "r_tip": 0.5, "colour": "#8fd0ff", "colour_to": "#5fe8f0"},
    {"a": (14, 34, 28), "b": (13, 40, 8), "r": 2.7, "r_tip": 0.5, "colour": "#7fd8ff", "colour_to": "#c0a8f8"},
    {"a": (26, 36, 28), "b": (27, 42, 9), "r": 2.7, "r_tip": 0.5, "colour": "#7fd8ff", "colour_to": "#c0a8f8"},
    {"a": (20, 42, 28), "b": (20, 52, 7), "r": 2.9, "r_tip": 0.5, "colour": "#9ad8ff", "colour_to": "#b890f0"},
    {"a": (20, 48, 29), "b": (20, 58, 15), "r": 2.8, "r_tip": 0.5, "colour": "#7fe8d0", "colour_to": "#5fe0b0"},
    {"a": (20, 56, 30), "b": (20, 68, 24), "r": 2.4, "r_tip": 0.5, "colour": "#6fe8c8", "colour_to": "#9af0e0"},
]
FINE = 4
