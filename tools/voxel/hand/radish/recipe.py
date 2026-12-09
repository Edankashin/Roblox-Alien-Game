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
disc = lambda r, g, b: not ((g > r + 15 and g > b + 15) or (r > 180 and g < 130 and b < 150))
VOLUMES = [
    {"view": "front", "box": (0, 31, 8, 58), "span": (30, 36), "outside": True, "test": gold, "paint": "#F5C518"},      # sun rim, rays, star
    {"view": "front", "box": (14, 30, 22, 53), "span": (31, 34), "outside": True, "test": disc},                                # starry sun disc, board's own cells
    {"view": "front", "box": (21, 45, 4, 24), "span": (6, 26), "inflate": 1, "test": leafy, "paint": "#4CB848"},       # leaf, left
    {"view": "front", "box": (21, 45, 22, 40), "span": (6, 25), "inflate": 1, "test": leafy, "paint": "#7CCB3C"},      # leaf, centre left
    {"view": "front", "box": (21, 45, 38, 52), "span": (6, 25), "inflate": 1, "test": leafy, "paint": "#5BBE45"},      # leaf, centre right
    {"view": "front", "box": (21, 45, 50, 62), "span": (6, 26), "inflate": 1, "test": leafy, "paint": "#3FA043"},      # leaf, right
    {"view": "front", "box": (24, 52, 0, 16), "span": (15, 17), "outside": True, "test": gold, "paint": "#F5C518"},   # gold arm
]
SHAPES = [
    {"c": (38.5, 20, 60.5), "r": (24.5, 19, 19.5), "p": 2.0, "paint": True, "colour": "#D81E7E", "outside": True},                         # radish body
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
RINGS = [{"c": (38.5, 20, 64), "r": (24.9, 19.4), "tilt": 0, "dip": 0, "t": 1.6, "colour": "#F5C518"}]                   # gold belt
CLEAR = [("front", 46, 47, 14, 62), ("front", 48, 60, 14, 24), ("front", 48, 60, 53, 62), ("front", 61, 75, 14, 62), ("right", 46, 75, 0, 45)]
STAMP = [("front", 48, 61, 25, 52, lambda r, g, b: g > 120 or r < 120)]   # the board's serene closed-eye face
FINE = 4
