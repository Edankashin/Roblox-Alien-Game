"""Drippo recipe for hullpaint.py: first pass from batch.py (outline, big-block body, cell colours; no relief or volumes yet).
Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 50 rows (pitch guess [(32, 0.186, 24.6), (28, 0.151, 28.1)])."""
BLOCKS_TALL = 50
ROUND = 2.8
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
N = 50
FRONT_COLS = 51
RIGHT_COLS = 30
TRIM = [
    ("front", 0, 8, 0, 50),
    ("right", 0, 8, 0, 29),
    ("front", 20, 30, 0, 9),
    ("front", 35, 42, 43, 50),
    ("front", 44, 49, 0, 50),
    ("right", 44, 49, 0, 29),
]
VOLUMES = [
    {"view": "front", "box": (20, 30, 2, 9), "span": (10, 15), "paint": "#9CCBF2", "mix": 0.4},
    {"view": "front", "box": (35, 42, 43, 50), "span": (11, 16), "paint": "#9CCBF2", "mix": 0.4},
    {"view": "right", "box": (44, 49, 8, 18), "span": (16, 24)},
    {"view": "right", "box": (44, 49, 8, 18), "span": (30, 38)},
]
SHAPES = [
    {"c": (29, 14, 1.5), "r": (2.5, 2.5, 2.5), "p": 4, "paint": True, "colour": "#EAF6FF", "outside": True},
    {"c": (29, 14, 5), "r": (4, 4, 2), "p": 4, "paint": True, "colour": "#C6E4FB", "outside": True},
    {"c": (29, 14, 8), "r": (5.5, 5.5, 2), "p": 4, "paint": True, "colour": "#A3D1F5", "outside": True},
]
# moving parts: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "armR", "front": (2, 8), "right": (0, 31), "rows": (19, 34), "pivot": "bottom"},   # the raised arm, the alien's right is the viewer's left
    {"name": "dripL", "front": (44, 52), "right": (0, 31), "rows": (30, 44), "pivot": "top"},   # the drip tail on the viewer's right
]
STAMP = [("front", 18, 40, 8, 42)]   # face box: eyes, nose, mouth and cheeks land on the frontmost surface
_stray = lambda r, g, b: (r + g + b < 400) or (r > 185 and b > 240)   # dark pupil and bright shine cells the side views paint onto the head's flank
FILL = [("right", 16, 34, 0, 14, "#9ED3FD", _stray), ("left", 16, 34, 0, 14, "#9ED3FD", _stray)]
