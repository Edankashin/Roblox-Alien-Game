"""Moop recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 54 rows."""
BLOCKS_TALL = 54
ROUND = 3.4          # the board's body is a rounded box, not a ball
SMOOTH = 2           # no one-row ridges
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55   # calm big blocks flat, detail fine
LINE_EVERY = 2   # edge lines on the big blocks
TONE = (1.06, 1.15)
CHUNK = 2
CLEAR = [("front", 48, 53, 20, 28), ("back", 48, 53, 20, 28), ("right", 48, 53, 18, 26), ("left", 48, 53, 16, 24)]   # ground glare between the feet, not the creature
white = lambda r, g, b: r > 215 and g > 205 and b > 195
flower = lambda r, g, b: (r > 225 and b > 150 and g < r - 20) or white(r, g, b) or (r > 230 and g > 170 and b < 120)
RELIEF = [
    {"view": "front", "box": (26, 42, 6, 44), "test": lambda r, g, b: white(r, g, b) or (b > g and b > 60 and r < 90), "amount": 1},   # eye frames and eyes stand one cube proud
]
for _v in ("front", "right", "back", "left"):
    RELIEF.append({"view": _v, "box": (16, 30, 0, 50), "test": flower, "amount": 2})   # flowers sit on the surface
FINE = 4

# sprout: trim the board's slab, rebuild stem and the two leaves as thin sheets
TRIM = [("front", 0, 16, 0, 48), ("right", 0, 16, 0, 42)]
VOLUMES = [
    {"view": "front", "box": (14, 17, 24, 27), "span": (20, 25), "outside": True, "paint": "#4C9A22"},   # stem
    {"view": "front", "box": (0, 13, 26, 44), "span": (21, 27), "span_to": (18, 24), "outside": True, "paint": "#A8DA18", "mix": 0.3},   # big leaf, swept up and right
    {"view": "front", "box": (7, 13, 11, 24), "span": (19, 23), "outside": True, "paint": "#8CCB1E", "mix": 0.3},   # small leaf, left
    {"view": "right", "box": (17, 20, 3, 40), "span": (7, 41), "paint": "#7FC225", "mix": 0.45},   # calm crown, flowers kept
]
