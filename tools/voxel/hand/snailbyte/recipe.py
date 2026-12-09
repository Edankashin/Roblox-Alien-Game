"""Snailbyte recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A snail made of parts: a thick mechanical disc shell (side view, narrower than tall), a long soft body and foot, a head,
two eye stalks with eyes, and an antenna light on the shell. Each part is a volume with its own width."""
BLOCKS_TALL = 60
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 42), ("right", 0, 59, 0, 59)]
VOLUMES = [
    {"view": "right", "box": (0, 10, 28, 37), "span": (18, 24)},                      # antenna light
    {"view": "right", "box": (10, 58, 19, 59), "span": (8, 35), "inflate": 1, "inflate_reach": 6},   # shell disc
    {"view": "right", "box": (32, 59, 0, 40), "span": (8, 35), "inflate": 1, "inflate_reach": 5},        # body and foot
    {"view": "right", "box": (32, 59, 38, 59), "span": (8, 35), "span_to": (16, 27), "along": "cols", "inflate": 1, "inflate_reach": 4},   # tail taper
    {"view": "right", "box": (28, 46, 0, 14), "span": (10, 32), "inflate": 1, "inflate_reach": 4},        # head
    {"view": "right", "box": (18, 31, 6, 18), "span": (10, 15)},                    # left eye stalk
    {"view": "right", "box": (18, 31, 6, 18), "span": (27, 32)},                    # right eye stalk
]
SHAPES = [
    {"c": (11, 7, 13.5), "r": (5.5, 5.5, 5.5), "p": 2.0, "outside": True, "colour": "#F6E3BC"},     # left eye
    {"c": (31.5, 7, 13.5), "r": (5.5, 5.5, 5.5), "p": 2.0, "outside": True, "colour": "#F6E3BC"},   # right eye
]
gstalk = lambda r, g, b: not (g > r and g > b + 20)
FILL = [("front", 19, 27, 8, 16, "#9DE8B0", gstalk), ("front", 19, 27, 27, 35, "#9DE8B0", gstalk)]
FINE = 4
