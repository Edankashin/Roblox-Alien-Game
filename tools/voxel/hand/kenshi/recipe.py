"""Kenshi recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 88 rows.
A samurai beetle of painted parts: curved gold horns, antennae with knobs, a red kabuto helmet with a crest, a cream face (STAMP),
side plates, a domed red shell with gold trim, two leaf wings, six dark legs with gold bands, two red tassels."""
BLOCKS_TALL = 88
CHUNK = 3
CRUMBS = 3
CALM = 12
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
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
SHAPES = [
    {"c": (40.5, 29.5, 13), "r": (3.6, 3.6, 3.6), "p": 3, "paint": True, "colour": GOLD, "outside": True},
    {"c": (61, 29.5, 13), "r": (3.6, 3.6, 3.6), "p": 3, "paint": True, "colour": GOLD, "outside": True},
    # wings: three flattened leaves stepping outward and down on each side
    {"c": (24, 80, 49), "r": (6, 30, 2.5), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (14, 76, 55), "r": (6, 27, 2.3), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (5, 72, 60), "r": (5, 20, 2), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (77, 80, 49), "r": (6, 30, 2.5), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (87, 76, 55), "r": (6, 27, 2.3), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (96, 72, 60), "r": (5, 20, 2), "p": 2.6, "paint": True, "colour": "#F7E6B4", "outside": True},
    {"c": (21.8, 80, 47.0), "r": (0.6, 28, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (24, 80, 47.0), "r": (0.6, 28, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (26.2, 80, 47.0), "r": (0.6, 28, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (74.8, 80, 47.0), "r": (0.6, 28, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (77, 80, 47.0), "r": (0.6, 28, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (79.2, 80, 47.0), "r": (0.6, 28, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (11.8, 76, 53.0), "r": (0.6, 25, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (14, 76, 53.0), "r": (0.6, 25, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (16.2, 76, 53.0), "r": (0.6, 25, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (84.8, 76, 53.0), "r": (0.6, 25, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (87, 76, 53.0), "r": (0.6, 25, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (89.2, 76, 53.0), "r": (0.6, 25, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (2.8, 72, 58.0), "r": (0.6, 18, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (5, 72, 58.0), "r": (0.6, 18, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (7.2, 72, 58.0), "r": (0.6, 18, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (93.8, 72, 58.0), "r": (0.6, 18, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (96, 72, 58.0), "r": (0.6, 18, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    {"c": (98.2, 72, 58.0), "r": (0.6, 18, 0.9), "p": 4, "paint": True, "colour": "#E0A826"},
    # dark mask wraps round the head flank beside each eye (the side views painted cream there); paint inside the head, no new triangles
    {"c": (34.5, 7, 59.5), "r": (2.2, 5, 5.2), "p": 4, "paint": True, "colour": "#2B2128"},
    {"c": (66.5, 7, 59.5), "r": (2.2, 5, 5.2), "p": 4, "paint": True, "colour": "#2B2128"},
    # tassels
    {"c": (30.5, 8, 80), "r": (2.2, 2.2, 2.2), "p": 2.6, "paint": True, "colour": GOLD, "outside": True},
    {"c": (71, 8, 80), "r": (2.2, 2.2, 2.2), "p": 2.6, "paint": True, "colour": GOLD, "outside": True},
    {"c": (30.5, 8, 70), "r": (3, 2.5, 6), "p": 2.6, "paint": True, "colour": "#D81E1E", "outside": True},
    {"c": (71, 8, 70), "r": (3, 2.5, 6), "p": 2.6, "paint": True, "colour": "#D81E1E", "outside": True},
]
def mir(p):
    return (101 - p[0], p[1], p[2])


def bars(pts, rs, colour):
    out = []
    for i in range(len(pts) - 1):
        for m in (False, True):
            a, b = pts[i], pts[i + 1]
            if m:
                a, b = mir(a), mir(b)
            out.append({"a": a, "b": b, "r": rs[i], "r_tip": rs[i + 1], "colour": colour})
    return out


SPIKES = []
# horns
SPIKES += bars([(27, 16, 38), (21, 14, 28), (21, 16, 18), (24, 20, 10), (34, 25, 2)], [5.6, 5.2, 4.6, 3.8, 2.8], GOLD)
# antennae
SPIKES += bars([(44, 29, 31), (42, 29, 22), (40, 29, 14)], [1.8, 1.8, 1.8], "#3A2C34")
# legs: (depth, hip col, knee col, foot col, foot depth)
for d, hip, knee, foot, fd in ((17, 30, 16, 6, 12), (60, 33, 24, 15, 60), (83, 30, 16, 6, 92)):
    kn_r = 60
    for m in (False, True):
        f = (lambda p: mir(p)) if m else (lambda p: p)
        SPIKES += [
            {"a": f((hip, d, 68)), "b": f((knee, d, kn_r)), "r": 5.0, "r_tip": 4.6, "colour": LEG},
            {"a": f((knee, d, kn_r)), "b": f((foot, fd, 86)), "r": 4.6, "r_tip": 3.4, "colour": LEG},
        ]
        for t in (0.08, 0.5, 0.88):
            c = (knee + (foot - knee) * t, d + (fd - d) * t, kn_r + (86 - kn_r) * t)
            if m:
                c = mir(c)
            SHAPES.append({"c": c, "r": (5.6, 5.6, 2.4), "p": 4, "paint": True, "colour": GOLD, "outside": True})
STAMP = [
    ("front", 52, 74, 33, 68),     # the face: whole mask, both eyes (right eye reaches col 65), cream muzzle
    ("front", 31, 50, 40, 58, gold),     # the crest
]
# eyes at the reference's size (7 of ~34 head cells = 0.20): black mask band, bright yellow eyes with amber lid-shade, pupil slit and shine; rows 57-63 under the helmet brim (row 56), nose cream between
_K, _Y, _O, _P, _W = "#1E1418", "#FFD21E", "#E89A10", "#5A3010", "#FFF6C8"
_EYE = ["KYYYYYK", "YWYPYYY", "YYYPYYY", "YYYPYYY", "KOOOOOK"]
_HX = {"K": _K, "Y": _Y, "O": _O, "P": _P, "W": _W}
PIXELS = [("front", r, c, _K) for r in range(57, 64) for c in list(range(35, 47)) + list(range(56, 68))]
for _i, _rw in enumerate(_EYE):
    for _j, _ch in enumerate(_rw):
        PIXELS.append(("front", 58 + _i, 38 + _j, _HX[_ch]))
        _m = _HX[{"W": "W"}.get(_ch, _ch)]
        PIXELS.append(("front", 58 + _i, 64 - _j, _m))
PIXELS = [x for x in PIXELS]
FINE = 4
SPIKES_SHARP = False  # this recipe was tuned with spikes snapped to the CHUNK blocks
# moving parts, in 88-row cells: front columns, right columns (0 = the face side), rows.
PARTS = [
    {"name": "legFR", "front": (4, 28), "right": (3, 23), "rows": (64, 89), "pivot": "top"},   # the alien's right is the viewer's left
    {"name": "legBR", "front": (4, 28), "right": (80, 98), "rows": (64, 89), "pivot": "top"},
    {"name": "legFL", "front": (76, 100), "right": (3, 23), "rows": (64, 89), "pivot": "top"},
    {"name": "legBL", "front": (76, 100), "right": (80, 98), "rows": (64, 89), "pivot": "top"},
]
