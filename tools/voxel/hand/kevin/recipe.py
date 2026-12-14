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
def _arc(a0, a1, col, t=1.4):  # t: half thickness in cubes (was 0.7; B80 lifts Kevin's cap to 5,500 for the reference's thicker ring)
    return {"c": (17, 16.5, 17), "r": (18, 16.5), "tilt": 16, "dip": 55, "t": t, "colour": col, "arc": (a0, a1)}
# one continuous ring: purple and blue at the back, pink at the right, gold stones at left and front, no gaps
RINGS = [_arc(0, 60, "#E070E8"), _arc(60, 140, "#A45CF0"), _arc(140, 175, "#F0B020", 1.7),
         _arc(175, 232, "#7A4CE8"), _arc(232, 252, "#F0B020", 1.7), _arc(252, 295, "#9A6CF4"),
         _arc(295, 315, "#4A7CF0", 1.7), _arc(315, 360, "#E070E8")]
iris = lambda r, g, b: b > 120 and r > 80 and g < 120 and r + g + b < 560
RELIEF = [{"view": "front", "box": (7, 25, 3, 21), "test": iris, "amount": 1}]
FINE = 4
# moving parts, in 32-row cells: front columns, right columns (0 = the face side), rows. The two floating orbit fragments.
# The orbit ring cannot be boxed apart from the planet (only 20 and 11 cubes came free). It is taken as the thin structure standing
# off the bulk; where it lies on the planet's surface it stays painted on the planet.
PARTS = [{"name": "ring", "thin": (2, 1.5), "pivot": "centre"}]
