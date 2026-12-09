"""Kettlepuff recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 44 rows.
A round pot (the base keeps it) with a spout on the alien's right and a handle on its left, both thin: volumes from the front view.
The board's side views are turned a little and show the spout as if it pointed forward; the front view is followed."""
BLOCKS_TALL = 44
ROUND = 3.0
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 12, 33, 0, 12), ("front", 13, 37, 49, 59), ("right", 12, 37, 0, 9)]
CLEAR = [("front", 18, 30, 49, 54), ("back", 18, 30, 5, 10),     # the hole in the handle
         ("front", 41, 43, 23, 37), ("back", 41, 43, 22, 38), ("right", 41, 43, 21, 32), ("left", 41, 43, 12, 24)]   # ground shadow between the feet
VOLUMES = [
    {"view": "front", "box": (12, 33, 0, 14), "span": (22, 31), "carve": False},     # spout
    {"view": "front", "box": (13, 37, 47, 59), "span": (24, 30), "carve": False},    # handle
]
SPIKES = [
    {"a": (11, 24, 30), "b": (5, 22, 17), "r": 3.4, "r_tip": 3.0, "colour": "#F2E3C4", "colour_to": "#F6E9CC", "square": True},   # thick cream spout pipe
    {"a": (5, 22, 17), "b": (4, 22, 15), "r": 3.0, "r_tip": 3.0, "colour": "#4A2A1E", "square": True},   # dark cap
]
notred = lambda r, g, b: not (r > 150 and g < 90)
FILL = [("right", 10, 38, 0, 22, "#C8262C", notred), ("left", 10, 38, 22, 44, "#C8262C", notred)]   # the turned side views painted the spout onto the flank
FINE = 4
# moving parts: front columns, right columns, rows
PARTS = [
    {"name": "lid", "front": (14, 48), "right": (11, 41), "rows": (0, 9), "pivot": "bottom"},
    {"name": "handle", "front": (51, 62), "right": (0, 48), "rows": (14, 38), "pivot": "top"},
]
