"""Fenripup recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 62 rows.
A four-legged wolf made of parts: base trimmed; snout, head, ruff, torso, tail, legs and paws are separate inflated volumes."""
BLOCKS_TALL = 62
CHUNK = 2
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 61, 0, 47), ("right", 0, 61, 0, 76)]
VOLUMES = [
    {"view": "right", "box": (22, 32, 0, 14), "span": (20, 27), "inflate": 0.6},                   # snout
    {"view": "right", "box": (5, 31, 6, 36), "span": (14, 33), "inflate": 1, "inflate_reach": 5},  # head, ears, crest
    {"view": "right", "box": (26, 47, 8, 36), "span": (10, 37), "inflate": 1, "inflate_reach": 6},  # ruff
    {"view": "right", "box": (27, 54, 28, 60), "span": (13, 34), "inflate": 1, "inflate_reach": 5},  # torso, longer
    {"view": "right", "box": (28, 47, 60, 76), "span": (21, 27), "outside": True},                    # curled tail
    {"view": "right", "box": (46, 55, 6, 36), "span": (9, 17), "inflate": 0.5},                    # legs
    {"view": "right", "box": (46, 55, 6, 36), "span": (30, 38), "inflate": 0.5},
    {"view": "right", "box": (46, 55, 38, 58), "span": (10, 17), "inflate": 0.5},
    {"view": "right", "box": (46, 55, 38, 58), "span": (30, 37), "inflate": 0.5},
    {"view": "right", "box": (56, 61, 4, 36), "span": (8, 18), "inflate": 0.6},                    # big pale paws
    {"view": "right", "box": (56, 61, 4, 36), "span": (29, 39), "inflate": 0.6},
    {"view": "right", "box": (56, 61, 38, 60), "span": (8, 18), "inflate": 0.6},
    {"view": "right", "box": (56, 61, 38, 60), "span": (29, 39), "inflate": 0.6},
]
RELIEF = [{"view": "right", "box": (28, 42, 44, 62), "test": lambda r, g, b: b > 190 and r < 170 and g > 140, "amount": 1}]   # rune disc on the flank
