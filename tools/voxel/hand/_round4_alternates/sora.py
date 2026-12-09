"""Sora recipe: a serpentine sky dragon. Head with antler bars and mane, an S body, a held pearl, clouds. No green."""
BLOCKS_TALL = 72
CHUNK = 3
CRUMBS = 8
SMOOTH = 2
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 71, 0, 52), ("right", 0, 71, 0, 108)]
blue = lambda r, g, b: b > r + 50 and r < 140
cream = lambda r, g, b: r > 190 and g > 165 and b <= r and b > 120
pale = lambda r, g, b: r > 170 and g > 170 and b > r
gold = "#F2B820"
def _body(box):
    d = {"view": "right", "box": box, "span": (20, 32), "inflate": 1}
    return [
        dict(d, paint="#2342B8", test=lambda r, g, b: b > r + 40 and r < 150, mix=0.9),
        dict(d, paint="#EADFC9", test=lambda r, g, b: r > 175 and g > 150 and b > 110 and b <= r + 5, mix=0.9),
        dict(d, paint="#DCD8F2", test=lambda r, g, b: r > 150 and b > r and b > 190, mix=0.85),
    ]


VOLUMES = [
    {"view": "right", "box": (10, 40, 0, 60), "span": (18, 34), "inflate": 1, "paint": "#E6E4F8", "test": pale, "mix": 0.3},
    {"view": "right", "box": (10, 40, 0, 60), "span": (18, 34), "inflate": 1, "test": lambda r, g, b: not pale(r, g, b)},
    {"view": "front", "box": (14, 42, 0, 14), "span": (20, 32), "inflate": 1},
    {"view": "front", "box": (14, 42, 38, 52), "span": (20, 32), "inflate": 1},
    *_body((41, 71, 26, 108)),
    *_body((20, 40, 80, 108)),
]
# the loop of the S is a hole; the detached gold fin strips behind the neck become bars
CLEAR = [("right", 44, 59, 80, 97), ("right", 22, 40, 63, 79)]


def bar(a, b, r, rt, c, c2=None):
    d = {"a": a, "b": b, "r": r, "r_tip": rt, "colour": c, "square": True}
    if c2:
        d["colour_to"] = c2
    return d


def mir(p):
    return (52 - p[0], p[1], p[2])


_ant = [((20, 34, 14), (17, 40, 6), 1.9, 1.2), ((17, 40, 6), (15, 49, 0), 1.6, 0.6),
        ((19, 38, 10), (9, 41, 4), 1.4, 0.6), ((17, 41, 5), (23, 47, 1), 1.0, 0.5)]
SPIKES = []
for _a, _b, _r, _rt in _ant:
    SPIKES.append(bar(_a, _b, _r, _rt, gold, "#FFE27A"))
    SPIKES.append(bar(mir(_a), mir(_b), _r, _rt, gold, "#FFE27A"))
SPIKES += [
    bar((21, 12, 33), (12, 8, 46), 1.2, 0.5, gold), bar((31, 12, 33), (40, 8, 46), 1.2, 0.5, gold),
    bar((22, 13, 30), (14, 4, 36), 1.0, 0.5, "#2A52D0"), bar((30, 13, 30), (38, 4, 36), 1.0, 0.5, "#2A52D0"),
    bar((24, 16, 38), (22, 14, 46), 1.4, 0.6, "#F4F2FF"), bar((28, 16, 38), (30, 14, 46), 1.4, 0.6, "#F4F2FF"),
    bar((26, 63, 38), (26, 72, 25), 1.5, 0.5, gold, "#FFE27A"),
    bar((26, 82, 28), (26, 90, 21), 1.5, 0.5, gold, "#FFE27A"),
    bar((26, 94, 27), (26, 102, 21), 1.5, 0.5, gold, "#FFE27A"),
    bar((26, 103, 34), (26, 107, 52), 1.6, 0.8, gold, "#FFE27A"),
]
STAMP = [("front", 26, 41, 15, 37, lambda r, g, b: not pale(r, g, b))]
SHAPES = [
    {"c": (9, 36, 66), "r": (9, 9, 4.5), "p": 2.4, "paint": True, "colour": "#DCD8F2", "outside": True},
    {"c": (26, 11, 49), "r": (7.5, 7, 8), "p": 2.2, "paint": True, "colour": "#FFF3A8", "outside": True},
    {"c": (24, 9, 47), "r": (3.5, 3, 3.5), "p": 2.2, "paint": True, "colour": "#FFFFFF"},
    {"c": (28, 9, 51), "r": (3, 3, 3), "p": 2.2, "paint": True, "colour": "#BFF3F0"},
]
FINE = 4
PAINT = True
CALM = 0
NO_GREEN = True  # owner rule: Sora has no green anywhere
# moving parts, in 72-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "hornR", "front": (10, 25), "right": (0, 110), "rows": (0, 11), "pivot": "bottom"},    # the alien's right is the viewer's left
    {"name": "hornL", "front": (27, 42), "right": (0, 110), "rows": (0, 11), "pivot": "bottom"},
    {"name": "pearl", "front": (15, 34), "right": (0, 19), "rows": (45, 58), "pivot": "centre"},
]
