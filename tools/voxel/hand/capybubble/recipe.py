"""Capybubble recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A long low side-on capybara: base trimmed away; head, body, lemon block topper, ears and four legs are separate volumes."""
BLOCKS_TALL = 40
ROUND = 3.6
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 27), ("right", 0, 39, 0, 49)]  # whole base trimmed; the topper is now a SHAPE fruit
VOLUMES = [
    {"view": "right", "box": (12, 35, 0, 15), "span": (4, 23), "inflate": 0.5},        # head
    {"view": "right", "box": (12, 35, 15, 49), "span": (6, 21), "inflate": 0.5},       # body, narrower than the head
    {"view": "right", "box": (4, 9, 17, 32), "span": (7, 20), "inflate": 0.3},
    {"view": "right", "box": (10, 11, 18, 31), "span": (8, 19)},        # old block, now under the fruit
    {"view": "right", "box": (36, 39, 17, 24), "span": (3, 9)},
    {"view": "right", "box": (36, 39, 17, 24), "span": (18, 24)},
    {"view": "right", "box": (36, 39, 36, 44), "span": (3, 9)},
    {"view": "right", "box": (36, 39, 36, 44), "span": (18, 24)},
]
SHAPES = [
    {"c": (4, 19, 12), "r": (2.6, 3, 2.8), "p": 3.5, "paint": True, "colour": "#8a5638", "outside": True},
    {"c": (23, 19, 12), "r": (2.6, 3, 2.8), "p": 3.5, "paint": True, "colour": "#8a5638", "outside": True},
]
# round orange fruit covering the old slab, two small leaves
SHAPES += [
    {"c": (13.5, 24.5, 8), "r": (7.8, 7.6, 4.8), "p": 2.4, "paint": True, "colour": "#ff9f16", "outside": True},
    {"c": (13.5, 24.5, 4.6), "r": (5.2, 5.0, 2.2), "p": 2.4, "paint": True, "colour": "#ffbd1a", "outside": True},
    {"c": (13.5, 24.5, 10.6), "r": (7.4, 7.2, 2.6), "p": 2.4, "paint": True, "colour": "#f98a12", "outside": True},
]
SPIKES = [
    {"a": (13.5, 24.5, 4), "b": (9.5, 18.5, 0.5), "r": 1.7, "r_tip": 0.7, "colour": "#34d02e", "square": True},
    {"a": (13.5, 24.5, 4), "b": (17.5, 30.5, 0.5), "r": 1.7, "r_tip": 0.7, "colour": "#4ee03a", "square": True},
]
FINE = 4

PARTS = [
    {"name": "earR", "front": (0, 5), "right": (14, 24), "rows": (9, 14), "pivot": "bottom"},
    {"name": "earL", "front": (20, 26), "right": (14, 24), "rows": (9, 14), "pivot": "bottom"},
    {"name": "leafL", "front": (8, 19), "right": (16, 34), "rows": (0, 4), "pivot": "bottom"},
    {"name": "legFR", "front": (0, 10), "right": (14, 25), "rows": (36, 42), "pivot": "top"},
    {"name": "legFL", "front": (15, 26), "right": (14, 25), "rows": (36, 42), "pivot": "top"},
    {"name": "legBR", "front": (0, 10), "right": (35, 47), "rows": (36, 42), "pivot": "top"},
    {"name": "legBL", "front": (15, 26), "right": (35, 47), "rows": (36, 42), "pivot": "top"},
]
