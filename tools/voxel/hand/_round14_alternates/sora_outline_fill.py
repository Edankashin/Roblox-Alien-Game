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
    {"view": "right", "box": (6, 40, 0, 66), "span": (18, 34), "inflate": 1, "paint": "#E6E4F8", "test": pale, "mix": 0.3},
    {"view": "right", "box": (6, 40, 0, 66), "span": (18, 34), "inflate": 1, "test": lambda r, g, b: not pale(r, g, b)},
    {"view": "front", "box": (14, 42, 0, 19), "span": (21, 31), "inflate": 0.5},
    {"view": "front", "box": (14, 42, 33, 52), "span": (21, 31), "inflate": 0.5},
    # lower coils seen from the front are wider than the belly: flanks of the body tube
    {"view": "front", "box": (44, 57, 10, 17), "span": (28, 80), "inflate": 1},
    {"view": "front", "box": (44, 57, 36, 43), "span": (28, 80), "inflate": 1},
    # the two clouds at the foot of the coil
    {"view": "front", "box": (58, 71, 2, 19), "span": (22, 40), "inflate": 1, "outside": True},
    {"view": "front", "box": (58, 71, 33, 52), "span": (22, 40), "inflate": 1, "outside": True},
    # the blue mane fans at the head's sides: thin plates from the front cells alone
    {"view": "front", "box": (24, 37, 0, 12), "span": (22, 30), "outside": True},
    {"view": "front", "box": (24, 37, 41, 52), "span": (22, 30), "outside": True},
    {"view": "front", "box": (38, 46, 11, 19), "span": (22, 32), "inflate": 1},
    {"view": "front", "box": (38, 46, 34, 42), "span": (22, 32), "inflate": 1},
    {"view": "right", "box": (41, 54, 44, 66), "span": (21, 31), "outside": True},
    # the slope of the tail hump
    {"view": "right", "box": (36, 45, 66, 85), "span": (20, 32), "inflate": 1},
    # throat and chest under the jaw: the front figure narrows there, so the slab is built from the side cells alone
    {"view": "right", "box": (33, 46, 16, 41), "span": (22, 30), "outside": True},
    {"view": "right", "box": (41, 71, 26, 108), "span": (20, 32), "inflate": 1},
    {"view": "right", "box": (20, 40, 80, 108), "span": (20, 32), "inflate": 1},
]
# the loop of the S is a hole; the detached gold fin strips behind the neck become bars
CLEAR = [("right", 22, 35, 63, 79)]


def bar(a, b, r, rt, c, c2=None, step=1):
    d = {"a": a, "b": b, "r": r, "r_tip": rt, "colour": c, "square": True, "step": step}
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
    bar((21, 12, 33), (12, 8, 46), 1.2, 0.5, gold, step=2), bar((31, 12, 33), (40, 8, 46), 1.2, 0.5, gold, step=2),
    bar((22, 13, 30), (14, 4, 36), 1.0, 0.5, "#2A52D0", step=2), bar((30, 13, 30), (38, 4, 36), 1.0, 0.5, "#2A52D0", step=2),
    bar((26, 63, 38), (26, 72, 25), 1.5, 0.5, gold, "#FFE27A", step=2),
    bar((26, 82, 28), (26, 90, 21), 1.5, 0.5, gold, "#FFE27A", step=2),
    bar((26, 94, 27), (26, 102, 21), 1.5, 0.5, gold, "#FFE27A", step=2),
    bar((26, 103, 34), (26, 107, 52), 1.6, 0.8, gold, "#FFE27A", step=2),
]
STAMP = [("front", 26, 41, 15, 37, lambda r, g, b: not pale(r, g, b))]
import math
_ring = [(58 + 7 * math.cos(math.radians(a)), 65.5 + 5 * math.sin(math.radians(a))) for a in range(0, 361, 45)]
for _i in range(len(_ring) - 1):
    SPIKES.append(bar((26, round(_ring[_i][0]), round(_ring[_i][1])), (26, round(_ring[_i + 1][0]), round(_ring[_i + 1][1])), 1.1, 1.1, gold))
_cl = "#E6E4F8"
SHAPES = [
    {"c": (26, 26, 65), "r": (11, 9, 4.5), "p": 2.4, "paint": True, "colour": _cl, "outside": True},
    {"c": (26, 41, 67), "r": (10, 8, 4), "p": 2.4, "paint": True, "colour": "#D6D2F0", "outside": True},
    {"c": (26, 81, 61), "r": (10, 8, 4), "p": 2.4, "paint": True, "colour": _cl, "outside": True},
    {"c": (26, 96, 59), "r": (10, 9, 5), "p": 2.4, "paint": True, "colour": "#D6D2F0", "outside": True},
    {"c": (26, 11, 49), "r": (7.5, 7, 8), "p": 2.2, "paint": True, "colour": "#FFF3A8", "outside": True},
    {"c": (25, 11, 50), "r": (10.4, 10, 9.6), "p": 2.0, "paint": True, "colour": "#FFE98A", "outside": True},
    {"c": (22, 6, 47), "r": (7.4, 7, 7), "p": 2.0, "paint": True, "colour": "#FFF8C8", "outside": True},
    {"c": (20, 3, 45), "r": (5, 4.5, 4.5), "p": 2.0, "paint": True, "colour": "#BFF2F0", "outside": True},
    {"c": (18, 1, 43), "r": (2.2, 2, 2.2), "p": 2.0, "paint": True, "colour": "#FFFFFF", "outside": True},
]
FINE = 4
PAINT = False
CALM = 0
NO_GREEN = True  # owner rule: Sora has no green anywhere
# moving parts, in 72-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "hornR", "front": (10, 25), "right": (0, 110), "rows": (0, 11), "pivot": "bottom"},    # the alien's right is the viewer's left
    {"name": "hornL", "front": (27, 42), "right": (0, 110), "rows": (0, 11), "pivot": "bottom"},
    {"name": "pearl", "front": (15, 34), "right": (0, 21), "rows": (40, 58), "pivot": "centre"},
]
