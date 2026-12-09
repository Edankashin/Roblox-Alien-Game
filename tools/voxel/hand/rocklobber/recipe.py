"""Rocklobber recipe for hullpaint.py. Creature of painted parts: orange crab body and head, thin legs, two big boulder claws, a pile of boulders on the back.
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows."""
BLOCKS_TALL = 40
CHUNK = 2
CRUMBS = 8
CALM = 12
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 61), ("right", 0, 39, 0, 47)]
orange = lambda r, g, b: r > 200 and 90 < g < 200 and b < 110 and r - b > 120
dark = lambda r, g, b: r + g + b < 220
white = lambda r, g, b: r > 205 and g > 190 and b > 140
greyd = lambda r, g, b: r < 150 and abs(r - b) < 45 and not orange(r, g, b)
face = lambda r, g, b: dark(r, g, b) or white(r, g, b)
ROCK = "#B89A90"
ROCKD = "#7E7088"
ORG = "#F28A1C"
VOLUMES = [
    # boulder pile on the back
    {"view": "front", "box": (0, 28, 13, 49), "span": (17, 44), "inflate": 1, "paint": ROCK, "mix": 0.4},
    {"view": "front", "box": (0, 28, 13, 49), "span": (17, 44), "inflate": 1, "paint": "#F5A41C", "test": orange},
    # body under the pile
    {"view": "front", "box": (29, 34, 16, 46), "span": (6, 42), "inflate": 0.5, "paint": ORG, "mix": 0.15},
    # head
    {"view": "front", "box": (18, 32, 21, 41), "span": (3, 17), "paint": ORG, "mix": 0.15},
    # legs
    {"view": "front", "box": (34, 39, 4, 57), "span": (6, 10), "paint": ORG, "mix": 0.15},
    {"view": "front", "box": (34, 39, 4, 57), "span": (22, 26), "paint": ORG, "mix": 0.15},
    {"view": "front", "box": (34, 39, 4, 57), "span": (31, 34), "paint": ORG, "mix": 0.15},
    {"view": "front", "box": (34, 39, 4, 57), "span": (41, 44), "paint": ORG, "mix": 0.15},
    {"view": "front", "box": (0, 28, 13, 49), "span": (17, 44), "inflate": 1, "paint": ROCKD, "mix": 0.3, "test": greyd},
    # claws
    {"view": "front", "box": (16, 38, 0, 18), "span": (0, 15), "inflate": 1, "paint": ROCK, "mix": 0.45},
    {"view": "front", "box": (16, 38, 43, 61), "span": (0, 15), "inflate": 1, "paint": ROCK, "mix": 0.45},
    {"view": "front", "box": (16, 38, 0, 18), "span": (0, 15), "inflate": 1, "paint": ROCKD, "mix": 0.3, "test": greyd},
    {"view": "front", "box": (16, 38, 43, 61), "span": (0, 15), "inflate": 1, "paint": ROCKD, "mix": 0.3, "test": greyd},
]
STAMP = [("front", 19, 31, 22, 40, face)]
