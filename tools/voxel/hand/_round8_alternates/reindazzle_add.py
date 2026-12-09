"""Reindazzle recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A creature of parts: base trimmed, head, nose, ears, antlers, cloud puffs, fluff collar, torso, tail and legs are VOLUMES."""
BLOCKS_TALL = 60
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 44), ("right", 0, 59, 0, 48)]
VOLUMES = [
    {"view": "right", "box": (16, 34, 8, 29), "span": (11, 33), "inflate": 0.4},      # head
    {"view": "right", "box": (25, 32, 0, 8), "span": (19, 24)},       # red nose
    {"view": "front", "box": (17, 25, 0, 13), "span": (11, 18), "inflate": 0.5},      # left ear, thin
    {"view": "front", "box": (17, 25, 31, 44), "span": (11, 18), "inflate": 0.5},     # right ear
    {"view": "front", "box": (0, 16, 7, 37), "span": (21, 25), "outside": True},       # antlers
    {"view": "right", "box": (35, 47, 6, 26), "span": (13, 31), "inflate": 1},       # fluff collar
    {"view": "right", "box": (36, 49, 16, 48), "span": (12, 32), "inflate": 0.8},     # torso, narrower than the collar
    {"view": "right", "box": (32, 36, 39, 48), "span": (15, 29), "inflate": 1},     # tail puff
    {"view": "right", "box": (50, 59, 16, 24), "span": (12, 19), "inflate": 0.4},     # front legs
    {"view": "right", "box": (50, 59, 16, 24), "span": (26, 33), "inflate": 0.4},
    {"view": "right", "box": (50, 59, 35, 43), "span": (12, 19), "inflate": 0.4},     # back legs
    {"view": "right", "box": (50, 59, 35, 43), "span": (26, 33), "inflate": 0.4},
]
SHAPES = [{"c": (3, 13, 11), "r": (3.2, 3.2, 3), "p": 2.3}, {"c": (41, 13, 11), "r": (3.2, 3.2, 3), "p": 2.3}]   # snow-cloud puffs
SPIKES = [  # thicken the antler beams and tines (square, same ice blue)
    {"a": (8.5, 23, 11), "b": (8.5, 23, 2), "r": 2.6, "r_tip": 2.6, "square": True, "colour": "#79c0f2", "colour_to": "#a9dcf9"},
    {"a": (35.5, 23, 11), "b": (35.5, 23, 2), "r": 2.6, "r_tip": 2.6, "square": True, "colour": "#79c0f2", "colour_to": "#a9dcf9"},
    {"a": (12, 23, 14), "b": (10, 23, 10), "r": 2.4, "r_tip": 2.4, "square": True, "colour": "#79c0f2", "colour_to": "#a9dcf9"},
    {"a": (32, 23, 14), "b": (34, 23, 10), "r": 2.4, "r_tip": 2.4, "square": True, "colour": "#79c0f2", "colour_to": "#a9dcf9"},
    {"a": (14, 23, 14), "b": (16, 23, 5), "r": 2.2, "r_tip": 2.2, "square": True, "colour": "#79c0f2", "colour_to": "#a9dcf9"},
    {"a": (30, 23, 14), "b": (27, 23, 5), "r": 2.2, "r_tip": 2.2, "square": True, "colour": "#79c0f2", "colour_to": "#a9dcf9"},
    {"a": (13, 23, 12), "b": (18, 23, 6), "r": 2.0, "r_tip": 2.0, "square": True, "colour": "#79c0f2", "colour_to": "#a9dcf9"},
]
FINE = 4
# moving parts, in the recipe's cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "chimeR", "front": (5, 20), "right": (18, 28), "rows": (0, 14), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "chimeL", "front": (27, 44), "right": (18, 28), "rows": (0, 14), "pivot": "bottom"},
    {"name": "earR", "front": (0, 14), "right": (6, 17), "rows": (8, 16), "pivot": "bottom"},
    {"name": "earL", "front": (35, 47), "right": (6, 17), "rows": (8, 16), "pivot": "bottom"},
    {"name": "noseL", "front": (14, 29), "right": (0, 8), "rows": (25, 35), "pivot": "centre"},
    {"name": "tail", "front": (18, 34), "right": (38, 48), "rows": (31, 37), "pivot": "bottom"},
]
