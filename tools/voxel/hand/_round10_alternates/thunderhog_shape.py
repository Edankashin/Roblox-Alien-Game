"""Thunderhog recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 44 rows.
A boar of parts: snout, head, tusks, barrel body, four legs, and a fan of quills over the head, shoulders and back."""
BLOCKS_TALL = 44
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CHUNK = 2
CRUMBS = 8
TRIM = [("front", 0, 43, 0, 35), ("right", 0, 43, 0, 49)]
CLEAR = [("front", 0, 4, 0, 35), ("right", 0, 4, 0, 49)]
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
    {"view": "front", "box": (20, 27, 9, 12), "span": (7, 12), "test": white, "paint": "#F4F0E0"},   # tusk and cheek, left
    {"view": "front", "box": (20, 27, 23, 26), "span": (7, 12), "test": white, "paint": "#F4F0E0"},   # tusk and cheek, right
    {"view": "front", "box": (9, 17, 7, 28), "span": (8, 18), "test": ltblue, "paint": "#5BC8F0"},   # light-blue brow
    {"view": "right", "box": (5, 12, 10, 24), "span": (12, 23), "inflate": 0.8},   # crown with ears, board pixels
    {"view": "right", "box": (12, 27, 16, 27), "span": (28, 30), "outside": True},   # shoulder armour, near side
    {"view": "right", "box": (12, 27, 16, 27), "span": (5, 7), "outside": True},     # shoulder armour, far side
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
def sq(a, b, r, c, c2):
    return {"a": a, "b": b, "r": r, "r_tip": 1.2, "colour": c, "colour_to": c2, "square": True}
SPIKES = [
    sp((17, 26, 17), (17, 49, 10), 4.5, Y),
    sp((17, 32, 18), (17, 49, 20), 4, O),
    sp((10, 27, 18), (1, 47, 14), 4, B),
    sp((9, 33, 20), (1, 49, 24), 3.5, Y),
    sp((25, 27, 18), (34, 47, 14), 4, B),
    sp((26, 33, 20), (34, 49, 24), 3.5, Y),
    # dense mane: alternating blue and yellow, rooted along the whole back
    sp((16, 23, 16), (14, 44, 3), 3.4, Y),
    sp((19, 23, 16), (21, 44, 3), 3.4, B),
    sp((12, 25, 18), (6, 46, 9), 3.4, B),
    sp((23, 25, 18), (29, 46, 9), 3.4, B),
    sp((16, 29, 18), (14, 49, 14), 3.4, B),
    sp((19, 29, 18), (21, 49, 12), 3.4, Y),
    sp((11, 30, 20), (3, 49, 19), 3.2, Y),
    sp((24, 30, 20), (32, 49, 19), 3.2, Y),
    sp((14, 34, 21), (8, 49, 28), 3.2, B),
    sp((21, 34, 21), (27, 49, 28), 3.2, B),
    sp((17, 37, 21), (17, 49, 24), 3.2, Y),
    sp((10, 18, 18), (1, 34, 10), 3.2, B),
    sp((26, 18, 18), (34, 34, 10), 3.2, B),
    sp((9, 24, 21), (0, 42, 20), 3, Y),
    sp((27, 24, 21), (35, 42, 20), 3, Y),
    sp((17, 20, 16), (17, 42, 4), 4.5, B),
    sp((10, 21, 16), (1, 40, 6), 4.2, Y),
    sp((25, 21, 16), (34, 40, 6), 4.2, Y),
    sp((13, 19, 15), (8, 36, 2), 3.4, Y),
    sp((22, 19, 15), (27, 36, 2), 3.4, Y),
    sp((16, 21, 14), (14, 40, 0), 3.4, B),
    sp((19, 21, 14), (21, 40, 0), 3.4, Y),
    sp((12, 22, 15), (6, 40, 0), 3.6, B),
    sp((12, 26, 16), (8, 44, 3), 3.6, B),
    sp((11, 20, 14), (4, 34, 0), 3.4, B),
    sp((13, 30, 18), (9, 46, 9), 3.4, Y),
    sp((24, 22, 15), (30, 38, 0), 3.4, B),
    # tusks: cream, curving forward and up beside the snout
    sp((8, 12, 27), (7, 8, 25), 2.3, "#FFF0B8", 1.9),
    sp((7, 8, 25), (9, 5, 19), 1.9, "#FFF0B8", 0.5),
    sp((27, 12, 27), (28, 8, 25), 2.3, "#FFF0B8", 1.9),
    sp((28, 8, 25), (26, 5, 19), 1.9, "#FFF0B8", 0.5),
    # added: readable curved tusks at the snout sides, curling up and forward
    sp((10, 10, 26), (9, 5, 25), 1.7, "#FFF4CC", 1.4),
    sp((9, 5, 25), (10, 3, 21), 1.4, "#FFF4CC", 1.0),
    sp((10, 3, 21), (13, 3, 17), 1.0, "#FFF4CC", 0.3),
    sp((25, 10, 26), (26, 5, 25), 1.7, "#FFF4CC", 1.4),
    sp((26, 5, 25), (25, 3, 21), 1.4, "#FFF4CC", 1.0),
    sp((25, 3, 21), (22, 3, 17), 1.0, "#FFF4CC", 0.3),
    # added: extra swept mane spikes in the gaps, outer flanks and crown
    sp((6, 22, 18), (0, 44, 14), 3.2, Y),
    sp((29, 22, 18), (35, 44, 14), 3.2, B),
    sp((12, 20, 14), (9, 42, 0), 3.2, Y),
    sp((23, 20, 14), (26, 42, 0), 3.2, Y),
    # thick square mane prisms over the flat slabs: blue root to yellow tip, swept back and up
    sq(((17, 22, 15)), (17, 44, 3), 4.5, B, L),
    sq((12, 22, 16), (7, 46, 8), 4, B, L),
    sq((22, 22, 16), (27, 46, 8), 4, B, L),
    sq((9, 21, 15), (2, 40, 3), 3.8, Y, O),
    sq((25, 21, 15), (32, 40, 3), 3.8, Y, O),
    sq((14, 27, 19), (11, 49, 18), 3.6, Y, O),
    sq((20, 27, 19), (23, 49, 18), 3.6, Y, O),
    sq((17, 30, 21), (17, 49, 26), 3.6, B, L),
]
STAMP = [("right", 17, 25, 4, 14, lambda r, g, b: r + g + b < 150 or (r > 200 and g > 170 and b < 120) or (r > 220 and g > 220 and b > 200))]
FINE = 4
PAINT = False
CALM = 0
SPIKES_SHARP = False  # this recipe was tuned with spikes snapped to the CHUNK blocks
# moving parts: front columns (viewer's left = alien's right), right columns (0 = face side), rows
PARTS = [
    {"name": "legFR", "front": (3, 13), "right": (9, 20), "rows": (36, 45), "pivot": "top"},
    {"name": "legFL", "front": (22, 32), "right": (9, 20), "rows": (36, 45), "pivot": "top"},
    {"name": "legBR", "front": (3, 13), "right": (27, 39), "rows": (36, 45), "pivot": "top"},
    {"name": "legBL", "front": (22, 32), "right": (27, 39), "rows": (36, 45), "pivot": "top"},
]
