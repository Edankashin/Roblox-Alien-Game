"""Chipmole recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 44 rows."""
BLOCKS_TALL = 44
ROUND = 3.6
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
cream = lambda r, g, b: r > 190 and g > 170 and b > 120 and r - b < 90
nose = lambda r, g, b: r > 150 and g > 100 and b > 60 and r - b > 50 and r < 240 and g < 190
RELIEF = [
    {"view": "front", "box": (24, 33, 16, 32), "test": nose, "amount": 1},   # snout and nose
]
CREAM = "#F0DDB4"
FILL = [("front", 26, 31, 0, 15, "#7A4B2E", lambda r, g, b: r > 120 and b < 120),
        ("front", 26, 31, 32, 47, "#7A4B2E", lambda r, g, b: r > 120 and b < 120),
        ("front", 31, 43, 0, 47, "#4A2A1A", cream), ("right", 24, 43, 0, 14, "#4A2A1A", cream),
        ("left", 24, 43, 0, 14, "#4A2A1A", cream)]   # the board's cream under the claws becomes shadow; the claws are shapes
SHAPES = []
for _c in (3.2, 8.8, 14.4, 32.6, 38.2, 43.8):   # claw fingers, forward and down
    SHAPES.append({"c": (_c, 5 + (1 if _c in (8.8, 38.2) else 0), 38.5), "r": (1.6, 7, 5.2), "p": 4, "paint": True, "colour": CREAM, "outside": True})
SHAPES.append({"c": (23.5, 9, 28), "r": (5, 4.5, 3), "p": 4, "paint": True, "colour": "#C99468", "outside": True})
SHAPES.append({"c": (23.5, 5.5, 29), "r": (3.8, 2.5, 2.6), "p": 4, "paint": True, "colour": "#D9967C", "outside": True})
SHAPES.append({"c": (23.5, 2.5, 29.5), "r": (3.4, 2.3, 2.2), "p": 4, "paint": True, "colour": "#E0907A", "outside": True})
BROWNS = ["#5A3320", "#6B3F26", "#4A2A1A", "#7A4B2E"]
SPIKES = []
_i = 0
for _row, _edge in ((10, 38), (15, 42), (20, 46), (26, 48), (32, 48)):   # rows of quills on the back, leaning back and up
    for _k, _c in enumerate((7, 14, 21, 28, 35, 41) if _i % 2 == 0 else (10, 17, 24, 31, 38)):
        if _row <= 15 and (_c < 12 or _c > 36):
            continue
        SPIKES.append({"a": (_c, _edge - 9, _row + 1), "b": (_c, _edge + 1, _row - 2), "r": 3.0, "r_tip": 1.5, "colour": BROWNS[(_k + _i) % 4]})
    _i += 1
for _c, _cb, _row, _col in ((8, 3, 18, "#5A3320"), (15, 11, 14, "#6B3F26"), (22, 20, 12, "#4A2A1A"), (29, 28, 12, "#6B3F26"), (36, 37, 14, "#5A3320"), (42, 45, 18, "#7A4B2E")):
    SPIKES.append({"a": (_c, 30, _row + 4), "b": (_cb, 46, _row - 8), "r": 2.5, "r_tip": 1.5, "square": True, "colour": _col})   # chunky quills of the mane behind the helmet
# moving parts: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "pickR", "front": (0, 18), "right": (0, 13), "rows": (31, 44), "pivot": "top"},   # the alien's right is the viewer's left
    {"name": "pickL", "front": (35, 48), "right": (0, 13), "rows": (31, 44), "pivot": "top"},
]
