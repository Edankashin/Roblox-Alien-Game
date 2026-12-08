"""Pebblet's recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive."""
BLOCKS_TALL = 31
ROUND = 2.5
COLOURS = 56
TONE = (1.08, 1.2)
TOP_AVOID = lambda r, g, b: g > r * 1.12 and g > b * 1.5

green = lambda r, g, b: g > r * 1.12 and g > b * 1.5
peach = lambda r, g, b: r > 185 and g > 140 and b < g and r - b > 45
TRIM = [("right", 13, 18, 0, 3), ("right", 19, 23, 0, 2)]   # the eye and the tongue and cheek stick out of the face
RELIEF = [
    {"view": "front", "box": (12, 19, 15, 23), "test": lambda r, g, b: not (95 < r < 200 and abs(r - b) < 45 and g < r) and not (60 < r < 120 and g < 40), "amount": 2, "flat": True},  # eye: everything that is not stone
    {"view": "front", "box": (20, 24, 12, 16), "test": lambda r, g, b: r > 200 and g < 150, "amount": 1},  # tongue
    {"view": "front", "box": (18, 23, 0, 26), "test": peach, "amount": 1},   # cheeks and the flank spiral
    {"view": "back", "box": (14, 23, 6, 20), "test": peach, "amount": 1},    # spiral on the back
]
for _v in ("front", "right", "back", "left"):
    RELIEF.append({"view": _v, "box": (8, 26, 0, 30), "test": green, "amount": 1})   # moss stands one cube proud

STONE, BLACK = "#B6A2BD", "#18121A"
PIXELS = [("front", 16, 9, BLACK), ("front", 16, 10, BLACK), ("front", 16, 11, BLACK), ("front", 17, 8, BLACK), ("front", 17, 12, BLACK),
          ("front", 17, 9, STONE), ("front", 17, 10, STONE), ("front", 17, 11, STONE)]   # the closed eye: an arch, ends drooping
MOUTH = "#5A1020"
PIXELS += [("front", 20, c, MOUTH) for c in range(12, 18)] + [("front", 19, 11, MOUTH), ("front", 19, 18, MOUTH), ("front", 21, 12, MOUTH), ("front", 21, 17, MOUTH)]
