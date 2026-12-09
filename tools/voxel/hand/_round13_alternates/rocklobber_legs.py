"""Rocklobber recipe for hullpaint.py. Creature of painted parts: orange crab body and head, thin legs, two big boulder claws, a pile of boulders on the back.
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows."""
BLOCKS_TALL = 40
CHUNK = 2
CRUMBS = 8
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 61), ("right", 0, 39, 0, 47)]
orange = lambda r, g, b: r > 200 and 90 < g < 240 and b < 120 and r - b > 110
dark = lambda r, g, b: r + g + b < 170
white = lambda r, g, b: r > 205 and g > 190 and b > 140
greyd = lambda r, g, b: r < 170 and abs(r - b) < 50 and not orange(r, g, b)
moss = lambda r, g, b: g > r and g > b + 25
face = lambda r, g, b: dark(r, g, b) or white(r, g, b)
ROCK = "#B89A90"
ROCKD = "#6E6478"
ORG = "#F28A1C"
LEGS = [{"view": "front", "box": b, "span": d, "paint": ORG, "mix": 0.15}
        for d in ((5, 10), (22, 26), (31, 34), (41, 44))
        for b in ((34, 39, 13, 22), (34, 39, 38, 48), (38, 39, 6, 11), (38, 39, 50, 55))]
VOLUMES = [
    # boulder pile on the back
    {"view": "front", "box": (0, 28, 13, 49), "span": (17, 44), "inflate": 1, "paint": ROCK, "mix": 0.9},
    {"view": "front", "box": (1, 13, 24, 39), "span": (24, 34), "inflate": 1, "paint": "#F5A41C", "test": orange},
    {"view": "front", "box": (6, 17, 10, 21), "span": (26, 34), "inflate": 1, "paint": "#F58A1C", "test": orange},
    {"view": "front", "box": (9, 21, 40, 52), "span": (26, 34), "inflate": 1, "paint": "#F58A1C", "test": orange},
    # body under the pile
    {"view": "front", "box": (29, 34, 16, 46), "span": (6, 42), "inflate": 0.5, "paint": ORG, "mix": 0.15},
    # head
    {"view": "front", "box": (18, 32, 21, 41), "span": (3, 17), "paint": ORG, "mix": 0.4},
    # legs
    *LEGS,
    {"view": "front", "box": (0, 28, 13, 49), "span": (17, 44), "inflate": 1, "paint": ROCKD, "mix": 0.85, "test": greyd},
    # claws
    {"view": "front", "box": (16, 38, 0, 18), "span": (0, 15), "inflate": 1, "paint": ROCK, "mix": 0.75},
    {"view": "front", "box": (16, 38, 43, 61), "span": (0, 15), "inflate": 1, "paint": ROCK, "mix": 0.75},
    {"view": "front", "box": (16, 38, 0, 18), "span": (0, 15), "inflate": 1, "paint": ROCKD, "mix": 0.55, "test": greyd},
    {"view": "front", "box": (16, 38, 43, 61), "span": (0, 15), "inflate": 1, "paint": ROCKD, "mix": 0.55, "test": greyd},
]
SHAPES = [{"c": (c, 9, 38.5), "r": (3.2, 3.2, 4.2), "p": 4.0, "outside": True, "paint": True, "colour": "#F28A1C", "colour_to": "#E07A10"}   # thick walking legs under the body
          for c in (19, 28, 36, 57)]
SPIKES = [{"a": (ax, d, 30), "b": (bx, d, 40), "r": 3.0, "r_tip": 2.2, "square": True, "colour": "#F28A1C", "colour_to": "#E07A10"}
          for d in (13, 24, 36) for ax, bx in ((22, 6), (40, 56))]
STAMP = [("front", 19, 31, 22, 40, face)]
FILL = [("front", 19, 33, 21, 41, ORG, moss)]
FINE = 4
# moving parts, in the recipe's cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "clawR", "front": (2, 16), "right": (0, 18), "rows": (17, 40), "pivot": "top"},   # the alien's right is the viewer's left
    {"name": "clawL", "front": (46, 60), "right": (0, 18), "rows": (17, 40), "pivot": "top"},
]
