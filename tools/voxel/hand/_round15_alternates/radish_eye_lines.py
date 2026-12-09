"""Radish recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 88 rows.
Painted parts: magenta radish ball with a cream face patch and a gold belt, green leaves, a purple sun disc with gold rim and rays,
small orbs and tassels, roots."""
BLOCKS_TALL = 88
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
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
    {"view": "front", "box": (14, 30, 22, 53), "span": (29, 32), "outside": True, "test": disc},                                # starry sun disc, board's own cells
    {"view": "front", "box": (21, 45, 4, 24), "span": (6, 26), "inflate": 1, "test": leafy, "paint": "#4CB848"},       # leaf, left
    {"view": "front", "box": (21, 45, 22, 40), "span": (6, 25), "inflate": 1, "test": leafy, "paint": "#7CCB3C"},      # leaf, centre left
    {"view": "front", "box": (21, 45, 38, 52), "span": (6, 25), "inflate": 1, "test": leafy, "paint": "#5BBE45"},      # leaf, centre right
    {"view": "front", "box": (21, 45, 50, 62), "span": (6, 26), "inflate": 1, "test": leafy, "paint": "#3FA043"},      # leaf, right
    {"view": "front", "box": (24, 52, 0, 16), "span": (15, 17), "outside": True, "test": gold, "paint": "#F5C518"},   # gold arm
]
SHAPES = [
    {"c": (38.5, 20, 60.5), "r": (18.8, 15.5, 15.2), "p": 2.0, "paint": True, "colour": "#D81E7E", "outside": True},                         # radish body
    {"c": (10, 16, 32), "r": (3.2, 3.2, 3.2), "p": 2.2, "paint": True, "colour": "#C03CC0", "outside": True},           # upper orb
    {"c": (5, 16, 27), "r": (2.4, 2.4, 2.4), "p": 2.2, "paint": True, "colour": "#F5C518", "outside": True},            # arm tip
    {"c": (12, 16, 46), "r": (3.6, 3.6, 3.6), "p": 2.2, "paint": True, "colour": "#C03CC0", "outside": True},           # lower orb
    {"c": (12, 16, 46), "r": (1.6, 4.2, 1.6), "p": 2.2, "paint": True, "colour": "#F5C518", "outside": True},           # orb gold band
    {"c": (38.5, 20, 82.5), "r": (3.4, 3.2, 4.5), "p": 2.2, "paint": True, "colour": "#F4C9B4", "outside": True},      # root centre
    {"c": (59.5, 20, 68), "r": (2.4, 1.8, 3.0), "p": 1.6, "paint": True, "colour": "#F5C518", "outside": True},         # tassel right
    {"c": (17.5, 20, 68), "r": (2.4, 1.8, 3.0), "p": 1.6, "paint": True, "colour": "#F5C518", "outside": True},         # tassel left diamond
]
SPIKES = [{"a": (38.5, 20, 64), "b": (38.5, 20, 82), "r": 15, "r_tip": 1.6, "colour": "#F4B8A8"}]   # tapering root tip
SPIKES += [{"a": (36, 20, 80), "b": (30, 20, 86), "r": 1.8, "r_tip": 0.9, "colour": "#E58FC0"},
           {"a": (41, 20, 80), "b": (47, 20, 86), "r": 1.8, "r_tip": 0.9, "colour": "#E58FC0"}]
RINGS = [{"c": (38.5, 20, 58.5), "r": (18.9, 15.6), "tilt": 0, "dip": 22, "t": 1.4, "colour": "#F5C518"}]                   # gold belt
CLEAR = [("front", 46, 47, 14, 62), ("front", 48, 60, 14, 24), ("front", 48, 60, 53, 62), ("front", 61, 75, 14, 62), ("right", 46, 75, 0, 45), ("front", 59, 87, 0, 14)]
STAMP = [("front", 48, 61, 25, 52, lambda r, g, b: g > 120 or r < 120)]   # the board's serene closed-eye face
PIXELS = [("front", 54, 31, "#3A1238"), ("front", 54, 32, "#3A1238"), ("front", 54, 33, "#3A1238"), ("front", 54, 34, "#3A1238"), ("front", 54, 35, "#3A1238"), ("front", 54, 36, "#3A1238"), ("front", 55, 32, "#6E3A68"), ("front", 55, 33, "#6E3A68"), ("front", 55, 34, "#6E3A68"), ("front", 55, 35, "#6E3A68"), ("front", 53, 31, "#6E3A68"), ("front", 53, 36, "#6E3A68"), ("front", 54, 43, "#3A1238"), ("front", 54, 44, "#3A1238"), ("front", 54, 45, "#3A1238"), ("front", 54, 46, "#3A1238"), ("front", 54, 47, "#3A1238"), ("front", 54, 48, "#3A1238"), ("front", 55, 44, "#6E3A68"), ("front", 55, 45, "#6E3A68"), ("front", 55, 46, "#6E3A68"), ("front", 55, 47, "#6E3A68"), ("front", 53, 43, "#6E3A68"), ("front", 53, 48, "#6E3A68")]   # closed eyes at the reference's size: dark arc, 6 cells wide, two cells thick
FINE = 4
# moving parts: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "halo", "front": (0, 62), "right": (28, 38), "rows": (0, 31), "pivot": "centre"},   # the thin sun disc behind the crown
    {"name": "legR", "front": (30, 38), "right": (14, 26), "rows": (80, 88), "pivot": "top"},
    {"name": "legL", "front": (39, 50), "right": (14, 26), "rows": (80, 88), "pivot": "top"},
    {"name": "pendant", "front": (0, 13), "right": (0, 40), "rows": (25, 53), "pivot": "top"},   # the berry vine hanging at the alien's right
]
