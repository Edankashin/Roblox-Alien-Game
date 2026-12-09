"""Skaddle recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 64 rows.
A bird of parts: round head, egg body, thin spread wings, scarf, legs, skis. Base trimmed; every part is a volume or shape."""
BLOCKS_TALL = 64
CHUNK = 2
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 63, 0, 104), ("right", 0, 63, 0, 48)]
gold = lambda r, g, b: r > 170 and g > 110 and b < 110
cyan = lambda r, g, b: b > 190 and g > 170 and r < 190
brown = lambda r, g, b: 90 < r < 190 and g < r * 0.75 and b < g
yellow = lambda r, g, b: r > 210 and g > 170 and b < 110
VOLUMES = [
    {"view": "front", "box": (0, 13, 40, 66), "span": (16, 28), "inflate": 0.6},     # crest
    {"view": "front", "box": (9, 38, 0, 34), "span": (35, 41), "span_to": (25, 31), "inflate": 0.5},      # left wing, thin, sweeps back at the tip
    {"view": "front", "box": (9, 38, 72, 104), "span": (35, 41), "span_to": (25, 31), "inflate": 0.5},    # right wing, thin, sweeps back at the tip
    {"view": "front", "box": (32, 42, 36, 72), "span": (7, 33), "inflate": 0.7},     # scarf wrap, stands off the chest
    {"view": "front", "box": (42, 50, 28, 44), "span": (8, 17), "inflate": 0.6},     # scarf tail
    {"view": "right", "box": (40, 56, 36, 48), "span": (44, 62), "inflate": 0.5},    # tail feathers
    {"view": "front", "box": (54, 60, 40, 50), "span": (14, 20), "inflate": 0.5},    # legs
    {"view": "front", "box": (54, 60, 56, 66), "span": (14, 20), "inflate": 0.5},
    {"view": "right", "box": (58, 63, 0, 48), "span": (34, 50)},                      # skis: two, with a gap
    {"view": "right", "box": (58, 63, 0, 48), "span": (56, 72)},
]
SHAPES = [
    {"c": (53, 17, 23), "r": (17, 12.5, 11.5), "p": 2.6},      # head
    {"c": (54, 22, 46), "r": (16, 14, 12), "p": 2.5},          # body
]
RELIEF = [
    {"view": "front", "box": (10, 30, 36, 72), "test": lambda r, g, b: gold(r, g, b) or cyan(r, g, b) or brown(r, g, b), "amount": 3},   # goggles
    {"view": "front", "box": (24, 36, 38, 70), "test": lambda r, g, b: r < 70 and g < 70 and b < 70, "amount": 2},   # eye outlines
    {"view": "front", "box": (24, 40, 42, 64), "test": yellow, "amount": 3},   # beak
]
FINE = 4
# moving parts, in 64-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "wingR", "front": (0, 35), "right": (0, 50), "rows": (5, 44), "pivot": "centre"},    # the alien's right is the viewer's left
    {"name": "wingL", "front": (72, 108), "right": (0, 50), "rows": (5, 44), "pivot": "centre"},
]
