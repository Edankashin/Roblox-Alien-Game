"""Wisplet recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 78 rows.
A creature of parts: a ghost blob inside a gold lantern frame (roof, rim, side windows, bottom ring), a thin arch handle with
two beads, a flame wisp rising inside the arch, two floating arm wisps on the left, one on the right, and a curling tail wisp."""
BLOCKS_TALL = 78
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.1, 1.05)
CRUMBS = 12
TRIM = [("front", 0, 77, 0, 49), ("right", 0, 77, 0, 26)]
VOLUMES = [
    # handle arch: thin in depth
    {"view": "front", "box": (0, 6, 17, 33), "span": (11, 16), "inflate": 0.5},     # arch top band
    {"view": "front", "box": (6, 15, 12, 17), "span": (11, 16), "inflate": 0.5},    # left post
    {"view": "front", "box": (6, 15, 34, 40), "span": (11, 16), "inflate": 0.5},    # right post
    {"view": "front", "box": (16, 23, 11, 17), "span": (10, 17), "inflate": 0.6},   # left collar and bead
    {"view": "front", "box": (16, 23, 34, 40), "span": (10, 17), "inflate": 0.6},   # right collar and bead
    # lantern roof, rim, ring
    {"view": "right", "box": (24, 31, 0, 26), "span": (11, 39), "inflate": 0.7},    # roof
    {"view": "right", "box": (31, 34, 0, 26), "span": (9, 41), "inflate": 0.6},     # top rim
    {"view": "right", "box": (54, 58, 0, 26), "span": (10, 40), "inflate": 1},    # bottom ring
    {"view": "right", "box": (59, 62, 0, 22), "span": (14, 36), "inflate": 0.8},    # ring underside
    # side windows of the frame
    {"view": "front", "box": (38, 55, 6, 14), "span": (10, 17), "inflate": 0.4},
    {"view": "front", "box": (38, 55, 37, 45), "span": (10, 17), "inflate": 0.4},
    # floating wisps
    {"view": "front", "box": (36, 46, 0, 6), "span": (3, 8), "outside": True, "inflate": 1},       # left upper wisp
    {"view": "front", "box": (34, 47, 43, 49), "span": (18, 23), "outside": True, "inflate": 1},     # right wisp
    {"view": "front", "box": (56, 59, 2, 9), "span": (3, 8), "outside": True, "inflate": 1},       # left lower wisp
    {"view": "front", "box": (60, 64, 3, 12), "span": (8, 13), "outside": True, "inflate": 1},
    # tail wisp, thinning downward
    {"view": "front", "box": (62, 77, 18, 33), "span": (9, 17), "span_to": (11, 16), "outside": True},
]
SHAPES = [
    {"c": (26, 14, 45.5), "r": (13.5, 11.5, 11.2), "p": 2.8},                   # ghost body
    {"c": (25, 13, 23), "r": (9, 6.5, 3), "p": 2.0, "paint": True, "colour": "#A9CBEF"},    # flame base
    {"c": (25, 13, 20), "r": (6.5, 5, 3), "p": 2.0, "paint": True, "colour": "#BAD6F3"},
    {"c": (25, 13, 17), "r": (4.5, 3.8, 3), "p": 2.0, "paint": True, "colour": "#CFE4F8"},
    {"c": (25, 13, 14.5), "r": (3, 2.8, 2.6), "p": 2.0, "paint": True, "colour": "#E2EEFB"},
    {"c": (27.5, 13, 12), "r": (2.6, 2.2, 1.6), "p": 2.0, "paint": True, "colour": "#EEF5FD"},  # flame curl
]
navy = lambda r, g, b: r < 95 and g < 95 and b < 160
teal = lambda r, g, b: g > 130 and r < 90 and b > 110
RELIEF = [
    {"view": "front", "box": (56, 60, 22, 29), "test": teal, "amount": 2},
    {"view": "front", "box": (2, 5, 22, 28), "test": teal, "amount": 1},
]
facekeep = lambda r, g, b: (r < 95 and g < 95 and b < 160) or (r > g + 15 and r > 200)
STAMP = [("front", 44, 53, 16, 37, facekeep)]
FACE_MIN = 0.3
goldish = lambda r, g, b: r > b + 10
FILL = [("front", 34, 47, 0, 6, "#A9D2F2", goldish), ("front", 30, 50, 44, 49, "#A9D2F2", goldish),
        ("front", 56, 65, 0, 12, "#A9D2F2", goldish), ("right", 30, 66, 0, 6, "#A9D2F2", goldish),
        ("right", 58, 66, 20, 26, "#A9D2F2", goldish), ("left", 30, 66, 20, 26, "#A9D2F2", goldish),
        ("left", 56, 66, 0, 6, "#A9D2F2", goldish)]
FINE = 4

# eyes rebuilt at the reference's size (about 0.14 of the head): dark slanted brow, dark lid, navy iris with shine, blue lower lid
_SK, _K, _N, _W, _B = "#EAF2FB", "#2A2358", "#3B4C9E", "#FFFFFF", "#3C9BE0"
PIXELS = [("front", r, c, _SK) for r in range(44, 51) for c in list(range(17, 25)) + list(range(28, 36))]
_L = {45: "KKK.", 46: ".KKK", 47: "KKKK", 48: "KWNK", 49: "KNNK", 50: "BBBB"}  # left eye, columns 19 to 22
_R = {45: ".KKK", 46: "KKK.", 47: "KKKK", 48: "KWNK", 49: "KNNK", 50: "BBBB"}  # right eye, columns 29 to 32
_hx = {"K": _K, "W": _W, "N": _N, "B": _B}
for _c0, _eye in ((19, _L), (29, _R)):
    PIXELS += [("front", r, _c0 + j, _hx[ch]) for r, rw in _eye.items() for j, ch in enumerate(rw) if ch in _hx]
# moving parts: front columns (viewer's left = alien's right), right columns (0 = face side), rows
PARTS = [
    {"name": "floatR", "front": (0, 12), "right": (0, 30), "rows": (34, 48), "pivot": "centre"},
    {"name": "floatL", "front": (46, 55), "right": (0, 30), "rows": (32, 48), "pivot": "centre"},
    {"name": "tipR", "front": (0, 16), "right": (0, 30), "rows": (55, 66), "pivot": "top"},
]
