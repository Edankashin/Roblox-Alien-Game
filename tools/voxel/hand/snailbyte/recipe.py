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
    {"view": "right", "box": (10, 58, 17, 59), "span": (9, 33), "inflate": 0.5, "inflate_reach": 4},   # shell disc
    {"view": "right", "box": (30, 59, 0, 59), "span": (9, 33), "inflate": 1, "inflate_reach": 4},        # body and foot
    {"view": "right", "box": (16, 45, 0, 20), "span": (6, 36), "inflate": 1, "inflate_reach": 3},        # head
    {"view": "right", "box": (8, 30, 2, 17), "span": (5, 12)},                      # left eye stalk and eye
    {"view": "right", "box": (8, 30, 2, 17), "span": (28, 36)},                     # right eye stalk and eye
]
