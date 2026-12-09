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
# moving parts: front columns (viewer's left = alien's right), right columns (0 = face side), rows
PARTS = [
    {"name": "legFR", "front": (0, 13), "right": (0, 30), "rows": (46, 55), "pivot": "top"},
    {"name": "legFL", "front": (44, 55), "right": (0, 30), "rows": (46, 55), "pivot": "top"},
    {"name": "legBR", "front": (0, 13), "right": (31, 70), "rows": (46, 55), "pivot": "top"},
    {"name": "legBL", "front": (44, 55), "right": (31, 70), "rows": (46, 55), "pivot": "top"},
]
