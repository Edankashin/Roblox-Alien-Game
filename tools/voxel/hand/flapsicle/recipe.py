"""Flapsicle recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 66 rows.
A boxy bat: the base keeps the body cube and the two feet; the tall ears and the spread wings are thin, so they are
front-view volumes with a small depth, pillowed a little."""
BLOCKS_TALL = 66
ROUND = 3.4
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 33, 0, 99), ("front", 34, 59, 0, 32), ("front", 34, 59, 67, 99), ("right", 0, 32, 0, 39)]
VOLUMES = [
    {"view": "front", "box": (0, 33, 0, 99), "span": (13, 22), "inflate": 0.5, "carve": False},     # ears
    {"view": "front", "box": (34, 58, 0, 33), "span": (17, 23), "inflate": 0.4, "carve": False},    # wing on the alien's right
    {"view": "front", "box": (34, 58, 66, 99), "span": (17, 23), "inflate": 0.4, "carve": False},   # wing on the alien's left
]
FINE = 4
# moving parts: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "earR", "front": (20, 49), "right": (8, 26), "rows": (0, 29), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "earL", "front": (56, 78), "right": (8, 26), "rows": (0, 29), "pivot": "bottom"},
    {"name": "wingR", "front": (0, 33), "right": (0, 40), "rows": (35, 60), "pivot": "centre"},
    {"name": "wingL", "front": (69, 102), "right": (0, 40), "rows": (35, 60), "pivot": "centre"},
]
# eye whites and pupils drawn on the side views land on the head flank as streaks: recolour them to the skin tone
_STRAY = lambda r, g, b: g > 120 or (r + g + b) < 240
FILL = [("right", 39, 54, 0, 8, "#8434ba", _STRAY), ("left", 39, 54, 0, 8, "#8434ba", _STRAY)]
