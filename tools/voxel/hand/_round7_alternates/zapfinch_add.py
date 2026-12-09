"""Zapfinch recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells (84-row map), inclusive.
Textured parts: the tail fan is one thin plate from the front view, body, neck and head are side-view volumes, legs and
feet are small volumes, antennae are two thin spikes. Detail comes from the board's own pixels (FINE)."""
BLOCKS_TALL = 84
ROUND = 2.5
CHUNK = 2
COLOURS = 160
TWO_SCALE = 55
LINE_EVERY = 2
FINE = 4
CRUMBS = 8
YEL = "#F7D31C"
CYAN = "#3CC6E0"

TRIM = [("front", 0, 83, 0, 74), ("right", 0, 83, 0, 73)]

VOLUMES = [
    # tail fan: one thin plate at the bird's back, both faces show the board's feathers
    {"view": "front", "box": (0, 66, 0, 74), "span": (53, 56), "outside": True},  # outside: the right view's outline must not cut the fan's tufts and side feathers
    # body and head and neck, side view, plump
    {"view": "right", "box": (27, 46, 0, 29), "span": (30, 45), "inflate": 1, "inflate_reach": 5},
    {"view": "right", "box": (34, 70, 12, 52), "span": (26, 49), "inflate": 1, "inflate_reach": 8},
    # neck plumes standing up behind the neck
    {"view": "right", "box": (0, 36, 39, 53), "span": (33, 44), "inflate": 1},
    # legs
    {"view": "front", "box": (68, 79, 30, 37), "span": (34, 42), "inflate": 0.5},
    {"view": "front", "box": (68, 79, 42, 49), "span": (34, 42), "inflate": 0.5},
    # feet (flat toes)
    {"view": "front", "box": (79, 82, 26, 37), "span": (30, 44)},
    {"view": "front", "box": (79, 82, 42, 53), "span": (30, 44)},
]

SPIKES = [
    {"a": (33, 31, 28), "b": (30, 30, 11), "r": 1.3, "r_tip": 1.7, "colour": YEL, "colour_to": CYAN, "square": True},
    {"a": (43, 33, 28), "b": (46, 32, 11), "r": 1.3, "r_tip": 1.7, "colour": YEL, "colour_to": CYAN, "square": True},
    # thicker yellow legs (added over the board's legs)
    {"a": (33, 38, 66), "b": (33, 38, 80), "r": 3.2, "r_tip": 3.6, "colour": YEL, "square": True},
    {"a": (45, 38, 66), "b": (45, 38, 80), "r": 3.2, "r_tip": 3.6, "colour": YEL, "square": True},
    # three toes each, cyan tips, spreading forward and sideways
    {"a": (33, 38, 81), "b": (33, 28, 82), "r": 2, "r_tip": 1.5, "colour": YEL, "colour_to": CYAN, "square": True},
    {"a": (33, 38, 81), "b": (27, 31, 82), "r": 1.8, "r_tip": 1.4, "colour": YEL, "colour_to": CYAN, "square": True},
    {"a": (33, 38, 81), "b": (39, 31, 82), "r": 1.8, "r_tip": 1.4, "colour": YEL, "colour_to": CYAN, "square": True},
    {"a": (45, 38, 81), "b": (45, 28, 82), "r": 2, "r_tip": 1.5, "colour": YEL, "colour_to": CYAN, "square": True},
    {"a": (45, 38, 81), "b": (39, 31, 82), "r": 1.8, "r_tip": 1.4, "colour": YEL, "colour_to": CYAN, "square": True},
    {"a": (45, 38, 81), "b": (51, 31, 82), "r": 1.8, "r_tip": 1.4, "colour": YEL, "colour_to": CYAN, "square": True},
]
# moving parts: front columns (viewer's left = alien's right), right columns (0 = face side), rows
PARTS = [
    {"name": "legR", "front": (22, 38), "right": (0, 70), "rows": (70, 86), "pivot": "top"},
    {"name": "legL", "front": (38, 56), "right": (0, 70), "rows": (70, 86), "pivot": "top"},
    {"name": "wingR", "front": (0, 20), "right": (40, 59), "rows": (29, 63), "pivot": "centre"},
    {"name": "wingL", "front": (58, 76), "right": (40, 59), "rows": (29, 63), "pivot": "centre"},
    {"name": "tail", "front": (21, 57), "right": (46, 59), "rows": (0, 68), "pivot": "bottom"},
]
