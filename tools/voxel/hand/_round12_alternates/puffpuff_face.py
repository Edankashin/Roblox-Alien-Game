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
STAMP = [("front", 17, 28, 7, 40)]   # face box: eyes, nose, mouth, blush land on the frontmost surface
_stray = lambda r, g, b: (r + g + b < 640) or (g > 232 and b > 228)   # dark pupil and white shine cells the side views paint onto the head's flank
FILL = [("right", 15, 30, 0, 14, "#f6dcd5", _stray), ("left", 15, 30, 26, 40, "#f6dcd5", _stray)]
