"""Levi recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A crystal serpent dragon of painted parts: head, neck, chest, long body, curled tail, cyan crystal feathers."""
BLOCKS_TALL = 60
CHUNK = 2
CRUMBS = 25
CALM = 14
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 42), ("right", 0, 59, 0, 103)]
cyan = lambda r, g, b: g > 150 and b > 190 and r < 170
lilac = lambda r, g, b: r > 150 and g > 130 and b > 215 and g < 235
yellow = lambda r, g, b: r > 210 and g > 150 and b < 140
pink = lambda r, g, b: r > 220 and g < 140 and b > 150
eye = lambda r, g, b: r + g + b < 200 or (b > 200 and r < 120 and g > 130) or (r > 210 and g > 150 and b < 140)
DARK = "#3226A8"
VOLUMES = [
    {"view": "right", "box": (24, 43, 0, 24), "span": (13, 29), "span_to": (6, 36), "along": "cols", "inflate": 1, "paint": DARK, "keep": eye},        # head
    {"view": "right", "box": (29, 41, 0, 12), "span": (14, 28), "span_to": (11, 31), "along": "cols", "inflate": 0.8, "paint": DARK},                 # snout
    {"view": "right", "box": (28, 56, 16, 62), "span": (9, 33), "inflate": 0.8, "paint": DARK},                  # neck and chest
    {"view": "right", "box": (36, 58, 18, 60), "span": (11, 31), "inflate": 1, "paint": "#CFC3F0", "test": lilac},  # lilac chest plates
    {"view": "right", "box": (40, 59, 45, 98), "span": (12, 30), "inflate": 1, "paint": DARK},                  # body
    {"view": "right", "box": (5, 50, 74, 103), "span": (17, 25), "inflate": 1, "paint": DARK, "test": lambda r, g, b: not cyan(r, g, b)},  # tail
    {"view": "right", "box": (0, 30, 8, 60), "span": (19, 23), "outside": True, "paint": "#3FD8F2", "test": cyan},     # crest feathers centre
    {"view": "right", "box": (0, 30, 22, 60), "span": (13, 15), "span_to": (9, 11), "outside": True, "paint": "#3FD8F2", "test": cyan},     # crest left
    {"view": "right", "box": (0, 30, 22, 60), "span": (27, 29), "span_to": (31, 33), "outside": True, "paint": "#3FD8F2", "test": cyan},     # crest right
    {"view": "right", "box": (46, 59, 14, 80), "span": (12, 15), "span_to": (8, 11), "outside": True, "paint": "#3FD8F2", "test": cyan},   # lower feathers left
    {"view": "right", "box": (46, 59, 14, 80), "span": (27, 30), "span_to": (31, 34), "outside": True, "paint": "#3FD8F2", "test": cyan},   # right
    {"view": "front", "box": (3, 24, 0, 13), "span": (16, 20), "outside": True, "paint": "#3FD8F2", "test": cyan},
    {"view": "front", "box": (3, 24, 29, 42), "span": (16, 20), "outside": True, "paint": "#3FD8F2", "test": cyan},
]
eye2 = eye
STAMP = [("front", 25, 34, 4, 15, eye2), ("front", 25, 34, 28, 39, eye2)]
def eyeball(fc, sgn):
    return [{"c": (fc, 9, 29), "r": (2.4, 2.4, 2.4), "p": 2.6, "paint": True, "colour": "#F5C21A", "outside": True},
            {"c": (fc + sgn * 1.2, 8, 29), "r": (1.5, 1.5, 1.5), "p": 2.6, "paint": True, "colour": "#3FE0F5", "outside": True}]
SHAPES = eyeball(9, -1) + eyeball(33, 1)
FINE = 4
PAINT = False
CALM = 0
