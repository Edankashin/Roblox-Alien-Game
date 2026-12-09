"""Nebulyn recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 44 rows.
A lumpy cloud body (shapes), a gem on top, and a thin tilted ring: front-view volumes that slide in depth along the columns
(front of the body on the lower left, behind it on the upper right)."""
BLOCKS_TALL = 44
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CALM = 12
FINE_TOL = 12
def _pu(r, g, b):
    return b > g + 60 and r < b - 40 and r < 190
def _dk(r, g, b):
    return _pu(r, g, b) and r + g + b < 360
def _md(r, g, b):
    return _pu(r, g, b) and 360 <= r + g + b < 460
def _lt(r, g, b):
    return _pu(r, g, b) and r + g + b >= 460
FILL = []
for _v, _w in (("front", 57), ("right", 46), ("back", 57), ("left", 46)):
    FILL += [(_v, 0, 43, 0, _w, "#5C3AB8", _dk), (_v, 0, 43, 0, _w, "#7A4FDA", _md), (_v, 0, 43, 0, _w, "#9468EC", _lt)]
_Y, _W = "#FFC21A", "#FFF6C8"
PIXELS = []
for _c0, _c1 in ((22, 25), (33, 36)):
    for _r in range(20, 26):
        for _k in range(_c0, _c1 + 1):
            inner = _c0 + 1 <= _k <= _c0 + 2 and 21 <= _r <= 23
            PIXELS.append(("front", _r, _k, _W if inner else _Y))
STAMP = [("front", 20, 25, 22, 36, lambda r, g, b: r > 200 and g > 150),
         ("front", 8, 20, 26, 36, lambda r, g, b: b > 215 and g > 190)]
CRUMBS = 0
TRIM = [("front", 0, 43, 0, 57), ("right", 0, 43, 0, 46)]
SHAPES = [
    {"c": (34, 23, 6.5), "r": (3, 2.5, 1.5), "p": 3, "outside": True, "paint": True, "colour": "#8F6BE8"},     # cap step under crown
    {"c": (34, 23, 3), "r": (2.5, 2.5, 1.5), "p": 3, "outside": True, "paint": True, "colour": "#C3B6FF"},     # crown lump
    {"c": (34, 23, 3), "r": (1.2, 1.2, 3.2), "p": 4, "outside": True, "paint": True, "colour": "#CFEAFF"},     # crown star upright
    {"c": (34, 23, 3), "r": (3.5, 1.2, 1.2), "p": 4, "outside": True, "paint": True, "colour": "#CFEAFF"},     # crown star bar
    {"c": (31, 11, 14), "r": (1.2, 1.5, 4.5), "p": 4, "outside": True, "paint": True, "colour": "#D8F0FF"},     # forehead star upright
    {"c": (31, 11, 14), "r": (4.5, 1.5, 1.2), "p": 4, "outside": True, "paint": True, "colour": "#D8F0FF"},     # forehead star bar
    {"c": (31, 11, 14), "r": (2, 1.6, 2), "p": 3, "outside": True, "paint": True, "colour": "#FFFFFF"},     # star core
    {"c": (29, 23, 21), "r": (10, 15, 14), "p": 2.2},     # main lump
    {"c": (29, 19, 12), "r": (8, 12, 7), "p": 2.2},        # upper bump
    {"c": (36, 24, 14), "r": (5, 8, 6), "p": 2.2},        # right bump
    {"c": (23, 14, 22), "r": (4, 6, 6), "p": 2.2},        # left bump
    {"c": (33, 26, 30), "r": (7, 8, 6), "p": 2.2},        # lower bump
]
RINGS = [{"c": (28.5, 23.5, 31), "r": (27.5, 13), "tilt": 24, "dip": 12, "t": 1.5, "colour": "#F25CF0"}]
RELIEF = [
    {"view": "front", "box": (18, 28, 20, 40), "test": lambda r, g, b: r > 200 and g > 190 and b < 140, "amount": 2},   # eyes
    {"view": "front", "box": (8, 20, 26, 36), "test": lambda r, g, b: b > 215 and g > 190, "amount": 1},                # star
]
FINE = 4
PARTS = [
    {"name": "ringR", "front": (0, 19), "right": (0, 48), "rows": (22, 35), "pivot": "centre"},
    {"name": "ringL", "front": (43, 58), "right": (0, 48), "rows": (13, 26), "pivot": "centre"},
    {"name": "gem", "front": (31, 39), "right": (20, 27), "rows": (0, 5), "pivot": "centre"},
]
