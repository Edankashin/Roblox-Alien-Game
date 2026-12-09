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

TRIM = [("front",) + box(0, 33, 0, 37), ("right",) + box(0, 33, 0, 36),
        ("front",) + box(34, 37, 0, 12), ("front",) + box(34, 37, 27, 37), ("right",) + box(34, 37, 26, 36), ("right",) + box(34, 37, 0, 8)]   # the base keeps only the legs; the bird is SHAPES
SHAPES = [
    {"c": (19.5 * S, 15 * S, 26.5 * S), "r": (5.6 * S, 12 * S, 8 * S), "p": 2.4, "colour": "#3CC6E0"},     # body
    {"c": (19.5 * S, 6.5 * S, 18 * S), "r": (4.2 * S, 5.5 * S, 5 * S), "p": 2.6, "colour": "#3CC6E0"},   # head
    {"c": (19.5 * S, 9 * S, 22 * S), "r": (4.4 * S, 5 * S, 5 * S), "p": 2.2, "colour": "#3CC6E0"},         # neck
]
VOLUMES = [
    {"view": "back", "box": box(0, 31, 12, 28), "span": span(20, 24)},                      # tail fan, middle plumes: nearer the body
    {"view": "back", "box": box(0, 31, 0, 11), "span": span(23, 26)},                       # tail fan, side feathers: a step further back
    {"view": "back", "box": box(0, 31, 29, 40), "span": span(23, 26)},
    {"view": "right", "box": box(9, 26, 12, 20), "span": span(11, 13), "carve": False},      # white wing arch, right flank
    {"view": "right", "box": box(9, 26, 12, 20), "span": span(26, 28), "carve": False},      # white wing arch, left flank
    {"view": "right", "box": box(16, 21, 0, 5), "span": span(18, 21)},                       # beak
    {"view": "right", "box": box(4, 12, 13, 16), "span": (33, 34)},                          # antennae
    {"view": "right", "box": box(4, 12, 17, 19), "span": (43, 44)},
]
white = lambda r, g, b: r > 210 and g > 210 and b > 195
yellow = lambda r, g, b: r > 200 and g > 170 and b < 120
RELIEF = [
    {"view": "back", "box": box(10, 31, 0, 40), "test": white, "amount": 3},    # medallions bulge out of the fan
    {"view": "back", "box": box(0, 31, 0, 40), "test": yellow, "amount": 1},    # yellow feather rims stand one cube proud
]
FINE = 4
