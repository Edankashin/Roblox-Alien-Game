"""Gloomoth recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 46 rows.
A moth of painted parts: head, collar, torso, legs, antennae, two swept-back wing plates with a few bold painted patches, tassels."""
BLOCKS_TALL = 46
CHUNK = 2
CRUMBS = 6
CALM = 10
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 45, 0, 63), ("right", 0, 45, 0, 30)]
eye = lambda r, g, b: r + g + b < 220 or (b > 200 and r < 100 and g > 100)
cyan = lambda r, g, b: g > 170 and b > 200 and r < 160
yellow = lambda r, g, b: r > 220 and g > 160 and b < 130
pink = lambda r, g, b: r > 230 and g < 120 and b > 180
lilac = lambda r, g, b: r > 190 and g > 150 and b > 225
white = lambda r, g, b: r > 225 and g > 215 and b > 230
P = "#9658E6"
V = []
def wing(c0, c1):
    return [
        {"view": "front", "box": (6, 36, c0, c1), "span": (26, 30), "span_to": (20, 25), "inflate": 0.5, "paint": P},
        {"view": "front", "box": (6, 36, c0, c1), "span": (26, 30), "span_to": (20, 25), "inflate": 0.5, "paint": "#E87AD8", "test": pink},
        {"view": "front", "box": (6, 36, c0, c1), "span": (26, 30), "span_to": (20, 25), "inflate": 0.5, "paint": "#F5C842", "test": yellow},
        {"view": "front", "box": (6, 36, c0, c1), "span": (26, 30), "span_to": (20, 25), "inflate": 0.5, "paint": "#3FD8F2", "test": cyan},
    ]
VOLUMES = [
    {"view": "front", "box": (0, 9, 17, 29), "span": (8, 15), "outside": True, "paint": "#C98AF0"},      # antenna left
    {"view": "front", "box": (0, 9, 35, 46), "span": (8, 15), "outside": True, "paint": "#C98AF0"},      # antenna right
    {"view": "right", "box": (16, 36, 1, 21), "span": (22, 42), "inflate": 1, "paint": "#8A4FD8"},       # torso
    {"view": "right", "box": (16, 27, 1, 21), "span": (21, 43), "inflate": 1, "paint": "#F4EAFA"},       # collar
] + wing(0, 26) + wing(38, 63) + [
    {"view": "right", "box": (5, 18, 0, 15), "span": (24, 40), "inflate": 1, "paint": "#E9DAF6", "keep": eye},   # head, larger and forward
    {"view": "right", "box": (34, 45, 6, 14), "span": (24, 30), "inflate": 0.4, "paint": "#F0E4F8"},       # front legs
    {"view": "right", "box": (34, 45, 6, 14), "span": (34, 40), "inflate": 0.4, "paint": "#F0E4F8"},
    {"view": "right", "box": (34, 45, 17, 27), "span": (24, 30), "inflate": 0.4, "paint": "#F0E4F8"},      # back legs
    {"view": "right", "box": (34, 45, 17, 27), "span": (34, 40), "inflate": 0.4, "paint": "#F0E4F8"},
    {"view": "right", "box": (43, 45, 6, 14), "span": (24, 30), "paint": "#7A3FD0"},                       # feet
    {"view": "right", "box": (43, 45, 6, 14), "span": (34, 40), "paint": "#7A3FD0"},
    {"view": "right", "box": (43, 45, 17, 27), "span": (24, 30), "paint": "#7A3FD0"},
    {"view": "right", "box": (43, 45, 17, 27), "span": (34, 40), "paint": "#7A3FD0"},
]
def tas(fc, rc, r0, h, col):
    return {"c": (fc, rc, r0 + h / 2), "r": (1.9, 1.9, h / 2), "p": 2.6, "paint": True, "colour": col, "outside": True}
SHAPES = [tas(4, 22, 31, 6, "#E87AD8"), tas(8, 22, 34, 6, "#4FD6F0"), tas(15, 22, 37, 7, "#E87AD8"),
          tas(59, 22, 31, 6, "#E87AD8"), tas(54, 22, 33, 6, "#4FD6F0"), tas(49, 22, 37, 7, "#E87AD8")]
SHAPES += [{"c": (28.5, 3, 13), "r": (1.8, 1.5, 2.2), "p": 2.6, "paint": True, "colour": "#1E8CF0", "outside": True},
           {"c": (36.5, 3, 13), "r": (1.8, 1.5, 2.2), "p": 2.6, "paint": True, "colour": "#1E8CF0", "outside": True},
           {"c": (28.5, 2, 13), "r": (0.9, 0.8, 1.2), "p": 2.6, "paint": True, "colour": "#1A1A5A", "outside": True},
           {"c": (36.5, 2, 13), "r": (0.9, 0.8, 1.2), "p": 2.6, "paint": True, "colour": "#1A1A5A", "outside": True}]
FINE = 4
PAINT = False
CALM = 0
