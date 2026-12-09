"""Gaiabloom recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A slender blossom stag of parts: head, neck, torso with a leaf cape, four legs with gold hooves, ears and an antler tree of SPIKES."""
BLOCKS_TALL = 60
CHUNK = 2
CRUMBS = 8
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 46), ("right", 0, 59, 0, 45)]
CREAM = "#F4DCC4"
GREEN = "#7CC83A"
PINK = "#F5A8CC"
GOLD = "#F5C020"
BROWN = "#A9672A"
EARC = "#F7C8B8"

def leaves(box, span, span_to=None, view="right", **kw):
    d = {"view": view, "box": box, "span": span}
    if span_to:
        d["span_to"] = span_to
    d.update(kw)
    return [d]

VOLUMES = [
    {"view": "right", "box": (29, 47, 0, 44), "span": (11, 35), "inflate": 0.5},                       # torso
    {"view": "right", "box": (15, 36, 0, 20), "span": (19, 27), "inflate": 0.7},                       # head and neck
] + leaves((29, 49, 4, 44), (10, 36), inflate=0.4) + [                                                   # leaf cape
    {"view": "right", "box": (46, 59, 4, 10), "span": (19, 21), "inflate": 0.3, "outside": True},      # front legs
    {"view": "right", "box": (46, 59, 4, 10), "span": (25, 27), "inflate": 0.3, "outside": True},
    {"view": "right", "box": (46, 59, 26, 32), "span": (19, 21), "inflate": 0.3, "outside": True},     # back legs
    {"view": "right", "box": (46, 59, 26, 32), "span": (25, 27), "inflate": 0.3, "outside": True},
    {"view": "right", "box": (57, 59, 2, 11), "span": (17, 22), "outside": True, "paint": GOLD},       # hooves
    {"view": "right", "box": (57, 59, 2, 11), "span": (24, 29), "outside": True, "paint": GOLD},
    {"view": "right", "box": (57, 59, 24, 34), "span": (17, 22), "outside": True, "paint": GOLD},
    {"view": "right", "box": (57, 59, 24, 34), "span": (24, 29), "outside": True, "paint": GOLD},
    {"view": "front", "box": (3, 20, 12, 34), "span": (11, 19), "outside": True},                     # inner antler tines seen face-on
    {"view": "right", "box": (3, 21, 27, 41), "span": (3, 9), "outside": True},                        # antler beam and vines sweeping back, left side
    {"view": "right", "box": (3, 21, 27, 41), "span": (37, 43), "outside": True},
]
# TRIM drops the board's antler mass; the antlers and ears are bars. Coordinates (front col, right col, row); mirrored about col 23.
SPIKES = []
SHAPES = []
def mir(fc):
    return 46 - fc
