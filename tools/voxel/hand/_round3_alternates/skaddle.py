"""Skaddle recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 64 rows.
A bird of parts: round head, egg body, thin spread wings, scarf, legs, skis. Base trimmed; every part is a volume or shape."""
BLOCKS_TALL = 64
CHUNK = 2
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 63, 0, 104), ("right", 0, 63, 0, 48)]
gold = lambda r, g, b: r > 170 and g > 110 and b < 110
cyan = lambda r, g, b: b > 190 and g > 170 and r < 190
brown = lambda r, g, b: 90 < r < 190 and g < r * 0.75 and b < g
yellow = lambda r, g, b: r > 210 and g > 170 and b < 110
red = lambda r, g, b: r > 150 and g < 90 and b < 110
notred = lambda r, g, b: not (r > 150 and g < 90 and b < 110)
VOLUMES = [
    {"view": "front", "box": (0, 13, 40, 66), "span": (16, 28), "inflate": 0.6},     # crest
    {"view": "front", "box": (9, 38, 0, 34), "span": (25, 31), "inflate": 0.5},      # left wing, thin
    {"view": "front", "box": (9, 38, 72, 104), "span": (25, 31), "inflate": 0.5},    # right wing, thin
    {"view": "front", "box": (32, 42, 36, 72), "span": (10, 30), "inflate": 1.0, "paint": "#d42a3c", "mix": 0.4, "test": red},     # scarf wrap, stands off the chest
    {"view": "front", "box": (42, 50, 33, 39), "span": (10, 17), "inflate": 0.8, "paint": "#d42a3c"},     # scarf tail
    {"view": "front", "box": (44, 56, 40, 68), "span": (10, 34), "inflate": 0.6, "paint": "#eef0fb", "mix": 0.8, "test": notred},   # chest
    {"view": "right", "box": (40, 56, 36, 48), "span": (44, 62), "inflate": 0.5},    # tail feathers
    {"view": "front", "box": (54, 60, 40, 50), "span": (14, 20), "inflate": 0.5},    # legs
    {"view": "front", "box": (54, 60, 56, 66), "span": (14, 20), "inflate": 0.5},
    {"view": "right", "box": (58, 63, 0, 48), "span": (34, 50)},                      # skis: two, with a gap
    {"view": "right", "box": (58, 63, 0, 48), "span": (56, 72)},
]
SHAPES = [
    {"c": (53, 17, 23), "r": (17, 12.5, 11.5), "p": 2.3},      # head
    {"c": (53, 5, 30), "r": (3, 2.5, 2.2), "p": 2.2, "paint": True, "colour": "#f2b61e", "outside": True},   # beak
    {"c": (54, 22, 46), "r": (16, 14, 12), "p": 2.3},          # body
]
RELIEF = [
    {"view": "front", "box": (10, 24, 36, 72), "test": lambda r, g, b: gold(r, g, b) or cyan(r, g, b) or brown(r, g, b), "amount": 3},   # goggles
    {"view": "front", "box": (29, 38, 47, 60), "test": yellow, "amount": 4},   # beak
]
FILL = [("front", 43, 54, 40, 56, "#ebeefa", notred)]
FINE = 4
