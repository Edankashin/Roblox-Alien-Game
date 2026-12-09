"""Fenripup recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 62 rows.
A wolf of painted parts: legs, long low torso, stepped ruff, forward head, narrow snout, curled tail, crystal blade, rune discs."""
BLOCKS_TALL = 62
CHUNK = 2
CHUNK_FILL = 0.3
CRUMBS = 8
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 61, 0, 47), ("right", 0, 61, 0, 76)]
face = lambda r, g, b: r + g + b < 200 or (r > 215 and g < 170 and b > 150) or (r > 200 and g > 150 and b < 120)
dark = lambda r, g, b: r + g + b < 200
gold = lambda r, g, b: r > 200 and g > 150 and b < 120
blade = lambda r, g, b: b > 170 and r > g + 25 and r > 120
lblue = lambda r, g, b: b > 200 and g > 150 and r < 210 and b > r + 20
white = lambda r, g, b: r > 185 and g > 180 and b > 205
VOLUMES = [
    {"view": "right", "box": (46, 55, 6, 36), "span": (10, 17), "inflate": 0.4, "paint": "#3A2E80"},              # legs
    {"view": "right", "box": (46, 55, 6, 36), "span": (30, 37), "inflate": 0.4, "paint": "#3A2E80"},
    {"view": "right", "box": (46, 55, 38, 58), "span": (10, 17), "inflate": 0.4, "paint": "#3A2E80"},
    {"view": "right", "box": (46, 55, 38, 58), "span": (30, 37), "inflate": 0.4, "paint": "#3A2E80"},
    {"view": "right", "box": (56, 61, 4, 36), "span": (8, 18), "inflate": 0.5, "paint": "#DAD2F2"},               # big pale paws
    {"view": "right", "box": (56, 61, 4, 36), "span": (29, 39), "inflate": 0.5, "paint": "#DAD2F2"},
    {"view": "right", "box": (56, 61, 38, 60), "span": (8, 18), "inflate": 0.5, "paint": "#DAD2F2"},
    {"view": "right", "box": (56, 61, 38, 60), "span": (29, 39), "inflate": 0.5, "paint": "#DAD2F2"},
    {"view": "right", "box": (28, 53, 26, 62), "span": (14, 33), "inflate": 1, "inflate_reach": 5, "paint": "#2C2368", "keep": gold},   # long, low torso
    {"view": "right", "box": (47, 58, 58, 75), "span": (25, 29), "span_to": (26, 28), "along": "cols", "outside": True, "paint": "#C070F0"},   # crystal blade
    {"view": "right", "box": (42, 47, 56, 76), "span": (21, 27), "span_to": (22, 28), "along": "cols", "outside": True, "paint": "#3A2F8A"},   # tail root
    {"view": "right", "box": (30, 43, 62, 76), "span": (22, 28), "span_to": (24, 29), "outside": True, "paint": "#3A2F8A"},   # tail rises
    {"view": "right", "box": (28, 37, 58, 70), "span": (24, 28), "span_to": (23, 27), "along": "cols", "outside": True, "paint": "#4A3FA8"},   # hook end
    {"view": "right", "box": (16, 36, 8, 40), "span": (13, 34), "inflate": 1, "inflate_reach": 5, "paint": "#8CCBF0", "test": lblue},   # ruff: blue top layer
    {"view": "right", "box": (24, 47, 6, 36), "span": (12, 35), "inflate": 1, "inflate_reach": 5, "paint": "#EFEAFF", "test": white, "keep": gold},   # white middle
    {"view": "right", "box": (39, 48, 10, 28), "span": (14, 33), "inflate": 1, "inflate_reach": 4, "paint": "#D8D0F5", "test": white, "keep": gold},  # chest step
    {"view": "right", "box": (6, 31, 6, 32), "span": (17, 30), "inflate": 1, "inflate_reach": 4, "paint": "#4A3AA0", "keep": face},      # head
    {"view": "right", "box": (21, 31, 0, 13), "span": (21, 26), "inflate": 0.6, "paint": "#F2EEFF", "keep": dark},                      # narrow snout
]
SHAPES = []
SPIKES = [
    {"a": (19.5, 26, 19), "b": (16.5, 30, 6), "r": 4.5, "r_tip": 0.6, "colour": "#3A2E80", "colour_to": "#5A48C0"},   # near ear
    {"a": (27.5, 26, 19), "b": (30.5, 30, 6), "r": 4.5, "r_tip": 0.6, "colour": "#3A2E80", "colour_to": "#5A48C0"},   # far ear
    {"a": (21.0, 4, 29), "b": (21.0, 6, 39), "r": 2.0, "r_tip": 0.4, "colour": "#F4F0FF", "colour_to": "#FFFFFF"},   # fang
    {"a": (26.0, 4, 29), "b": (26.0, 6, 39), "r": 2.0, "r_tip": 0.4, "colour": "#F4F0FF", "colour_to": "#FFFFFF"},
    {"a": (23.5, 56, 41), "b": (23.5, 70, 57), "r": 3.6, "r_tip": 0.8, "colour": "#9050E0", "colour_to": "#F0A8FF"},   # hip crystal
    {"a": (23.5, 44, 30), "b": (23.5, 54, 22), "r": 3.2, "r_tip": 0.8, "colour": "#9050E0", "colour_to": "#D090FF"},   # back crystal
    # ruff collar: chunky tufts round the neck
    {"a": (15, 27, 27), "b": (5, 24, 31), "r": 3.0, "r_tip": 1.5, "square": True, "colour": "#EFEAFF", "colour_to": "#9FD4F5"},
    {"a": (32, 27, 27), "b": (42, 24, 31), "r": 3.0, "r_tip": 1.5, "square": True, "colour": "#EFEAFF", "colour_to": "#9FD4F5"},
    {"a": (16, 26, 34), "b": (7, 22, 41), "r": 2.5, "r_tip": 1.0, "square": True, "colour": "#FFFFFF", "colour_to": "#B8DCF8"},
    {"a": (31, 26, 34), "b": (40, 22, 41), "r": 2.5, "r_tip": 1.0, "square": True, "colour": "#FFFFFF", "colour_to": "#B8DCF8"},
    {"a": (18, 30, 22), "b": (12, 36, 12), "r": 2.5, "r_tip": 1.5, "square": True, "colour": "#6FB6EE", "colour_to": "#CFE8FF"},
    {"a": (29, 30, 22), "b": (35, 36, 12), "r": 2.5, "r_tip": 1.5, "square": True, "colour": "#6FB6EE", "colour_to": "#CFE8FF"},
    {"a": (23.5, 13, 38), "b": (23.5, 11, 43), "r": 2.5, "r_tip": 2.2, "square": True, "colour": "#FFC81E"},   # gold pendant
]
CLEAR = [("front", 56, 61, 21, 26)]
STAMP = [("front", 9, 28, 14, 34, lambda r, g, b: (r > 200 and g > 120 and b < 130) or r + g + b < 120)]
FINE = 4
PAINT = False
CALM = 0

PARTS = [
    {"name": "earR", "front": (14, 21), "right": (20, 34), "rows": (5, 9), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "earL", "front": (27, 34), "right": (20, 34), "rows": (5, 9), "pivot": "bottom"},
    {"name": "tail", "front": (0, 46), "right": (63, 78), "rows": (30, 52), "pivot": "top"},
    {"name": "mane", "front": (0, 46), "right": (50, 58), "rows": (20, 29), "pivot": "bottom"},   # the pink fin on the back
]
