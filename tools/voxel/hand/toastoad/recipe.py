"""Toastoad recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 54 rows.
Frog head in front, rock shell with moss and flowers on the back, four short legs."""
BLOCKS_TALL = 54
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
TRIM = [("front", 0, 53, 0, 51), ("right", 0, 53, 0, 64)]
VOLUMES = [
    {"view": "right", "box": (17, 48, 0, 24), "span": (3, 48), "inflate": 0.5},     # head
    {"view": "right", "box": (28, 48, 20, 60), "span": (6, 45), "inflate": 0.7, "paint": "#7fc41f", "mix": 0.3},    # body under the shell
    {"view": "right", "box": (2, 40, 20, 64), "span": (11, 42), "inflate": 0.8, "paint": "#85695e", "keep": lambda r, g, b: (r > 200 and b < 120) or (g > r + 20 and g > b + 40)},    # shell
    {"view": "front", "box": (46, 53, 1, 17), "span": (13, 30), "inflate": 0.5},    # legs
    {"view": "front", "box": (46, 53, 1, 17), "span": (38, 50), "inflate": 0.5},
    {"view": "front", "box": (46, 53, 34, 50), "span": (13, 30), "inflate": 0.5},
    {"view": "front", "box": (46, 53, 34, 50), "span": (38, 50), "inflate": 0.5},
]
CHUNK = 2
_stray = lambda r, g, b: (r + g + b < 330) or (r > 200 and g > 190 and b > 120)   # eye whites and pupils the side views paint onto the head's flank
FILL = [("right", 19, 30, 0, 24, "#a9cf1c", _stray), ("left", 19, 30, 0, 24, "#a9cf1c", _stray)]
# added: orange flower on the shell's right flank (cross of petals round a centre), and feet with toes under the four legs
_OR = "#f7a21b"
def _petal(fc, rc, row, col):
    return {"c": (fc, rc, row), "r": (1.6, 1.6, 1.6), "p": 4, "paint": True, "colour": col, "outside": True}
SPIKES = [
    {"a": (5, 12, 53), "b": (5, 6, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (9, 12, 53), "b": (9, 6, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (13, 12, 53), "b": (13, 6, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (5, 41, 53), "b": (5, 35, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (9, 41, 53), "b": (9, 35, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (13, 41, 53), "b": (13, 35, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (38, 12, 53), "b": (38, 6, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (42, 12, 53), "b": (42, 6, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (46, 12, 53), "b": (46, 6, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (38, 41, 53), "b": (38, 35, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (42, 41, 53), "b": (42, 35, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
    {"a": (46, 41, 53), "b": (46, 35, 53), "r": 1.6, "r_tip": 1.4, "colour": "#9ad92a", "square": True},
]
SHAPES = [
    _petal(1, 38, 24, "#e8731a"),
    _petal(1, 35, 24, _OR), _petal(1, 41, 24, _OR), _petal(1, 38, 21, _OR), _petal(1, 38, 27, _OR),
    {"c": (9, 18, 52), "r": (7, 6, 1.6), "p": 4, "paint": True, "colour": "#7fc41f", "outside": True},
    {"c": (42, 18, 52), "r": (7, 6, 1.6), "p": 4, "paint": True, "colour": "#7fc41f", "outside": True},
    {"c": (9, 47, 52), "r": (7, 6, 1.6), "p": 4, "paint": True, "colour": "#7fc41f", "outside": True},
    {"c": (42, 47, 52), "r": (7, 6, 1.6), "p": 4, "paint": True, "colour": "#7fc41f", "outside": True},
]
# moving parts: front columns (viewer's left = alien's right), right columns (0 = face side), rows
PARTS = [
    {"name": "legFR", "front": (-5, 17), "right": (0, 30), "rows": (46, 55), "pivot": "top"},
    {"name": "legFL", "front": (34, 56), "right": (0, 30), "rows": (46, 55), "pivot": "top"},
    {"name": "legBR", "front": (-5, 17), "right": (31, 70), "rows": (46, 55), "pivot": "top"},
    {"name": "legBL", "front": (34, 56), "right": (31, 70), "rows": (46, 55), "pivot": "top"},
]
