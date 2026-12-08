"""Zapfinch recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive, measured on
the 42-row map and doubled (S) to the board's own block size.
The front and right outlines include the tail fan, so the base keeps only the bird (TRIM) and the fan, wing plates, beak and
antennae are VOLUMES with their own depth."""
S = 2
BLOCKS_TALL = 42 * S
ROUND = 2.5
CHUNK = 2
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)

def box(r0, r1, c0, c1):
    return (r0 * S, r1 * S + S - 1, c0 * S, c1 * S + S - 1)

def span(a, b):
    return (a * S, b * S + S - 1)

TRIM = [("front",) + box(0, 14, 0, 37), ("front",) + box(15, 33, 0, 12), ("front",) + box(15, 33, 27, 37),
        ("right",) + box(0, 13, 0, 36), ("right",) + box(14, 34, 27, 36)]
VOLUMES = [
    {"view": "back", "box": box(0, 31, 0, 40), "span": span(22, 25)},                       # tail fan: a thin upright disc behind the body
    {"view": "right", "box": box(9, 26, 12, 20), "span": span(11, 12), "carve": False},      # wing plate, right flank
    {"view": "right", "box": box(9, 26, 12, 20), "span": span(27, 28), "carve": False},      # wing plate, left flank
    {"view": "right", "box": box(16, 21, 0, 5), "span": span(18, 21)},                       # beak
    {"view": "right", "box": box(4, 12, 13, 16), "span": (33, 34)},                          # antennae
    {"view": "right", "box": box(4, 12, 17, 19), "span": (43, 44)},
]
