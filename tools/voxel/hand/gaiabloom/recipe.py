"""Gaiabloom recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A blossom stag of painted parts: head, neck, ears, torso with a leaf mantle, four legs with gold hooves, branching antlers."""
BLOCKS_TALL = 60
CHUNK = 2
CRUMBS = 8
CALM = 12
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 46), ("right", 0, 59, 0, 45)]
pink = lambda r, g, b: r > 220 and g < 210 and b > 150 and r - g > 30
pinkS = lambda r, g, b: r > 215 and g < 215 and b > 140 and r - g > 25
green = lambda r, g, b: g > r - 5 and g > b + 45
yellow = lambda r, g, b: r > 215 and g > 170 and b < 120
eye = lambda r, g, b: r + g + b < 250 or (g > r + 40 and g > b + 40)
face = lambda r, g, b: r + g + b < 250 or (g > r + 30 and g > b + 30) or (r > 235 and g > 235 and b > 235)
CREAM = "#F4DCC4"
GREEN = "#7CC83A"
PINK = "#F5A8CC"
GOLD = "#F5C020"
BROWN = "#A9672A"

def tri(box, span, span_to=None, view="front", **kw):
    d = {"view": view, "box": box, "span": span}
    if span_to:
        d["span_to"] = span_to
    d.update(kw)
    return [
        dict(d, paint=BROWN if "paint" not in kw else kw["paint"]),
        dict(d, paint=PINK, test=pink),
        dict(d, paint=GREEN, test=green),
        dict(d, paint=GOLD, test=yellow),
    ]

def leaves(box, span, span_to=None, view="right", **kw):
    d = {"view": view, "box": box, "span": span}
    if span_to:
        d["span_to"] = span_to
    d.update(kw)
    return [dict(d, paint=GREEN, test=green), dict(d, paint=PINK, test=pink), dict(d, paint=GOLD, test=yellow)]

VOLUMES = [
    {"view": "right", "box": (30, 50, 0, 40), "span": (15, 31), "inflate": 0.8, "paint": CREAM},                 # torso
    {"view": "right", "box": (15, 36, 0, 20), "span": (18, 27), "inflate": 0.7, "paint": CREAM},                # head and neck
] + leaves((28, 49, 4, 44), (12, 34), inflate=1) + [
    {"view": "right", "box": (15, 28, 0, 20), "span": (18, 27), "inflate": 0.7, "paint": CREAM, "keep": eye},  # face keeps eyes
    {"view": "front", "box": (12, 22, 12, 17), "span": (13, 18), "inflate": 0.7, "paint": "#F7C8B8"},           # ear left
    {"view": "front", "box": (12, 22, 28, 33), "span": (13, 18), "inflate": 0.7, "paint": "#F7C8B8"},          # ear right
    {"view": "right", "box": (46, 59, 4, 10), "span": (18, 21), "inflate": 0.3, "outside": True, "paint": CREAM},      # front legs
    {"view": "right", "box": (46, 59, 4, 10), "span": (25, 28), "inflate": 0.3, "outside": True, "paint": CREAM},
    {"view": "right", "box": (46, 59, 26, 32), "span": (18, 21), "inflate": 0.3, "outside": True, "paint": CREAM},     # back legs
    {"view": "right", "box": (46, 59, 26, 32), "span": (25, 28), "inflate": 0.3, "outside": True, "paint": CREAM},
    {"view": "right", "box": (57, 59, 2, 11), "span": (17, 22), "outside": True, "paint": GOLD},                       # hooves
    {"view": "right", "box": (57, 59, 2, 11), "span": (24, 29), "outside": True, "paint": GOLD},
    {"view": "right", "box": (57, 59, 24, 34), "span": (17, 22), "outside": True, "paint": GOLD},
    {"view": "right", "box": (57, 59, 24, 34), "span": (24, 29), "outside": True, "paint": GOLD},
] + tri((0, 10, 0, 46), (26, 32), (14, 20), inflate=1, outside=True) + tri((0, 17, 10, 40), (17, 20), view='right', inflate=1, outside=True) + tri((0, 17, 10, 40), (27, 30), view='right', inflate=1, outside=True) + [
    {"view": "front", "box": (11, 22, 2, 9), "span": (21, 25), "outside": True, "paint": GREEN},                       # hanging vines
    {"view": "front", "box": (11, 22, 37, 44), "span": (21, 25), "outside": True, "paint": GREEN},
]
SHAPES = [{"c": (20, 6.5, 19.5), "r": (2, 1.5, 2), "p": 2.4, "paint": True, "colour": "#4CC230", "outside": True},
          {"c": (26, 6.5, 19.5), "r": (2, 1.5, 2), "p": 2.4, "paint": True, "colour": "#4CC230", "outside": True},
          {"c": (20, 5, 19.5), "r": (1, 1, 1.3), "p": 2.4, "paint": True, "colour": "#14260C", "outside": True},
          {"c": (26, 5, 19.5), "r": (1, 1, 1.3), "p": 2.4, "paint": True, "colour": "#14260C", "outside": True}]
def cuff(fc, rc, row):
    return [{"c": (fc, rc, row), "r": (3.2, 3.2, 2.2), "p": 2.4, "paint": True, "colour": "#7CC83A", "outside": True},
            {"c": (fc, rc - 3, row), "r": (1.3, 1, 1.3), "p": 2.4, "paint": True, "colour": "#F5C020", "outside": True}]
for fc in (19.5, 26.5):
    SHAPES += cuff(fc, 7, 51) + cuff(fc, 29, 51)
STAMP = [("front", 29, 47, 14, 32, lambda r, g, b: pinkS(r, g, b) or yellow(r, g, b) or green(r, g, b)),
         ("front", 17, 25, 17, 28, lambda r, g, b: r + g + b < 300)]
RINGS = [{"c": (23, 27, 7), "r": (9, 5), "dip": 85, "t": 0.7, "colour": "#F5D020"}]
FINE = 4
PAINT = False
CALM = 0
