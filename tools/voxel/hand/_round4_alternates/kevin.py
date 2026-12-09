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
def _sh(c, r, col, pp=2.2, outside=False):
    d = {"c": c, "r": r, "p": pp, "colour": col, "paint": True}
    if outside:
        d["outside"] = True
    return d
# painted flat-shaded parts, as the reference draws them: white shell, purple iris with pupil and shine, purple strap with plate
SHAPES = [
    _sh((17, 16.5, 16), (14, 13.5, 14.5), "#F1EAF5"),
    _sh((17, 15.5, 16), (15.4, 2.4, 15.4), "#7A3CE0", 2.0, True),
    _sh((16.5, 7, 16.5), (9.2, 5.0, 8.6), "#9A2EE6", 2.4),
    _sh((16.5, 6, 20), (7, 5, 4.5), "#E048E8", 2.4),
    _sh((16.5, 5, 15.5), (3.2, 4.2, 3.4), "#28084E", 2.4),
    _sh((12.5, 3.5, 12.5), (2.4, 3, 2.4), "#FFFFFF", 5),
    _sh((20.5, 3.5, 18), (1.5, 3, 1.5), "#FFFFFF", 5),
    _sh((17.5, 3, 21.5), (2, 3, 1.4), "#FFFFFF", 5),
    _sh((30, 15.5, 15), (2.2, 3.6, 4.4), "#4A5CE0", 5),
    _sh((31, 15.5, 16.5), (2.2, 2.8, 2.8), "#F0B020", 5),
    _sh((32.6, 15.5, 16.5), (1.2, 1.3, 1.6), "#7AD8FF", 5, True),
    _sh((29.5, 15.5, 26), (3, 2.5, 1.5), "#F0B020", 5),
    _sh((29, 15.5, 4), (3, 2.2, 1.5), "#B060F0", 5),
]
def _arc(a0, a1, col, t=0.85):
    return {"c": (17, 16.5, 16), "r": (17.5, 16.5), "tilt": 18, "dip": 40, "t": t, "colour": col, "arc": (a0, a1)}
# a broken ring: purple and blue runs at the back, gold stones at the front, gaps between
RINGS = [_arc(190, 215, "#7A4CE8"), _arc(218, 232, "#F0B020", 1.0), _arc(235, 262, "#9A6CF4"), _arc(265, 275, "#4A7CF0", 1.0),
         _arc(278, 308, "#E070E8"), _arc(311, 322, "#F0B020", 1.0), _arc(325, 352, "#7A4CE8"),
         _arc(140, 170, "#F0B020", 0.8), _arc(173, 192, "#B49AF0"), _arc(100, 130, "#A45CF0")]
FINE = 4
# moving parts, in 32-row cells: front columns, right columns (0 = the face side), rows. The two floating orbit fragments.
PARTS = []  # the orbit ring cannot be boxed apart from the body (only 20 and 11 cubes came free); the ring needs a RINGS-built part
