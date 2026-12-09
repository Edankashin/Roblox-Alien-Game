"""Moop recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 54 rows."""
BLOCKS_TALL = 54
ROUND = 3.4          # the board's body is a rounded box, not a ball
SMOOTH = 2           # no one-row ridges
COLOURS = 72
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
PARTS = [
    {"name": "leafR", "front": (6, 23), "right": (13, 32), "rows": (5, 13), "pivot": "bottom"},
    {"name": "leafL", "front": (29, 52), "right": (18, 39), "rows": (-4, 13), "pivot": "bottom"},
    {"name": "legFR", "front": (9, 21), "right": (7, 20), "rows": (47, 54), "pivot": "top"},
    {"name": "legFL", "front": (27, 40), "right": (7, 20), "rows": (47, 54), "pivot": "top"},
    {"name": "legBR", "front": (9, 21), "right": (23, 35), "rows": (47, 54), "pivot": "top"},
    {"name": "legBL", "front": (27, 40), "right": (23, 35), "rows": (47, 54), "pivot": "top"},
]
SPIKES = [
    {"a": (38, 30, 3), "b": (48, 33, -1), "r": 4.0, "r_tip": 0.8, "colour": "#b4de2c", "colour_to": "#d2ee34"},   # swept tip of the big leaf
    {"a": (27, 30, 5), "b": (46, 32, -2), "r": 1.0, "r_tip": 0.8, "colour": "#3f8a1e", "square": True},   # centre vein, proud of the top face
]
