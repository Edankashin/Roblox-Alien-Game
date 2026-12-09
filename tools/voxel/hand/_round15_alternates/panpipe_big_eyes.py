"""Panpipe recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive.
68 rows: the boxes below were measured on the 34-row map and doubled by S. A goat made of parts: base trimmed, every part
its own volume; horns and the charm mobile are SHAPES (solid, cut by the outlines)."""
BLOCKS_TALL = 68
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
S = 2

def box(r0, r1, c0, c1):
    return (r0 * S, r1 * S + S - 1, c0 * S, c1 * S + S - 1)

def sp(a, b):
    return (a * S, b * S + S - 1)

def sh(fc, rc, row, rx, ry, rz, p=2.3):
    return {"c": (fc * S, rc * S, row * S), "r": (rx * S, ry * S, rz * S), "p": p}

TRIM = [("front", 0, 67, 0, 55), ("right", 0, 67, 0, 83)]
CLEAR = [("right",) + box(29, 33, 21, 30)]
VOLUMES = [
    {"view": "right", "box": box(15, 23, 0, 17), "span": sp(9, 18), "inflate": 1},      # head, narrower
    {"view": "right", "box": box(17, 28, 0, 6), "span": sp(9, 18)},                    # reed pipes: a block no wider than the muzzle
    {"view": "front", "box": box(9, 14, 0, 5), "span": sp(11, 17)},      # left ear
    {"view": "front", "box": box(9, 14, 22, 27), "span": sp(11, 17)},    # right ear
    {"view": "right", "box": box(19, 28, 9, 36), "span": (12, 54)},   # torso
    {"view": "right", "box": box(20, 28, 4, 15), "span": sp(4, 23), "inflate": 1,
     "test": lambda r, g, b: r > 200 and g > 185 and b > 165},                          # chest wool, a little deeper
    {"view": "right", "box": box(18, 23, 37, 41), "span": sp(12, 14)},   # tail
    {"view": "right", "box": box(24, 33, 12, 20), "span": sp(5, 10)},  # front legs
    {"view": "right", "box": box(24, 33, 12, 20), "span": sp(17, 26)},
    {"view": "right", "box": box(24, 33, 30, 38), "span": sp(5, 10)},  # back legs
    {"view": "right", "box": box(24, 33, 30, 38), "span": sp(17, 26)},
    {"view": "front", "box": (0, 8, 12, 49), "span": (27, 31), "outside": True},       # charm bar across the front, as the front figure draws it
    {"view": "front", "box": (9, 18, 4, 24), "span": (20, 32), "outside": True},      # left horn, face on
    {"view": "front", "box": (9, 18, 31, 51), "span": (20, 32), "outside": True},     # right horn, face on
    {"view": "front", "box": (19, 30, 3, 20), "span": (14, 34), "outside": True},     # horn lower curls and ear tops
    {"view": "front", "box": (19, 30, 35, 52), "span": (14, 34), "outside": True},
    {"view": "front", "box": (29, 37, 0, 12), "span": (22, 35)},                        # ear lower, wider
    {"view": "front", "box": (29, 45, 43, 54), "span": (22, 38)},
    {"view": "right", "box": (17, 34, 36, 47), "span": (8, 20), "outside": True},         # horn arc, side view
    {"view": "right", "box": (17, 34, 36, 47), "span": (33, 46), "outside": True},
    {"view": "right", "box": box(0, 2, 18, 39), "span": (27, 30), "outside": True},      # charm bar, clean, along the body
    {"view": "right", "box": (22, 34, 52, 80), "span": (27, 31), "outside": True},       # hanging charms
    {"view": "right", "box": box(3, 7, 18, 22), "span": (27, 30), "outside": True},      # front charm
    {"view": "right", "box": box(3, 7, 34, 38), "span": (27, 30), "outside": True},      # back charm
    {"view": "right", "box": box(3, 10, 23, 32), "span": (27, 30), "outside": True},     # centre emblem and short post
]
SHAPES = []
import math
def horn(cx, side, steps=8):
    """A ram's curl as a chain of short tapering bars: base on the head top, up and over, down the outside. side -1 = viewer's left."""
    out = []
    a0, a1 = 70.0, -245.0
    pts = []
    for k in range(steps + 1):
        a = math.radians(a0 + (a1 - a0) * k / steps)
        u, w = math.cos(a), math.sin(a)
        pts.append((cx - side * 6.5 * u, 30.0 - 8.0 * u, 21.5 + 9.0 * w))
    for k in range(steps):
        r0 = 2.8 - 1.3 * k / steps
        r1 = 2.8 - 1.3 * (k + 1) / steps
        out.append({"a": tuple(round(v, 1) for v in pts[k]), "b": tuple(round(v, 1) for v in pts[k + 1]),
                    "r": r0, "r_tip": r1, "colour": "#7b3fc4"})
    return out
def thick(cx, side):
    out = []
    for o in horn(cx, side, 8):
        o = dict(o); o["r"] = o["r"] * 1.35; o["r_tip"] = o["r_tip"] * 1.35; o["colour_to"] = "#a468e0"; o["step"] = 2
        out.append(o)
    out.append({"a": (cx, 27.0, 29.0), "b": (cx, 30.0, 26.0), "r": 4.0, "r_tip": 3.0, "colour": "#7b3fc4", "square": True})
    return out
SPIKES = horn(17, -1) + horn(37, 1) + thick(17, -1) + thick(37, 1)
FINE = 4
# face: eyes rebuilt at the reference's size (6 x 5 cells, about 0.20 of the head width), dark with one white shine
_DK = "#16131f"
PIXELS = [("front", r, c, _DK) for c0 in (16, 34) for r in range(34, 39) for c in range(c0, c0 + 6)]
PIXELS += [("front", 35, 18, "#ffffff"), ("front", 35, 36, "#ffffff")]
SHAPES = [{"c": (27.5, 4.5, 36.5), "r": (13, 2.5, 3.5), "p": 8, "outside": True}]  # flush face plate: the sloping brow put the eye rows at different depths
STAMP = [("front", 33, 39, 15, 40)]
# moving parts, in 68-row cells: front columns, right columns (0 = the face side), rows
# (the two ear rings are diagonal loops that cannot be boxed cleanly: left out)
PARTS = [
    {"name": "pipesR", "front": (27, 34), "right": (38, 78), "rows": (0, 22), "pivot": "centre"},
    {"name": "tail", "front": (20, 40), "right": (68, 82), "rows": (36, 51), "pivot": "top"},
]
