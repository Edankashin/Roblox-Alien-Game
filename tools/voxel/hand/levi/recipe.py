"""Levi recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A crystal serpent dragon of painted parts: head, neck, chest, long body, curled tail, cyan crystal feathers."""
BLOCKS_TALL = 60
CHUNK = 2
CRUMBS = 25
CALM = 14
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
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
]
eye2 = eye
STAMP = [("front", 25, 34, 4, 15, eye2), ("front", 25, 34, 28, 39, eye2)]
def eyeball(fc, sgn):
    return [{"c": (fc, 9, 29), "r": (2.4, 2.4, 1.8), "p": 2.6, "paint": True, "colour": "#F5C21A", "outside": True},
            {"c": (fc + sgn * 1.2, 8, 29), "r": (1.5, 1.5, 1.5), "p": 2.6, "paint": True, "colour": "#3FE0F5", "outside": True}]
SHAPES = eyeball(9, -1) + eyeball(33, 1)
FINE = 4
def _eye(view, r0, c0):
    Y, C, D, W, B = "#F5C21A", "#3FE8FF", "#12084A", "#FFFFFF", "#3226A8"
    g = [[B, Y, Y, Y, Y, B], [Y, C, W, C, C, Y], [Y, C, D, D, C, Y], [Y, C, D, D, C, Y], [Y, C, C, C, C, Y], [B, Y, Y, Y, Y, B]]
    return [(view, r0 + i, c0 + j, g[i][j]) for i in range(6) for j in range(6)]
PIXELS = _eye("right", 28, 10) + _eye("left", 28, 82)
PAINT = False
CALM = 0

CG = "#3FD8F2"
CP = "#A8EEFF"
def fin(x, c0, r0, x1, c1, r1, r=1.3):
    return {"a": (x, c0, r0), "b": (x1, c1, r1), "r": r, "r_tip": 0.6, "colour": CG, "colour_to": CP, "square": True}
SPIKES = [
    {"a": (15, 18, 27), "b": (13, 44, 8), "r": 1.4, "r_tip": 0.5, "colour": "#F2B418", "colour_to": "#F2B418", "square": True},
    {"a": (27, 18, 27), "b": (29, 44, 8), "r": 1.4, "r_tip": 0.5, "colour": "#F2B418", "colour_to": "#F2B418", "square": True},
    fin(21, 20, 26, 21, 38, 8, 1.7), fin(21, 28, 33, 21, 52, 16, 1.7), fin(21, 40, 37, 21, 62, 24, 1.7),
    fin(21, 54, 40, 21, 74, 30, 1.5), fin(21, 66, 42, 21, 84, 36, 1.5),
    fin(13, 24, 30, 6, 40, 14), fin(29, 24, 30, 36, 40, 14),
    fin(14, 52, 40, 7, 68, 30), fin(28, 52, 40, 35, 68, 30),
    fin(21, 100, 30, 21, 103, 14, 1.8), fin(21, 98, 20, 21, 103, 10, 1.5),
]
# moving part (decision B80 lifts Levi's cap to 5,500): the tail, cut as a box at the joint; pivot at the bottom (the root). 2,798 cubes.
PARTS = [{"name": "tail", "front": (0, 42), "right": (74, 103), "rows": (5, 38), "pivot": "bottom"}]
