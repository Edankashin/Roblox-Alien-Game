"""Emberchin recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A creature of parts: a painted purple cube body, four dark legs, and flame spikes standing out in every direction as thin
outside volumes. The eyes and mouth are stamped back onto the painted face."""
BLOCKS_TALL = 60
CHUNK = 2
CRUMBS = 6
CALM = 14
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 61), ("right", 0, 59, 0, 52)]
yellowish = lambda r, g, b: r > 190 and g > 140 and b < 190
dark = lambda r, g, b: r + g + b < 150
LEG = "#2E1040"
VOLUMES = [
    # flame spikes seen from the front: top crown and the sideways ones
    {"view": "front", "box": (0, 8, 25, 36), "span": (22, 25), "outside": True},
    {"view": "front", "box": (9, 17, 16, 49), "span": (17, 29), "outside": True},
    {"view": "front", "box": (18, 27, 0, 10), "span": (22, 26), "outside": True},
    {"view": "front", "box": (18, 27, 52, 61), "span": (22, 26), "outside": True},
    {"view": "front", "box": (35, 38, 0, 10), "span": (22, 26), "outside": True},
    {"view": "front", "box": (35, 38, 52, 61), "span": (22, 26), "outside": True},
    {"view": "front", "box": (44, 50, 0, 10), "span": (22, 26), "outside": True},
    {"view": "front", "box": (44, 50, 52, 61), "span": (22, 26), "outside": True},
    # spikes sticking out of the back and low front
    {"view": "right", "box": (18, 22, 42, 52), "span": (29, 33), "outside": True},
    {"view": "right", "box": (35, 38, 45, 52), "span": (29, 33), "outside": True},
    {"view": "right", "box": (46, 50, 45, 52), "span": (29, 33), "outside": True},
    {"view": "right", "box": (44, 50, 0, 8), "span": (29, 33), "outside": True},
    # legs
    {"view": "right", "box": (50, 59, 12, 18), "span": (16, 22), "paint": LEG},
    {"view": "right", "box": (50, 59, 12, 18), "span": (39, 45), "paint": LEG},
    {"view": "right", "box": (50, 59, 30, 36), "span": (16, 22), "paint": LEG},
    {"view": "right", "box": (50, 59, 30, 36), "span": (39, 45), "paint": LEG},
    {"view": "right", "box": (16, 54, 5, 44), "span": (11, 51), "paint": "#4C1A4E"},    # body
    {"view": "front", "box": (16, 54, 11, 51), "span": (5, 44), "paint": "#4C1A4E"},    # body from the front
]
def eye(c):
    return [{"c": (c, 5, 34.5), "r": (3.8, 2.6, 6.5), "p": 4, "paint": True, "colour": "#E8B02A", "outside": True},
            {"c": (c, 2.8, 34.5), "r": (1.1, 1.2, 3.8), "p": 4, "paint": True, "colour": "#F0E08A", "outside": True}]
SHAPES = [{"c": (31, 24.5, 34.5), "r": (20.5, 20, 18.5), "p": 5, "paint": True, "colour": "#4C1A4E", "outside": True}]
SHAPES += eye(22) + eye(40)
flame = lambda r, g, b: r > 190 and b < 120
RELIEF = [{"view": "front", "box": (14, 24, 14, 52), "test": flame, "amount": 2},
          {"view": "front", "box": (40, 52, 12, 50), "test": flame, "amount": 3},
          {"view": "right", "box": (14, 26, 5, 46), "test": flame, "amount": 2},
          {"view": "right", "box": (27, 52, 6, 44), "test": lambda r, g, b: r > 190 and b < 150, "amount": 4}]
STAMP = [("front", 46, 52, 22, 38, dark)]
