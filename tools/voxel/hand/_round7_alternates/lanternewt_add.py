"""Lanternewt recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A newt made of parts: wide head, narrower torso, four legs, a tail that curls up and over a hanging lantern, back lamps."""
BLOCKS_TALL = 40
CHUNK = 2
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 23), ("right", 0, 39, 0, 54)]
CLEAR = [("right", 35, 39, 18, 36)]
FILL = [("right", 21, 33, 14, 46, "#7a2fc0", lambda r, g, b: r > 200 and g > 150 and b < 140)]
_yel = lambda r, g, b: r > 200 and g > 150 and b < 140
_belly = lambda r, g, b: r > 200 and g > 150
VOLUMES = [
    {"view": "right", "box": (17, 33, 0, 14), "span": (2, 21), "inflate": 0.6},       # head
    {"view": "right", "box": (21, 34, 12, 46), "span": (3, 20), "inflate": 1, "inflate_reach": 8,
     "paint": "#8a3fd0", "mix": 0.22, "keep": _belly},        # torso
    {"view": "right", "box": (14, 20, 15, 24), "span": (9, 14), "inflate": 1},        # back lamps, separate bumps
    {"view": "right", "box": (17, 20, 25, 31), "span": (9, 14), "inflate": 1},
    {"view": "right", "box": (0, 31, 36, 54), "span": (10, 13), "inflate": 0.6},         # tail, slim arch
    {"view": "right", "box": (4, 18, 30, 42), "span": (7, 16), "inflate": 0.5},       # lantern
    {"view": "right", "box": (33, 39, 6, 19), "span": (1, 7), "inflate": 1, "paint": "#8a3fd0", "mix": 0.22, "keep": _yel},          # front legs
    {"view": "right", "box": (33, 39, 6, 19), "span": (16, 22), "inflate": 1, "paint": "#8a3fd0", "mix": 0.22, "keep": _yel},
    {"view": "right", "box": (31, 39, 36, 46), "span": (0, 7), "inflate": 1, "paint": "#8a3fd0", "mix": 0.22, "keep": _yel},         # hind legs
    {"view": "right", "box": (31, 39, 36, 46), "span": (16, 23), "inflate": 1, "paint": "#8a3fd0", "mix": 0.22, "keep": _yel},
]
SHAPES = [
    {"c": (4, 22, 27), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
    {"c": (19, 22, 27), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
    {"c": (4, 29, 25), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
    {"c": (19, 29, 25), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
    {"c": (4, 38, 29), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
    {"c": (19, 38, 29), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
    {"c": (4, 42, 24), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
    {"c": (19, 42, 24), "r": (1.5, 1.5, 1.5), "p": 4, "paint": True, "outside": True, "colour": "#ffd21f"},
]  # chunky yellow body spots
SHAPES += [  # lantern marks: pale cap cube on top, dark amber frame bands, orange base ring
    {"c": (11.5, 19.5, 15.3), "r": (1.5, 1.5, 1.2), "p": 4, "paint": True, "outside": True, "colour": "#fff27a"},
    {"c": (11.5, 28, 18.3), "r": (1.5, 1.5, 1.2), "p": 4, "paint": True, "outside": True, "colour": "#fff27a"},
]
RINGS = [
    {"c": (11.5, 19.5, 19), "r": (3.6, 3.6), "tilt": 0, "t": 0.8, "colour": "#ff9a1f"},
    {"c": (11.5, 28, 19.5), "r": (3.4, 3.4), "tilt": 0, "t": 0.8, "colour": "#ff9a1f"},
    {"c": (11.5, 19.5, 15.5), "r": (3.7, 3.7), "tilt": 0, "t": 0.6, "colour": "#b8651a"},
]
FINE = 4
PARTS = [
    {"name": "legFR", "front": (0, 10), "right": (7, 18), "rows": (36, 41), "pivot": "top"},
    {"name": "legFL", "front": (16, 27), "right": (7, 18), "rows": (36, 41), "pivot": "top"},
    {"name": "legBR", "front": (0, 10), "right": (35, 45), "rows": (36, 41), "pivot": "top"},
    {"name": "legBL", "front": (16, 27), "right": (35, 45), "rows": (36, 41), "pivot": "top"},
    {"name": "tail", "front": (5, 19), "right": (33, 56), "rows": (0, 20), "pivot": "bottom"},
]
