"""Gloomoth recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 46 rows.
A moth of painted parts: head, collar, torso, legs, antennae, two swept-back wing plates with a few bold painted patches, tassels."""
BLOCKS_TALL = 46
CHUNK = 2
CRUMBS = 16
CALM = 10
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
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
CLEAR = [("front", 0, 9, 17, 26), ("front", 0, 9, 39, 46)]
SHAPES = [
    {"c": (25, 3, 19), "r": (2.2, 1.6, 1.8), "p": 2.4, "outside": True, "paint": True, "colour": "#FFFFFF"},
    {"c": (39, 3, 19), "r": (2.2, 1.6, 1.8), "p": 2.4, "outside": True, "paint": True, "colour": "#FFFFFF"},
    {"c": (24, 3, 22), "r": (2.2, 1.6, 1.8), "p": 2.4, "outside": True, "paint": True, "colour": "#E4D0F6"},
    {"c": (40, 3, 22), "r": (2.2, 1.6, 1.8), "p": 2.4, "outside": True, "paint": True, "colour": "#E4D0F6"},
    {"c": (26, 3, 25), "r": (2.2, 1.6, 1.8), "p": 2.4, "outside": True, "paint": True, "colour": "#F8F0FC"},
    {"c": (38, 3, 25), "r": (2.2, 1.6, 1.8), "p": 2.4, "outside": True, "paint": True, "colour": "#F8F0FC"},
    {"c": (30, 3, 27), "r": (2.2, 1.6, 1.6), "p": 2.4, "outside": True, "paint": True, "colour": "#CDB0F0"},
    {"c": (34, 3, 27), "r": (2.2, 1.6, 1.6), "p": 2.4, "outside": True, "paint": True, "colour": "#CDB0F0"},
]
def crys(fc, r0, h, c1, c2):
    return {"a": (fc, 24, r0), "b": (fc, 24, r0 + h), "r": 1.5, "r_tip": 0.3, "colour": c1, "colour_to": c2}
SPIKES = [crys(4, 28, 9, "#E87AD8", "#4FD6F0"), crys(8, 29, 9, "#4FD6F0", "#E87AD8"), crys(15, 33, 9, "#E87AD8", "#4FD6F0"),
          crys(59, 28, 9, "#E87AD8", "#4FD6F0"), crys(54, 31, 9, "#4FD6F0", "#E87AD8"), crys(49, 35, 9, "#E87AD8", "#4FD6F0")]
def ant(sx):
    f = lambda d: 32 + sx * d
    out = [{"a": (f(-4), 9, 8), "b": (f(-12), 9, 0), "r": 0.8, "r_tip": 0.4, "colour": "#B070F0", "square": True}]
    for k in range(3):
        t = k / 3.0
        bx, br = f(-5 - 2.5 * k), 6 - 2.2 * k
        out.append({"a": (bx, 9, br), "b": (bx - sx * 1.5, 9, br - 3.5), "r": 0.55, "r_tip": 0.3, "colour": "#7FE0F5", "square": True})
        out.append({"a": (bx, 9, br), "b": (bx + sx * 4, 9, br - 3), "r": 0.55, "r_tip": 0.3, "colour": "#7FE0F5", "square": True})
    return out
SPIKES += ant(-1) + ant(1)
STAMP = [("front", 8, 17, 26, 39)]
FINE = 4
PAINT = False
CALM = 0
PARTS = [
    {"name": "wingR", "front": (0, 17), "right": (0, 31), "rows": (4, 38), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "wingL", "front": (46, 64), "right": (0, 31), "rows": (4, 38), "pivot": "bottom"},
    {"name": "antennaR", "front": (20, 30), "right": (0, 31), "rows": (0, 5), "pivot": "bottom"},
    {"name": "antennaL", "front": (34, 44), "right": (0, 31), "rows": (0, 5), "pivot": "bottom"},
]
