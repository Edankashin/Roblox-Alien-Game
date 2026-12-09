"""Pebblet's recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive.
62 rows: the board's own block size (31 was half of it and made the model look out of focus)."""
BLOCKS_TALL = 62
ROUND = 2.5
CHUNK = 2
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55   # calm big blocks flat, detail fine
LINE_EVERY = 2   # edge lines on the big blocks
TONE = (1.06, 1.15)
S = 2  # the boxes below were measured on the 31-row map

def box(r0, r1, c0, c1):
    return (r0 * S, r1 * S + S - 1, c0 * S, c1 * S + S - 1)

green = lambda r, g, b: g > r * 1.12 and g > b * 1.5
peach = lambda r, g, b: r > 185 and g > 140 and b < g and r - b > 45
TOP_AVOID = green
TRIM = [("right",) + box(13, 18, 0, 3), ("right",) + box(19, 23, 0, 2)]   # the eye, the tongue and the cheek stick out of the face
RELIEF = [
    {"view": "front", "box": box(12, 19, 15, 23), "test": lambda r, g, b: not (95 < r < 200 and abs(r - b) < 45 and g < r) and not (60 < r < 120 and g < 40), "amount": 3, "flat": True, "part": "FacePlate"},  # eye
    {"view": "front", "box": box(20, 24, 12, 16), "test": lambda r, g, b: r > 200 and g < 150, "amount": 2},  # tongue
    {"view": "front", "box": box(18, 23, 0, 26), "test": peach, "amount": 2},   # cheeks and the flank spiral
    {"view": "back", "box": box(14, 23, 6, 20), "test": peach, "amount": 2},    # spiral on the back
]
for _v in ("front", "right", "back", "left"):
    RELIEF.append({"view": _v, "box": box(8, 26, 0, 30), "test": green, "amount": 2})   # moss stands proud
# moving parts, in 62-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "legFR", "front": (8, 24), "right": (8, 26), "rows": (52, 57), "pivot": "top"},    # the alien's right is the viewer's left
    {"name": "legFL", "front": (30, 48), "right": (8, 26), "rows": (52, 57), "pivot": "top"},
    {"name": "legBR", "front": (8, 24), "right": (29, 48), "rows": (52, 57), "pivot": "top"},
    {"name": "legBL", "front": (30, 48), "right": (29, 48), "rows": (52, 57), "pivot": "top"},
    {"name": "cairn", "front": (0, 53), "right": (0, 52), "rows": (0, 7), "pivot": "bottom"},
]
FINE = 4
BLOCKS_TALL = 58  # 62 gave 4,102 triangles, over the 4,000 cap
# the carved spiral on the alien's right flank (in the reference, not on the board's side views): flat peach, lines two cells (one cube) wide
_P = "#f5c88e"
FILL = [("left",) + b + (_P,) for b in [
    (36, 37, 18, 27), (44, 45, 18, 27), (36, 45, 26, 27), (40, 45, 18, 19), (40, 41, 18, 23), (40, 43, 22, 23)]]
