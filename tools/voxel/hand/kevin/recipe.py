"""Kevin recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 32 rows.
One round eyeball (the base, a ball) with a thin tilted orbit ring: lower-left piece passes in front, upper-right piece behind. No tentacles."""
BLOCKS_TALL = 32
ROUND = 2.0
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CRUMBS = 0
VOLUMES = [
    {"view": "front", "box": (24, 28, 0, 9), "span": (0, 3), "span_to": (5, 8), "along": "cols", "outside": True},     # ring, lower left, in front
    {"view": "front", "box": (1, 5, 27, 33), "span": (19, 23), "span_to": (28, 32), "along": "cols", "outside": True},  # ring, upper right, behind
]
iris = lambda r, g, b: b > 120 and r > 80 and g < 120 and r + g + b < 560
RELIEF = [{"view": "front", "box": (7, 25, 3, 21), "test": iris, "amount": 1}]
