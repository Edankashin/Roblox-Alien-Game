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
VOLUMES = [
    {"view": "right", "box": (10, 40, 0, 60), "span": (18, 34), "inflate": 1, "paint": "#E6E4F8", "test": pale, "mix": 0.3},
    {"view": "right", "box": (10, 40, 0, 60), "span": (18, 34), "inflate": 1, "test": lambda r, g, b: not pale(r, g, b)},
    {"view": "front", "box": (14, 42, 0, 14), "span": (20, 32), "inflate": 1},
    {"view": "front", "box": (14, 42, 38, 52), "span": (20, 32), "inflate": 1},
    {"view": "right", "box": (41, 71, 26, 108), "span": (20, 32), "inflate": 1},
    {"view": "right", "box": (20, 40, 80, 108), "span": (20, 32), "inflate": 1},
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
_stray = lambda r, g, b: (r + g + b < 420) or (b > r + 70 and r < 200)  # eye pupils and brow blue that the side views paint onto the head's flank
FILL = [("right", 25, 30, 10, 17, "#E6E4F8", _stray), ("left", 25, 30, 10, 17, "#E6E4F8", _stray)]
PIXELS = [("front", r, c, "#1B2468") for r, c in [(27, 20), (27, 21), (27, 22), (28, 20), (28, 22), (29, 21),
                                                   (27, 30), (27, 31), (27, 32), (28, 30), (28, 32), (29, 31)]]
import math
_ring = [(58 + 7 * math.cos(math.radians(a)), 65.5 + 5 * math.sin(math.radians(a))) for a in range(0, 361, 45)]
for _i in range(len(_ring) - 1):
    SPIKES.append(bar((26, round(_ring[_i][0]), round(_ring[_i][1])), (26, round(_ring[_i + 1][0]), round(_ring[_i + 1][1])), 1.1, 1.1, gold))
SPIKES += [bar((26, 66 + 4 * k, 64), (26 + (k - 1) * 3, 70 + 4 * k, 71), 1.4, 0.5, "#4D8CF0", "#9CC8FF") for k in range(3)]
_cl = "#E6E4F8"
SHAPES = [
    {"c": (26, 26, 65), "r": (11, 9, 4.5), "p": 2.4, "paint": True, "colour": _cl, "outside": True},
    {"c": (26, 41, 67), "r": (10, 8, 4), "p": 2.4, "paint": True, "colour": "#D6D2F0", "outside": True},
    {"c": (26, 81, 61), "r": (10, 8, 4), "p": 2.4, "paint": True, "colour": _cl, "outside": True},
    {"c": (26, 96, 59), "r": (10, 9, 5), "p": 2.4, "paint": True, "colour": "#D6D2F0", "outside": True},
    {"c": (26, 11, 49), "r": (7.5, 7, 8), "p": 2.2, "paint": True, "colour": "#FFF3A8", "outside": True},
]
FINE = 4
PAINT = False
CALM = 0
NO_GREEN = True  # owner rule: Sora has no green anywhere
# moving parts, in 72-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "hornR", "front": (10, 25), "right": (0, 110), "rows": (0, 11), "pivot": "bottom"},    # the alien's right is the viewer's left
    {"name": "hornL", "front": (27, 42), "right": (0, 110), "rows": (0, 11), "pivot": "bottom"},
    {"name": "pearl", "front": (15, 34), "right": (0, 19), "rows": (45, 58), "pivot": "centre"},
]
