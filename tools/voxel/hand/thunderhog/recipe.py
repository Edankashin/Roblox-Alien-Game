"""Thunderhog recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 44 rows.
A boar of parts: snout, head, tusks, barrel body, four legs, and a fan of quills over the head, shoulders and back."""
BLOCKS_TALL = 44
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CHUNK = 2
CRUMBS = 8
TRIM = [("front", 0, 43, 0, 35), ("right", 0, 43, 0, 49)]
CLEAR = [("front", 0, 9, 0, 35), ("right", 0, 9, 0, 49)]
dark = lambda r, g, b: r + g + b < 150
eye = lambda r, g, b: r + g + b < 120
white = lambda r, g, b: r > 190 and g > 190 and b > 200 and abs(r - g) < 40
ltblue = lambda r, g, b: b > 200 and g > 150 and r < 120
mark = lambda r, g, b: r > 225 and g > 200 and b < 120
VOLUMES = [
    {"view": "right", "box": (16, 24, 0, 8), "span": (12, 23), "inflate": 0.6, "paint": "#F6D22A", "keep": dark},                 # snout
    {"view": "right", "box": (10, 34, 6, 22), "span": (7, 28), "inflate": 0.7, "paint": "#3B6BE0", "keep": lambda r, g, b: eye(r, g, b) or mark(r, g, b)},                 # head
    {"view": "right", "box": (20, 39, 8, 44), "span": (4, 31), "span_to": (9, 26), "along": "cols", "inflate": 0.6, "paint": "#2F4FC4", "keep": mark},   # body
    {"view": "front", "box": (26, 39, 8, 27), "span": (4, 22), "test": white, "paint": "#E4E0F4"},   # white chest fur
    {"view": "front", "box": (20, 27, 9, 12), "span": (7, 12), "inflate": 0.8, "test": white, "paint": "#F4F0E0"},   # tusk and cheek, left
    {"view": "front", "box": (20, 27, 23, 26), "span": (7, 12), "inflate": 0.8, "test": white, "paint": "#F4F0E0"},   # tusk and cheek, right
    {"view": "front", "box": (9, 17, 7, 28), "span": (8, 18), "test": ltblue, "paint": "#5BC8F0"},   # light-blue brow
]
SHAPES = [
    {"c": (8, 15, 39.5), "r": (3.5, 4.5, 3.5), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},    # legs
    {"c": (27, 15, 39.5), "r": (3.5, 4.5, 3.5), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},
    {"c": (8, 34, 39.5), "r": (3.5, 4.5, 3.5), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},
    {"c": (27, 34, 39.5), "r": (3.5, 4.5, 3.5), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},
    {"c": (8, 11, 41.5), "r": (3, 2.5, 1.5), "p": 3, "paint": True, "colour": "#EDEAF8", "outside": True},    # white toes
    {"c": (27, 11, 41.5), "r": (3, 2.5, 1.5), "p": 3, "paint": True, "colour": "#EDEAF8", "outside": True},
    {"c": (8, 30, 41.5), "r": (3, 2.5, 1.5), "p": 3, "paint": True, "colour": "#EDEAF8", "outside": True},
    {"c": (27, 30, 41.5), "r": (3, 2.5, 1.5), "p": 3, "paint": True, "colour": "#EDEAF8", "outside": True},
]
CLEAR2 = [("right", 40, 43, 0, 49), ("front", 40, 43, 0, 35)]
CLEAR = CLEAR + CLEAR2
Y, B, L, O, C = "#FFD92E", "#2F7BE8", "#5BC8F0", "#FF9A1F", "#F4F0E0"
def sp(a, b, r, c, rt=0.8):
    return {"a": a, "b": b, "r": r, "r_tip": rt, "colour": c}
SPIKES = [
    sp((17, 14, 14), (17, 32, 0), 4.5, Y),
    sp((17, 20, 16), (17, 42, 4), 4.5, B),
    sp((17, 26, 17), (17, 49, 10), 4.5, Y),
    sp((17, 32, 18), (17, 49, 20), 4, O),
    sp((11, 15, 14), (3, 28, 1), 4, Y),
    sp((10, 21, 16), (1, 40, 6), 4.2, Y),
    sp((10, 27, 18), (1, 47, 14), 4, B),
    sp((9, 33, 20), (1, 49, 24), 3.5, Y),
    sp((24, 15, 14), (32, 28, 1), 4, Y),
    sp((25, 21, 16), (34, 40, 6), 4.2, Y),
    sp((25, 27, 18), (34, 47, 14), 4, B),
    sp((26, 33, 20), (34, 49, 24), 3.5, Y),
    sp((14, 10, 12), (14, 14, 2), 3, B),
    sp((21, 10, 12), (21, 14, 2), 3, B),
    sp((7, 11, 27), (6, 8, 24), 2.2, C, 1.6),
    sp((6, 8, 24), (8, 6, 20), 1.8, C, 0.5),
    sp((28, 11, 27), (29, 8, 24), 2.2, C, 1.6),
    sp((29, 8, 24), (27, 6, 20), 1.8, C, 0.5),
]
FINE = 4
PAINT = False
CALM = 0
