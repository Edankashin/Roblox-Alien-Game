"""Flufflet recipe for hullpaint.py: first pass from batch.py (outline, big-block body, cell colours; no relief or volumes yet).
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 48 rows (pitch guess [(32, 0.119, 24.0), (28, 0.11, 27.4)])."""
BLOCKS_TALL = 48
ROUND = 2.8
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
# moving parts, in 48-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "earR", "front": (0, 8), "right": (0, 45), "rows": (13, 31), "pivot": "centre"},   # the alien's right is the viewer's left
    {"name": "earL", "front": (48, 58), "right": (0, 45), "rows": (13, 31), "pivot": "centre"},
]
# ADD-ONLY round: mitten block (painted red, snowflake face stamped back from the board), white fill for the streaked holes
VOLUMES = [
    {"view": "front", "box": (31, 47, 34, 44), "span": (1, 6), "paint": "#e8283a", "mix": 0.3},
]
STAMP = [("front", 34, 47, 37, 46, None)]
SHAPES = [
    {"c": (43, 18, 17), "r": (6, 9, 9), "p": 3.0, "colour": "#f4eeee", "paint": True, "outside": True},
]
