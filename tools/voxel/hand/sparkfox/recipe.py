"""Sparkfox recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A fox of painted parts: orange head, torso and ears with white muzzle, cheeks, chest and paws, a cyan inner ear, four posts for
legs, and a flame tail in three overlapping layers (orange, yellow, cyan-white)."""
BLOCKS_TALL = 60
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CHUNK = 2
CRUMBS = 8
CALM = 0
TRIM = [("front", 0, 59, 0, 33), ("right", 0, 59, 0, 52)]
ORANGE, DEEP, WHITE, YELLOW, CYAN = "#F58A1F", "#E8681A", "#FBF3E6", "#FFD52E", "#7FEFF2"
dark = lambda r, g, b: r + g + b < 200
cyan = lambda r, g, b: b > 170 and r < 160
white = lambda r, g, b: r > 220 and g > 210 and b > 190 and b < 255 or (r > 235 and g > 235 and b > 235)
gold = lambda r, g, b: r > 220 and g > 170 and b < 110
yellow = lambda r, g, b: r > 235 and g > 190 and b < 150
orange = lambda r, g, b: r > 200 and 90 < g < 190 and b < 110
face = lambda r, g, b: dark(r, g, b) or cyan(r, g, b) or (r > 235 and g > 235 and b > 235)
VOLUMES = [
    # ears: one per side, leaning outward, orange with a cyan-white inner volume on the face side
    {"view": "front", "box": (0, 20, 0, 15), "span": (17, 24), "span_to": (8, 24), "inflate": 0.5, "paint": ORANGE},
    {"view": "front", "box": (0, 20, 17, 33), "span": (17, 24), "span_to": (8, 24), "inflate": 0.5, "paint": ORANGE},
    {"view": "front", "box": (2, 19, 0, 15), "span": (19, 22), "span_to": (9, 13), "test": cyan, "paint": CYAN},
    {"view": "front", "box": (2, 19, 17, 33), "span": (19, 22), "span_to": (9, 13), "test": cyan, "paint": CYAN},
    {"view": "front", "box": (4, 19, 0, 15), "span": (19, 20), "span_to": (9, 11), "test": white, "paint": WHITE},
    {"view": "front", "box": (4, 19, 17, 33), "span": (19, 20), "span_to": (9, 11), "test": white, "paint": WHITE},
    # head, muzzle and cheeks, eyes and nose kept from the board
    {"view": "right", "box": (20, 36, 0, 25), "span": (6, 26), "inflate": 0.6, "inflate_reach": 3, "paint": ORANGE, "keep": face},
    {"view": "front", "box": (24, 33, 5, 27), "span": (0, 12), "test": face, "paint": ORANGE, "keep": face},   # eyes, shine
    {"view": "front", "box": (23, 33, 5, 27), "span": (0, 14), "test": cyan, "paint": "#27C6E8"},   # iris
    {"view": "front", "box": (23, 33, 5, 27), "span": (0, 14), "test": dark, "paint": "#1A1210"},   # lids, pupils
    {"view": "front", "box": (28, 37, 2, 31), "span": (0, 14), "test": white, "paint": WHITE, "inflate": 0.4, "keep": dark},
    {"view": "right", "box": (28, 36, 0, 12), "span": (10, 22), "test": white, "paint": WHITE, "inflate": 0.6, "keep": dark},
    # torso: long and low, narrowing to the hips
    {"view": "right", "box": (36, 52, 6, 36), "span": (8, 25), "span_to": (11, 23), "along": "cols", "inflate": 0.5, "paint": DEEP},
    {"view": "front", "box": (37, 50, 8, 25), "span": (0, 12), "test": white, "paint": WHITE, "inflate": 0.4},
    {"view": "front", "box": (36, 48, 10, 23), "span": (0, 10), "test": gold, "paint": YELLOW},
    {"view": "front", "box": (36, 48, 10, 23), "span": (0, 10), "test": cyan, "paint": "#2FD6E0", "keep": cyan},
    # legs: four clean posts, white paws
    {"view": "right", "box": (51, 59, 12, 21), "span": (7, 14), "paint": DEEP},
    {"view": "right", "box": (51, 59, 12, 21), "span": (17, 25), "paint": DEEP},
    {"view": "right", "box": (51, 59, 23, 34), "span": (7, 14), "paint": DEEP},
    {"view": "right", "box": (51, 59, 23, 34), "span": (17, 25), "paint": DEEP},
    {"view": "right", "box": (57, 59, 12, 21), "span": (7, 14), "paint": WHITE},
    {"view": "right", "box": (57, 59, 12, 21), "span": (17, 25), "paint": WHITE},
    {"view": "right", "box": (57, 59, 23, 34), "span": (7, 14), "paint": WHITE},
    {"view": "right", "box": (57, 59, 23, 34), "span": (17, 25), "paint": WHITE},
    # tail: orange base, yellow middle, cyan-white tip and wisp
    {"view": "right", "box": (19, 50, 26, 52), "span": (14, 31), "inflate": 1, "inflate_reach": 3, "paint": ORANGE},
    {"view": "right", "box": (19, 50, 26, 52), "span": (16, 29), "inflate": 1, "test": yellow, "paint": YELLOW},
    {"view": "right", "box": (19, 50, 26, 52), "span": (18, 27), "inflate": 1, "test": cyan, "paint": CYAN},
]
STAMP = [("front", 18, 27, 2, 29)]
FINE = 4
PAINT = False
CALM = 0
