"""Spookum recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 36 rows.
A round pumpkin (the base keeps it) with a witch hat (disc brim shape, cone volume bending to its tip) and two thin wings."""
BLOCKS_TALL = 36
ROUND = 2.3
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 7, 0, 45), ("right", 0, 7, 0, 29),
        ("front", 14, 30, 0, 9), ("front", 14, 30, 37, 45)]
PURPLE = "#7A3FD0"
VOLUMES = [
    {"view": "front", "box": (14, 30, 0, 10), "span": (11, 17), "inflate": 0.5, "carve": False},      # wing, viewer's left
    {"view": "front", "box": (14, 30, 36, 45), "span": (11, 17), "inflate": 0.5, "carve": False},     # wing, viewer's right
]
SHAPES = [
    {"c": (22, 13, 9.5), "r": (12.5, 10.5, 1.5), "p": 2.3, "outside": True, "paint": True, "colour": PURPLE},   # brim disc
    {"c": (26, 15, 7.5), "r": (7.6, 7, 1.0), "p": 2.3, "outside": True, "paint": True, "colour": "#F0A820"},    # hatband
    {"c": (26, 15, 5.5), "r": (6.8, 6.3, 1.8), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},       # cone, stacked
    {"c": (28, 17, 4), "r": (5.5, 5, 1.8), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},
    {"c": (30, 19, 2.5), "r": (4, 4, 1.5), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},
    {"c": (33, 22, 1.5), "r": (3, 3, 1.3), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},       # bent tip
    {"c": (36, 24, 0.5), "r": (2.5, 2.5, 1.0), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},
]
orange = lambda r, g, b: r > 200 and g < 210 and b < 140
FILL = [("front", 14, 30, 0, 9, "#B58CF0", orange), ("back", 14, 30, 36, 45, "#B58CF0", orange),
        ("right", 14, 30, 6, 29, "#B58CF0", lambda r, g, b: r > 200 and g < 120 and b < 90), ("left", 14, 30, 0, 23, "#B58CF0", lambda r, g, b: r > 200 and g < 120 and b < 90),
        ("front", 14, 30, 37, 45, "#E58FE8", orange), ("back", 14, 30, 0, 8, "#E58FE8", orange)]
FINE = 4
