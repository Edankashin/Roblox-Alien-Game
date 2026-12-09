"""Pengoo recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 36 rows.
A penguin made of parts: head, torso, wings, feet, beak, a rolled mat on top, an orange strap arch and a brown backpack."""
BLOCKS_TALL = 36
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
TRIM = [("front", 0, 35, 0, 34), ("right", 0, 35, 0, 36)]
VOLUMES = [
    {"view": "right", "box": (8, 21, 4, 24), "span": (5, 30)},          # head
    {"view": "right", "box": (22, 33, 4, 25), "span": (8, 26)},         # torso
    {"view": "right", "box": (12, 29, 23, 36), "span": (7, 28)},        # backpack
    {"view": "right", "box": (0, 9, 20, 36), "span": (5, 30)},          # rolled mat: a cylinder along the width, spiral at the ends
    {"view": "front", "box": (6, 8, 5, 29), "span": (17, 21), "paint": "#EE8A18", "mix": 0.3, "test": lambda r, g, b: r > 150 and b < 110},          # strap arch over the head
    {"view": "front", "box": (8, 14, 3, 7), "span": (16, 22), "paint": "#E58516", "mix": 0.3, "test": lambda r, g, b: r > 120 and b < 110},          # headphone sides
    {"view": "front", "box": (8, 14, 27, 31), "span": (16, 22), "paint": "#E58516", "mix": 0.3, "test": lambda r, g, b: r > 120 and b < 110},
    {"view": "front", "box": (21, 30, 0, 6), "span": (10, 19), "inflate": 0.25},    # wings
    {"view": "front", "box": (21, 30, 28, 34), "span": (10, 19), "inflate": 0.25},
    {"view": "right", "box": (17, 21, 0, 4), "span": (15, 19)},         # beak
    {"view": "right", "box": (32, 35, 7, 19), "span": (7, 14)},         # feet
    {"view": "right", "box": (32, 35, 7, 19), "span": (20, 27)},
]
FILL = [("front", 7, 12, 5, 30, "#4A3A68", lambda r, g, b: b > r and g > 90 and b > 150),   # roll-blue speckle on the head top
    # side views carry the eye whites, pupils and cheek: streaks on the head flank, to the skin tone
    ("right", 8, 21, 2, 11, "#4B3964", lambda r, g, b: min(r, g, b) > 150 or (r < 75 and g < 70 and b < 80)),
    ("left", 8, 21, 2, 11, "#4B3964", lambda r, g, b: min(r, g, b) > 150 or (r < 75 and g < 70 and b < 80))]

# moving parts, in recipe cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "wingR", "front": (0, 6), "right": (8, 26), "rows": (19, 31), "pivot": "top"},
    {"name": "wingL", "front": (31, 40), "right": (8, 26), "rows": (19, 31), "pivot": "top"},
    {"name": "legR", "front": (6, 16), "right": (2, 21), "rows": (33, 38), "pivot": "top"},
    {"name": "legL", "front": (20, 29), "right": (2, 21), "rows": (33, 38), "pivot": "top"},
]
