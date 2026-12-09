"""Radish recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 88 rows.
Painted parts: magenta radish ball with a cream face patch and a gold belt, green leaves, a purple sun disc with gold rim and rays,
small orbs and tassels, roots."""
BLOCKS_TALL = 88
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 87, 0, 62), ("right", 0, 87, 0, 45)]
green = lambda r, g, b: g > r + 15 and g > b + 15
gold = lambda r, g, b: r > 200 and g > 140 and b < 170
leafy = lambda r, g, b: (g > r + 15 and g > b + 15) or (r > 180 and g < 150)
VOLUMES = [
    {"view": "front", "box": (0, 31, 8, 58), "span": (30, 36), "outside": True, "test": gold, "paint": "#F5C518"},      # sun rim, rays, star
    {"view": "front", "box": (21, 45, 4, 24), "span": (6, 26), "inflate": 1, "test": leafy, "paint": "#4CB848"},       # leaf, left
    {"view": "front", "box": (21, 45, 22, 40), "span": (6, 25), "inflate": 1, "test": leafy, "paint": "#7CCB3C"},      # leaf, centre left
    {"view": "front", "box": (21, 45, 38, 52), "span": (6, 25), "inflate": 1, "test": leafy, "paint": "#5BBE45"},      # leaf, centre right
    {"view": "front", "box": (21, 45, 50, 62), "span": (6, 26), "inflate": 1, "test": leafy, "paint": "#3FA043"},      # leaf, right
    {"view": "front", "box": (24, 52, 0, 16), "span": (15, 17), "outside": True, "test": gold, "paint": "#F5C518"},   # gold arm
]
SHAPES = [
    {"c": (38.5, 20, 60.5), "r": (24.5, 19, 19.5), "p": 2.0, "paint": True, "colour": "#D81E7E", "outside": True},                         # radish body
    {"c": (38.5, 7, 57), "r": (12, 5, 8.5), "p": 2.2, "paint": True, "colour": "#FBE4EC", "outside": True},                              # cream face patch
    {"c": (33.5, 3, 55), "r": (2.8, 1.6, 0.7), "p": 2.5, "paint": True, "colour": "#3A1038", "outside": True},          # eye left
    {"c": (43.5, 3, 55), "r": (2.8, 1.6, 0.7), "p": 2.5, "paint": True, "colour": "#3A1038", "outside": True},          # eye right
    {"c": (38.5, 2.5, 59.5), "r": (2.4, 1.6, 0.9), "p": 2.5, "paint": True, "colour": "#8A1E5A", "outside": True},      # mouth
    {"c": (29, 3.5, 57), "r": (2.4, 1.6, 1.6), "p": 2.0, "paint": True, "colour": "#F59AB8", "outside": True},          # cheek left
    {"c": (48, 3.5, 57), "r": (2.4, 1.6, 1.6), "p": 2.0, "paint": True, "colour": "#F59AB8", "outside": True},          # cheek right
    {"c": (35, 33.5, 24), "r": (18, 3.5, 14.5), "p": 2.2, "paint": True, "colour": "#F5C518", "outside": True},    # gold sun disc
    {"c": (35, 32, 24), "r": (15, 2.5, 11.5), "p": 2.4, "paint": True, "colour": "#8E2FA8", "outside": True},    # purple sun disc
    {"c": (35, 28.5, 24), "r": (2.4, 1.0, 2.4), "p": 2.0, "paint": True, "colour": "#FFFFFF", "outside": True},           # white star
    {"c": (10, 16, 32), "r": (3.2, 3.2, 3.2), "p": 2.2, "paint": True, "colour": "#C03CC0", "outside": True},           # upper orb
    {"c": (5, 16, 27), "r": (2.4, 2.4, 2.4), "p": 2.2, "paint": True, "colour": "#F5C518", "outside": True},            # arm tip
    {"c": (12, 16, 46), "r": (3.6, 3.6, 3.6), "p": 2.2, "paint": True, "colour": "#C03CC0", "outside": True},           # lower orb
    {"c": (12, 16, 46), "r": (1.6, 4.2, 1.6), "p": 2.2, "paint": True, "colour": "#F5C518", "outside": True},           # orb gold band
    {"c": (11.5, 17, 63), "r": (2.4, 1.8, 3.0), "p": 2.0, "paint": True, "colour": "#F5C518", "outside": True},         # tassel left
    {"c": (16, 17, 74), "r": (2.4, 1.8, 3.0), "p": 2.0, "paint": True, "colour": "#F5C518", "outside": True},           # tassel left low
    {"c": (26, 18, 81), "r": (3.2, 3, 5.5), "p": 2.2, "paint": True, "colour": "#E58FC0", "outside": True},            # root
    {"c": (38.5, 20, 82.5), "r": (3.4, 3.2, 4.5), "p": 2.2, "paint": True, "colour": "#F4C9B4", "outside": True},      # root centre
    {"c": (51, 18, 81), "r": (3.2, 3, 5.5), "p": 2.2, "paint": True, "colour": "#E58FC0", "outside": True},            # root
    {"c": (59.5, 20, 68), "r": (2.4, 1.8, 3.0), "p": 2.0, "paint": True, "colour": "#F5C518", "outside": True},         # tassel right
]
SPIKES = [
    {"a": (18, 33, 22), "b": (5, 33, 22), "r": 1.0, "r_tip": 0.8, "square": True, "colour": "#F5C518", "colour_to": "#FFE680"},   # ray left
    {"a": (52, 33, 22), "b": (65, 33, 22), "r": 1.0, "r_tip": 0.8, "square": True, "colour": "#F5C518", "colour_to": "#FFE680"},  # ray right
]
RINGS = [{"c": (38.5, 20, 64), "r": (24.9, 19.4), "tilt": 0, "dip": 0, "t": 1.6, "colour": "#F5C518"}]                   # gold belt
CLEAR = [("front", 46, 75, 14, 62), ("right", 46, 75, 0, 45)]
FINE = 4
# moving parts, in the recipe's cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "halo", "front": (14, 64), "right": (29, 40), "rows": (0, 38), "pivot": "centre"},   # the thin sun disc behind the crown
    {"name": "pendant", "front": (3, 17), "right": (0, 40), "rows": (28, 53), "pivot": "top"},   # the berry vine hanging at the alien's right
    {"name": "legR", "front": (21, 31), "right": (13, 26), "rows": (81, 87), "pivot": "top"},
    {"name": "legL", "front": (47, 58), "right": (13, 26), "rows": (81, 87), "pivot": "top"},
]
