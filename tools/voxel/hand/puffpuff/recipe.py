"""Puffpuff recipe for hullpaint.py: first pass from batch.py (outline, big-block body, cell colours; no relief or volumes yet).
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 48 rows (pitch guess [(32, 0.189, 24.1), (40, 0.187, 19.3)])."""
BLOCKS_TALL = 48
ROUND = 2.8
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
# moving parts, in the recipe's cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "stem", "front": (19, 28), "right": (15, 24), "rows": (42, 49), "pivot": "top"},
]
# streaks beside the eyes: side views paint pupil and shine onto the flank; take only near-black navy and near-white, never pink or mouth red
_stray = lambda r, g, b: (r < 150 and g < 140 and b < 190) or (r > 243 and g > 238 and b > 234)
FILL = [("right", 15, 34, 0, 7, "#f6dcd5", _stray), ("left", 15, 34, 33, 40, "#f6dcd5", _stray)]
