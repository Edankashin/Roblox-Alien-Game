"""Kenshi recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 88 rows.
A samurai beetle of painted parts: curved gold horns, antennae with knobs, a red kabuto helmet with a crest, a cream face (STAMP),
side plates, a domed red shell with gold trim, two leaf wings, six dark legs with gold bands, two red tassels."""
BLOCKS_TALL = 88
CHUNK = 3
CRUMBS = 3
CALM = 12
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 87, 0, 101), ("right", 0, 87, 0, 110)]
gold = lambda r, g, b: r > 200 and g > 140 and b < 130
wingc = lambda r, g, b: r > 200 and g > 170 and b > 120 and not (r > 200 and g > 140 and b < 100)
dark = lambda r, g, b: r + g + b < 200
tass = lambda r, g, b: r > 190 and g < 90 and b < 90
RED = "#9A1426"
GOLD = "#F2B91E"
LEG = "#3C3444"


def two(base, paintcol, test=None):
    d = dict(base)
    d["paint"] = paintcol
    if test is not None:
        d["test"] = test
    return d


def leg(c0, c1, top_l, bot_l, outer):
    """Right-view group c0..c1 as a left leg and its mirror (front col c -> 101 - c). Spans slide from top to bottom."""
    out = []
    for mir in (False, True):
        def sp(s):
            return (101 - s[1], 101 - s[0]) if mir else s
        b = {"view": "right", "box": (60, 87, c0, c1), "span": sp(top_l), "span_to": sp(bot_l), "inflate": 0.7}
        out.append(two(b, LEG))
        for r0, r1 in ((76, 78),):
            bb = dict(b); bb["box"] = (r0, r1, c0, c1)
            if top_l[0] != bot_l[0]:
                bb["span"] = sp((top_l[0] + (bot_l[0] - top_l[0]) * (r0 - 60) // 25, top_l[1] + (bot_l[1] - top_l[1]) * (r0 - 60) // 25))
                bb["span_to"] = bb["span"]
            out.append(two(bb, GOLD))
    return out


VOLUMES = [
    # underside of the body
    {"view": "right", "box": (46, 72, 28, 94), "span": (28, 73), "inflate": 1, "paint": "#4A1620"},
]
VOLUMES += leg(27, 40, (24, 34), (9, 20), True)
VOLUMES += leg(53, 66, (28, 36), (24, 32), False)
VOLUMES += leg(73, 90, (24, 34), (9, 21), True)
shell = {"view": "right", "box": (18, 63, 32, 108), "span": (22, 79), "inflate": 1}
VOLUMES += [two(shell, RED), {"view": "right", "box": (18, 63, 32, 108), "span": (49, 52), "paint": GOLD}]
# side plates (shoulder guards) of the helmet
for a, b in (((46, 66, 18, 36), (14, 38)), ((46, 66, 65, 83), (14, 38))):
    plate = {"view": "front", "box": a, "span": b, "inflate": 0.5}
    VOLUMES += [two(plate, RED)]
helm = {"view": "right", "box": (30, 56, 0, 34), "span": (26, 76), "inflate": 1}
VOLUMES += [two(helm, RED)]
VOLUMES += [{"view": "front", "box": (44, 49, 24, 77), "span": (10, 40), "inflate": 0.5, "paint": GOLD}]
head = {"view": "right", "box": (52, 72, 2, 22), "span": (33, 68), "inflate": 0.6}
VOLUMES += [two(head, "#F3E0BE")]
# horns: outside volumes sweeping back
for box in ((0, 46, 14, 38), (0, 46, 63, 87)):
    VOLUMES += [{"view": "front", "box": box, "span": (22, 28), "span_to": (8, 20), "outside": True, "paint": GOLD}]
SHAPES = [
    {"c": (44, 29.5, 27), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (57.5, 29.5, 27), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (43, 29.5, 23), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (58.5, 29.5, 23), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (42, 29.5, 19), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (59.5, 29.5, 19), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (41, 29.5, 15.5), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (60.5, 29.5, 15.5), "r": (2.4, 2.4, 2.8), "p": 2.6, "paint": True, "colour": "#3A2C34", "outside": True},
    {"c": (40.5, 29.5, 13), "r": (3.6, 3.6, 3.6), "p": 3, "paint": True, "colour": GOLD, "outside": True},
    {"c": (61, 29.5, 13), "r": (3.6, 3.6, 3.6), "p": 3, "paint": True, "colour": GOLD, "outside": True},
    # wings: three flattened leaves stepping outward and down on each side
    {"c": (24, 80, 49), "r": (6, 30, 2.5), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (14, 76, 55), "r": (6, 27, 2.3), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (5, 72, 60), "r": (5, 20, 2), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (77, 80, 49), "r": (6, 30, 2.5), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (87, 76, 55), "r": (6, 27, 2.3), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (96, 72, 60), "r": (5, 20, 2), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    # tassels
    {"c": (30.5, 8, 74), "r": (3, 2.5, 6), "p": 2.6, "paint": True, "colour": "#D81E1E", "outside": True},
    {"c": (71, 8, 74), "r": (3, 2.5, 6), "p": 2.6, "paint": True, "colour": "#D81E1E", "outside": True},
]
STAMP = [
    ("front", 52, 74, 35, 60),     # the face
    ("front", 31, 50, 40, 58, gold),     # the crest
]
FINE = 4
