"""Spookum recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 36 rows.
A round pumpkin (the base keeps it) with a witch hat (disc brim shape, cone volume bending to its tip) and two thin wings."""
BLOCKS_TALL = 36
ROUND = 2.3
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 7, 0, 45), ("right", 0, 7, 0, 29),
        ("front", 14, 30, 0, 9), ("front", 14, 30, 37, 45),
        ("front", 29, 35, 10, 36), ("right", 29, 35, 0, 29)]
PURPLE = "#7A3FD0"
PINK = "#F06EC0"
VOLUMES = [
    {"view": "front", "box": (14, 30, 0, 10), "span": (11, 17), "inflate": 0.5, "carve": False},      # wing, viewer's left
    {"view": "front", "box": (14, 30, 36, 45), "span": (11, 17), "inflate": 0.5, "carve": False},     # wing, viewer's right
]
SHAPES = [
    {"c": (14, 12, 11.2), "r": (8, 10.5, 1.0), "p": 2.3, "outside": True, "paint": True, "colour": PINK},      # brim, tilted: high on the left
    {"c": (22, 13, 12.2), "r": (9, 10.5, 1.0), "p": 2.3, "outside": True, "paint": True, "colour": PINK},
    {"c": (30, 14, 13.5), "r": (9, 9.5, 1.0), "p": 2.3, "outside": True, "paint": True, "colour": PINK},      # low on the right
    {"c": (26, 15, 9.6), "r": (8.0, 7.4, 1.3), "p": 2.3, "outside": True, "paint": True, "colour": "#F0A820"},    # hatband
    {"c": (26, 15, 7.2), "r": (6.8, 6.3, 1.8), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},       # cone, stacked
    {"c": (28, 17, 4), "r": (5.5, 5, 1.8), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},
    {"c": (30, 19, 2.5), "r": (4, 4, 1.5), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},
    {"c": (33, 22, 1.5), "r": (3, 3, 1.3), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},       # bent tip
    {"c": (36, 24, 0.5), "r": (2.5, 2.5, 1.0), "p": 2.0, "outside": True, "paint": True, "colour": PURPLE},
    {"c": (26, 15, 10.6), "r": (8.4, 7.8, 1.3), "p": 2.3, "outside": True, "paint": True, "colour": "#7A3FD0"},   # dark strip under band
    {"c": (26, 15, 9.0), "r": (8.2, 7.6, 1.6), "p": 2.3, "outside": True, "paint": True, "colour": "#F5B52A", "colour_to": "#F0A820"},  # hatband, added over the cone base
    {"c": (24, 8.2, 9.2), "r": (2.4, 1.6, 1.5), "p": 3.0, "outside": True, "paint": True, "colour": "#E58A1C"},     # buckle
]
TAIL = [
    {"c": (23, 12, 29), "r": (9.0, 8.2, 2.2), "p": 2.0, "paint": True, "colour": PURPLE},
    {"c": (23, 12, 30), "r": (8.4, 7.8, 2.2), "p": 2.0, "paint": True, "colour": PURPLE},
    {"c": (23, 12, 31), "r": (7.6, 7.0, 2.2), "p": 2.0, "paint": True, "colour": PURPLE},
    {"c": (23, 12, 32), "r": (6.6, 6.2, 2.2), "p": 2.0, "paint": True, "colour": PURPLE},
    {"c": (23, 12, 33), "r": (5.4, 5.2, 2.2), "p": 2.0, "paint": True, "colour": PURPLE},
    {"c": (23, 12, 34), "r": (4.0, 4.0, 2.2), "p": 2.0, "paint": True, "colour": PURPLE},
    {"c": (23, 12, 35), "r": (2.6, 2.6, 2.2), "p": 2.0, "paint": True, "colour": PURPLE},
]
SHAPES += TAIL
SHAPES += [{"c": (18, 9, 11.0), "r": (3.2, 3.0, 3.6), "p": 4.0, "outside": True, "paint": True, "colour": "#3FB82E", "colour_to": "#6BD43C"}]   # green pumpkin stem
orange = lambda r, g, b: r > 200 and g < 210 and b < 140
FILL = [("front", 14, 30, 0, 9, "#B58CF0", orange), ("back", 14, 30, 36, 45, "#B58CF0", orange),
        ("right", 14, 30, 6, 29, "#B58CF0", lambda r, g, b: r > 200 and g < 120 and b < 90), ("left", 14, 30, 0, 23, "#B58CF0", lambda r, g, b: r > 200 and g < 120 and b < 90),
        ("front", 14, 30, 37, 45, "#E58FE8", orange), ("back", 14, 30, 0, 8, "#E58FE8", orange)]
FINE = 4
# moving parts: front columns (viewer's left = alien's right), right columns (0 = face side), rows
PARTS = [
    {"name": "armR", "front": (0, 9), "right": (0, 29), "rows": (16, 30), "pivot": "centre"},
    {"name": "armL", "front": (37, 45), "right": (0, 29), "rows": (16, 30), "pivot": "centre"},
]
