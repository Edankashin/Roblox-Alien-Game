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
CRUMBS = 0
TRIM = [("front", 0, 43, 0, 57), ("right", 0, 43, 0, 46)]
SHAPES = [
    {"c": (34, 23, 6.5), "r": (3, 2.5, 1.5), "p": 3, "outside": True, "paint": True, "colour": "#8F6BE8"},     # cap step under crown
    {"c": (34, 23, 3), "r": (2.5, 2.5, 1.5), "p": 3, "outside": True, "paint": True, "colour": "#C3B6FF"},     # crown lump
    {"c": (34, 23, 3), "r": (1.2, 1.2, 3.2), "p": 4, "outside": True, "paint": True, "colour": "#CFEAFF"},     # crown star upright
    {"c": (34, 23, 3), "r": (3.5, 1.2, 1.2), "p": 4, "outside": True, "paint": True, "colour": "#CFEAFF"},     # crown star bar
    {"c": (29, 23, 21), "r": (10, 15, 14), "p": 2.2},     # main lump
    {"c": (29, 22, 9), "r": (8, 10, 5), "p": 2.2},        # upper bump
    {"c": (36, 24, 14), "r": (5, 8, 6), "p": 2.2},        # right bump
    {"c": (23, 14, 22), "r": (4, 6, 6), "p": 2.2},        # left bump
    {"c": (33, 26, 30), "r": (7, 8, 6), "p": 2.2},        # lower bump
]
VOLUMES = [
    {"view": "front", "box": (8, 31, 38, 50), "span": (8, 36), "inflate": 0.5, "paint": "#6F4BD8", "mix": 0.25},   # body mass behind, right of the face
    {"view": "right", "box": (21, 31, 36, 46), "span": (22, 38), "inflate": 0.5, "paint": "#6F4BD8", "mix": 0.25},
    {"view": "right", "box": (14, 31, 7, 16), "span": (22, 38), "inflate": 0.5},  # face-side bulge
    {"view": "front", "box": (36, 43, 12, 29), "span": (12, 32), "inflate": 0.5},   # underside base lump
    {"view": "right", "box": (36, 43, 22, 44), "span": (14, 30), "inflate": 0.5},  # underside, right figure
]
RINGS = [{"c": (28.5, 23.5, 24), "r": (27.5, 16), "tilt": 20, "dip": 22, "t": 1.5, "colour": "#F25CF0"}]
RELIEF = [
    {"view": "front", "box": (18, 28, 20, 40), "test": lambda r, g, b: r > 200 and g > 150 and b < 140, "amount": 1},   # eyes
    {"view": "front", "box": (8, 20, 26, 36), "test": lambda r, g, b: b > 215 and g > 190, "amount": 1},                # star
]
FINE = 4
PARTS = [
    {"name": "ringR", "front": (0, 19), "right": (0, 48), "rows": (20, 38), "pivot": "centre"},
    {"name": "ringL", "front": (51, 58), "right": (0, 48), "rows": (8, 28), "pivot": "centre"},
    {"name": "gem", "front": (31, 39), "right": (20, 27), "rows": (0, 5), "pivot": "centre"},
]
