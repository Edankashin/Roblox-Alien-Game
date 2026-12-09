"""Kevin recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 32 rows.
One round eyeball (a ball SHAPE; the base is trimmed because the board's ring stubs would make slabs) with a thin tilted orbit
ring built as a RING, since the outlines only show its ends. No tentacles (owner rule)."""
BLOCKS_TALL = 32
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 31, 0, 33), ("right", 0, 31, 0, 32)]
SHAPES = [{"c": (17, 16.5, 16), "r": (14, 13.5, 14.5), "p": 2.2, "colour": "#F4EEF8"}]
RINGS = [{"c": (17, 16.5, 16), "r": (17.5, 16.5), "tilt": 18, "dip": 40, "t": 0.8, "colour": "#A45CF0"}]
iris = lambda r, g, b: b > 120 and r > 80 and g < 120 and r + g + b < 560
RELIEF = [{"view": "front", "box": (7, 25, 3, 21), "test": iris, "amount": 1}]
FINE = 4