for side in (0, 1):
    f = (lambda c: c) if side == 0 else mir
    # main beam: head top, up and out, then a long arch back and down
    SPIKES += [
        {"a": (f(19), 12, 16), "b": (f(12), 15, 10), "r": 2.0, "r_tip": 1.5, "colour": BROWN},
        {"a": (f(12), 15, 10), "b": (f(5), 22, 6), "r": 1.5, "r_tip": 1.2, "colour": BROWN},
        {"a": (f(5), 22, 6), "b": (f(1), 28, 9), "r": 1.2, "r_tip": 0.9, "colour": BROWN},
        # inner tine rising above the head
        {"a": (f(18), 13, 12), "b": (f(15), 11, 3), "r": 1.5, "r_tip": 1.0, "colour": BROWN},
        # brow tine forward
        # outer tines from the arch
        {"a": (f(10), 18, 7), "b": (f(9), 17, 1), "r": 1.4, "r_tip": 0.9, "colour": BROWN},
        {"a": (f(6), 22, 5), "b": (f(3), 24, 0), "r": 1.3, "r_tip": 0.9, "colour": BROWN},
        # mid fork off the arch, spreading wide
        {"a": (f(8), 19, 7), "b": (f(2), 17, 3), "r": 1.4, "r_tip": 0.9, "colour": BROWN},
        # hanging vine from the arch tip
        {"a": (f(3), 27, 9), "b": (f(3), 28, 17), "r": 1.4, "r_tip": 0.8, "colour": GREEN},
        {"a": (f(10), 18, 7), "b": (f(8), 14, 14), "r": 1.2, "r_tip": 0.8, "colour": GREEN},
        # ear, long and out to the side
        {"a": (f(19), 14, 21), "b": (f(10), 15, 16), "r": 2.8, "r_tip": 1.1, "colour": "#F4B4B8"},
    ]
    SHAPES += [
        {"c": (f(2), 28, 10), "r": (2.4, 2.4, 2.4), "p": 2.4, "paint": True, "colour": PINK, "outside": True},
        {"c": (f(9), 17, 2), "r": (2.4, 2.4, 2.4), "p": 2.4, "paint": True, "colour": PINK, "outside": True},
        {"c": (f(15), 11, 3), "r": (2.2, 2.2, 2.2), "p": 2.4, "paint": True, "colour": PINK, "outside": True},
        {"c": (f(4), 24, 1), "r": (2.2, 2.2, 2.2), "p": 2.4, "paint": True, "colour": PINK, "outside": True},
        {"c": (f(7), 19, 6), "r": (2.2, 2.2, 2.2), "p": 2.4, "paint": True, "colour": PINK, "outside": True},
        {"c": (f(12), 17, 10), "r": (1.8, 1.8, 1.4), "p": 2.4, "paint": True, "colour": GREEN, "outside": True},
        {"c": (f(3), 26, 6), "r": (1.8, 1.8, 1.4), "p": 2.4, "paint": True, "colour": GREEN, "outside": True},
        {"c": (f(2), 17, 3), "r": (2.2, 2.2, 2.2), "p": 2.4, "paint": True, "colour": PINK, "outside": True},
        {"c": (f(13), 14, 8), "r": (1.8, 1.8, 1.4), "p": 2.4, "paint": True, "colour": GREEN, "outside": True},
        {"c": (f(6), 21, 8), "r": (1.6, 1.6, 1.3), "p": 2.4, "paint": True, "colour": GOLD, "outside": True},
    ]
SPIKES += [{"a": (23, 12, 5), "b": t, "r": 1.2, "r_tip": 0.3, "colour": GOLD} for t in ((23, 12, 0), (23, 12, 10), (18, 12, 5), (28, 12, 5))]
def cuff(fc, rc, row):
    return [{"c": (fc, rc, row), "r": (2.2, 2.2, 1.5), "p": 2.4, "paint": True, "colour": "#7CC83A", "outside": True},
            {"c": (fc, rc - 2.4, row), "r": (1.1, 0.9, 1.1), "p": 2.4, "paint": True, "colour": "#F5C020", "outside": True}]
for fc in (19.5, 26.5):
    SHAPES += cuff(fc, 7, 51) + cuff(fc, 29, 51)
RINGS = [{"c": (23, 13, 10), "r": (10, 10), "tilt": 90, "arc": (-105, 105), "t": 2.0, "colour": "#F7E04A"}]   # halo behind the antlers, facing the side view
STAMP = [("front", 29, 47, 14, 32, lambda r, g, b: (r > 215 and g < 215 and b > 140 and r - g > 25) or (r > 215 and g > 170 and b < 120) or (g > r - 5 and g > b + 45))]
FINE = 4
PAINT = False
CALM = 0
# moving parts, in 60-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "antlerR", "front": (0, 21), "right": (5, 31), "rows": (0, 16), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "antlerL", "front": (25, 47), "right": (5, 31), "rows": (0, 16), "pivot": "bottom"},
    {"name": "earR", "front": (4, 16), "right": (8, 22), "rows": (17, 25), "pivot": "bottom"},
    {"name": "earL", "front": (30, 42), "right": (8, 22), "rows": (17, 25), "pivot": "bottom"},
    {"name": "legFR", "front": (14, 22), "right": (0, 13), "rows": (47, 61), "pivot": "top"},
    {"name": "legFL", "front": (23, 32), "right": (0, 13), "rows": (47, 61), "pivot": "top"},
    {"name": "legBR", "front": (14, 22), "right": (27, 38), "rows": (47, 61), "pivot": "top"},
    {"name": "legBL", "front": (23, 32), "right": (27, 38), "rows": (47, 61), "pivot": "top"},
    {"name": "tail", "front": (0, 50), "right": (38, 48), "rows": (40, 52), "pivot": "top"},
]
