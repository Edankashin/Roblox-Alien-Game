"""Bob recipe for hullpaint.py: orange dome, one eye, belt, two thin antennae with flared tips.
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 34 rows."""
BLOCKS_TALL = 34
ROUND = 2.4
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
STALK = "#F59A1E"
TIP = "#FFD02A"
CLEAR = [("front", 0, 6, 0, 36), ("right", 0, 6, 0, 36)]   # the board's antenna blobs are rebuilt as thin shapes


def ball(c, r, col, p=2.0):
    return {"c": c, "r": r, "p": p, "paint": True, "colour": col, "outside": True}


SHAPES = []
# left antenna leans left, right antenna leans right; stalk 1 cube thin, tip flared
for side, (x0, x1) in (("L", (15, 12.5)), ("R", (24, 26.5))):
    for i in range(5):
        t = i / 4
        SHAPES.append(ball((x0 + (x1 - x0) * t, 13.5, 7 - 4.6 * t), (0.8, 0.8, 0.9), STALK))
    SHAPES.append(ball((x1 + (-0.5 if side == "L" else 0.5), 13.5, 1.6), (2.4, 1.6, 1.1), TIP, 2.6))

# moving parts: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "antennaR", "front": (9, 15), "right": (11, 16), "rows": (0, 7), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "antennaL", "front": (24, 30), "right": (11, 16), "rows": (0, 7), "pivot": "bottom"},
]
FLANK = (0.88, 90, 3)  # corner cubes where the side figure disagrees take the front figure (blind vote 4 of 4, 2026-12-09)
