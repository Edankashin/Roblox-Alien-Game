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
    {"view": "right", "box": box(19, 28, 9, 36), "span": sp(6, 21), "inflate": 0.5},   # torso
    {"view": "right", "box": box(20, 28, 4, 15), "span": sp(4, 23), "inflate": 1,
     "test": lambda r, g, b: r > 200 and g > 185 and b > 165},                          # chest wool, a little deeper
    {"view": "right", "box": box(13, 22, 32, 41), "span": sp(11, 15), "inflate": 1},   # tail
    {"view": "right", "box": box(24, 33, 12, 20), "span": sp(5, 10), "inflate": 0.3},  # front legs
    {"view": "right", "box": box(24, 33, 12, 20), "span": sp(17, 22), "inflate": 0.3},
    {"view": "right", "box": box(24, 33, 30, 38), "span": sp(5, 10), "inflate": 0.3},  # back legs
    {"view": "right", "box": box(24, 33, 30, 38), "span": sp(17, 22), "inflate": 0.3},
]
SHAPES = [
    sh(9.5, 13.5, 12, 2.5, 7, 5.5),        # left horn: a flat curled disc beside the head
    sh(18, 13.5, 12, 2.5, 7, 5.5),         # right horn
    sh(14, 30, 8.5, 1.2, 1.6, 6),      # charm post
    sh(14, 28, 1.5, 1.2, 10.5, 1.5),   # crossbar along the body
    sh(14, 19.5, 6, 1.5, 1.5, 3),      # charm at the front end
    sh(14, 36.5, 6, 1.5, 1.5, 3),      # charm at the back end
]
FINE = 4
