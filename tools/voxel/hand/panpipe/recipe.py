"""Panpipe recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive.
68 rows: the boxes below were measured on the 34-row map and doubled by S. A goat made of parts: base trimmed, every part
its own volume; horns and the charm mobile are SHAPES (solid, cut by the outlines)."""
BLOCKS_TALL = 68
COLOURS = 72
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
    {"view": "front", "box": box(9, 14, 0, 5), "span": sp(11, 17), "inflate": 1},      # left ear
    {"view": "front", "box": box(9, 14, 22, 27), "span": sp(11, 17), "inflate": 1},    # right ear
    {"view": "right", "box": box(19, 28, 9, 36), "span": sp(6, 21)},   # torso
    {"view": "right", "box": box(20, 28, 4, 15), "span": sp(4, 23), "inflate": 1,
     "test": lambda r, g, b: r > 200 and g > 185 and b > 165},                          # chest wool, a little deeper
    {"view": "right", "box": box(13, 22, 32, 41), "span": sp(11, 15), "inflate": 1},   # tail
    {"view": "right", "box": box(24, 33, 12, 20), "span": sp(5, 10)},  # front legs
    {"view": "right", "box": box(24, 33, 12, 20), "span": sp(17, 22)},
    {"view": "right", "box": box(24, 33, 30, 38), "span": sp(5, 10)},  # back legs
    {"view": "right", "box": box(24, 33, 30, 38), "span": sp(17, 22)},
    {"view": "right", "box": box(0, 2, 18, 39), "span": (27, 30), "outside": True},      # charm bar, clean, along the body
    {"view": "right", "box": box(3, 7, 18, 22), "span": (27, 30), "outside": True},      # front charm
    {"view": "right", "box": box(3, 7, 34, 38), "span": (27, 30), "outside": True},      # back charm
    {"view": "right", "box": box(3, 14, 23, 32), "span": (27, 30), "outside": True},     # centre emblem and post
]
SHAPES = []
def horn(fc, side):
    return [
        {"c": (fc, 30, 30), "r": (9, 9), "tilt": 90, "t": 3.0, "colour": "#7b3fc4", "arc": (-150, 105)},
        {"c": (fc + 2 * side, 30, 30), "r": (8, 8), "tilt": 90, "t": 1.5, "colour": "#f6b81c", "arc": (-100, 75)},
    ]
RINGS = horn(19, -1) + horn(36, 1)
FINE = 4
