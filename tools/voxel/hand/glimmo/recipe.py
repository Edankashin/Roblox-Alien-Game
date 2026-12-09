"""Glimmo recipe for hullpaint.py: first pass from batch.py (outline, big-block body, cell colours; no relief or volumes yet).
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows (pitch guess [(40, 0.194, 20.5), (44, 0.149, 18.6)])."""
BLOCKS_TALL = 40
ROUND = 2.8
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
TRIM = [("front", 0, 13, 0, 38), ("right", 0, 13, 0, 34),
        ("front", 17, 24, 36, 38), ("right", 15, 28, 28, 34)]
VOLUMES = [
    {"view": "right", "box": (3, 13, 9, 16), "span": (18, 21), "outside": True, "paint": "#8A4A1E"},
    {"view": "right", "box": (0, 3, 13, 25), "span": (18, 21), "outside": True, "paint": "#8A4A1E"},
    {"view": "right", "box": (3, 5, 21, 26), "span": (18, 21), "outside": True, "paint": "#8A4A1E"},
]
SHAPES = [
    {"c": (19.5, 26.5, 8), "r": (5, 4.5, 5), "p": 3, "paint": True, "colour": "#FFE63C", "outside": True},
    {"c": (19.5, 26.5, 8), "r": (3, 4.5, 2.8), "p": 4, "paint": True, "colour": "#FFFBE0", "outside": True},
    {"c": (34, 24.5, 19.5), "r": (3, 5, 6), "p": 2.8, "paint": True, "colour": "#E0E7FF", "outside": True},
]
# moving parts, in 40-row cells: front columns, right columns (0 = the face side), rows. Later entries win overlaps (the bulb hangs inside the tendril's box).
PARTS = [
    {"name": "tendril", "front": (15, 24), "right": (6, 28), "rows": (0, 15), "pivot": "bottom"},
    {"name": "bulb", "front": (11, 27), "right": (22, 34), "rows": (4, 14), "pivot": "top"},
    {"name": "wingL", "front": (31, 40), "right": (20, 33), "rows": (13, 25), "pivot": "bottom"},   # the alien's left is the viewer's right
]
