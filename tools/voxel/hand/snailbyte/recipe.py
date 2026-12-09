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
    {"view": "right", "box": (10, 58, 19, 59), "span": (12, 30), "inflate": 0.5, "inflate_reach": 4},   # shell disc
    {"view": "right", "box": (32, 59, 0, 59), "span": (8, 34), "inflate": 1, "inflate_reach": 5},        # body and foot
    {"view": "right", "box": (22, 46, 0, 14), "span": (8, 34), "inflate": 1, "inflate_reach": 4},        # head
    {"view": "right", "box": (16, 31, 4, 18), "span": (10, 14)},                    # left eye stalk
    {"view": "right", "box": (16, 31, 4, 18), "span": (28, 32)},                    # right eye stalk
]
SHAPES = [
    {"c": (11, 7, 17.5), "r": (5.5, 5.5, 5.5), "p": 2.5},     # left eye
    {"c": (31.5, 7, 17.5), "r": (5.5, 5.5, 5.5), "p": 2.5},   # right eye
]
