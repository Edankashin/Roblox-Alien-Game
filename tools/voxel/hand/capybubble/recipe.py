"""Capybubble recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A boxy capybara: the base keeps head, body, the orange on its head and the four feet. The ears stick out sideways at rows 10 to 14;
left in the base they would run the whole length of the head, so they are trimmed and put back as two small volumes."""
BLOCKS_TALL = 40
ROUND = 3.6
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 10, 14, 0, 2), ("front", 10, 14, 25, 27)]
VOLUMES = [
    {"view": "front", "box": (10, 14, 0, 4), "span": (13, 18), "carve": False},     # ear on the alien's right
    {"view": "front", "box": (10, 14, 23, 27), "span": (13, 18), "carve": False},   # ear on the alien's left
]
FINE = 4
