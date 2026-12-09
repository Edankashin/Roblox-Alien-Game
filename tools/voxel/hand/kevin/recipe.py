"""Kevin recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 32 rows.
One round eyeball (a ball SHAPE; the base is trimmed because the board's ring stubs would make slabs) with a thin tilted orbit
ring built as a RING, since the outlines only show its ends. No tentacles (owner rule)."""
BLOCKS_TALL = 32
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 31, 0, 33), ("right", 0, 31, 0, 32)]
SHAPES = [{"c": (17, 16.5, 16), "r": (14, 13.5, 14.5), "p": 2.2, "colour": "#F4EEF8"}]
def _arc(a0, a1, col, t=0.85):
    return {"c": (17, 16.5, 16), "r": (17.5, 16.5), "tilt": 18, "dip": 40, "t": t, "colour": col, "arc": (a0, a1)}
# a broken ring: purple and blue runs at the back, gold stones at the front, gaps between
RINGS = [_arc(190, 215, "#7A4CE8"), _arc(218, 232, "#F0B020", 1.0), _arc(235, 262, "#9A6CF4"), _arc(265, 275, "#4A7CF0", 1.0),
         _arc(278, 308, "#E070E8"), _arc(311, 322, "#F0B020", 1.0), _arc(325, 352, "#7A4CE8"),
         _arc(140, 170, "#F0B020", 0.8), _arc(173, 192, "#B49AF0"), _arc(100, 130, "#A45CF0")]
iris = lambda r, g, b: b > 120 and r > 80 and g < 120 and r + g + b < 560
RELIEF = [{"view": "front", "box": (7, 25, 3, 21), "test": iris, "amount": 1}]
FINE = 4
# moving parts, in 32-row cells: front columns, right columns (0 = the face side), rows. The two floating orbit fragments.
PARTS = []  # the orbit ring cannot be boxed apart from the body (only 20 and 11 cubes came free); the ring needs a RINGS-built part
