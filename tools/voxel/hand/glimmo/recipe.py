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
        ("front", 17, 24, 36, 38), ("right", 15, 28, 28, 34),
        ("front", 17, 24, 0, 3), ("front", 17, 19, 4, 5)]
VOLUMES = [
    {"view": "right", "box": (12, 13, 9, 15), "span": (17, 22), "outside": True, "paint": "#6B3410"},
]
SPIKES = [
    {"a": (19.5, 12.5, 12), "b": (19.5, 12.5, 7), "r": 1.3, "r_tip": 1.3, "colour": "#8A4A1E", "square": True},
    {"a": (19.5, 12.5, 7), "b": (19.5, 14.5, 4), "r": 1.3, "r_tip": 1.3, "colour": "#7A3E14", "square": True},
    {"a": (19.5, 14.5, 4), "b": (19.5, 19, 1.5), "r": 1.4, "r_tip": 1.4, "colour": "#8A4A1E", "square": True},
    {"a": (19.5, 19, 1.5), "b": (19.5, 25, 1.5), "r": 1.4, "r_tip": 1.4, "colour": "#6B3410", "square": True},
    {"a": (19.5, 25, 1.5), "b": (19.5, 28, 4.5), "r": 1.3, "r_tip": 1.3, "colour": "#8A4A1E", "square": True},
]
SHAPES = [
    {"c": (19.5, 30.5, 7.5), "r": (4.5, 5.5, 5.5), "p": 3.4, "paint": True, "colour": "#FFE63C", "outside": True},
    {"c": (19.5, 30.5, 7.5), "r": (4.6, 3.3, 3.3), "p": 4, "paint": True, "colour": "#FFFBE0", "outside": True},
    {"c": (36.5, 27, 17), "r": (1.5, 6, 4.5), "p": 2.6, "paint": True, "colour": "#EEF1FF", "outside": True},
    {"c": (36.5, 23, 22), "r": (1.5, 5, 4), "p": 2.6, "paint": True, "colour": "#D5DCF8", "outside": True},
]
# moving parts, in 40-row cells: front columns, right columns (0 = the face side), rows. Later entries win overlaps (the bulb hangs inside the tendril's box).
PARTS = [
    {"name": "tendril", "front": (15, 24), "right": (9, 27), "rows": (0, 15), "pivot": "bottom"},
    {"name": "bulb", "front": (14, 25), "right": (24, 34), "rows": (1, 12), "pivot": "top"},
    {"name": "wingL", "front": (34, 40), "right": (18, 34), "rows": (14, 27), "pivot": "bottom"},   # the alien's left is the viewer's right
]
