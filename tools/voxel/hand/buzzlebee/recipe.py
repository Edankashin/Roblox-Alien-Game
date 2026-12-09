"""Buzzlebee recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A boxy bee body with a satchel behind (the base keeps both), six legs (the base's runs) and two wings: side-view cells, each
with its own width; the front outline gives the V they stand in."""
BLOCKS_TALL = 40
ROUND = 3.6
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 11, 0, 27)]
VOLUMES = [
    {"view": "right", "box": (0, 14, 19, 40), "span": (2, 12)},     # wing on the alien's right
    {"view": "right", "box": (0, 14, 19, 40), "span": (15, 25)},    # wing on the alien's left
]
FINE = 4
