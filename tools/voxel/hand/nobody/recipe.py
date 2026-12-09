"""Nobody recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 48 rows.
A round void body with a gold-framed hood (the base keeps it) and a thin pink orbit ring. The board shows the ring only as
stubs at the sides, which would make slabs, so they are trimmed and the ring is built whole as a RING."""
BLOCKS_TALL = 48
ROUND = 2.5
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 47, 0, 8), ("front", 0, 47, 47, 55), ("right", 28, 36, 0, 8), ("right", 14, 22, 36, 39)]
RINGS = [{"c": (27.5, 23, 24), "r": (27, 20), "tilt": 16, "dip": 22, "t": 1.0, "colour": "#E870F2"}]
FINE = 4
