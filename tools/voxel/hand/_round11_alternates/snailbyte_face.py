"""Snailbyte recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A snail made of parts: a thick mechanical disc shell (side view, narrower than tall), a long soft body and foot, a head,
two eye stalks with eyes, and an antenna light on the shell. Each part is a volume with its own width."""
BLOCKS_TALL = 60
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 42), ("right", 0, 59, 0, 59)]
VOLUMES = [
    {"view": "right", "box": (0, 10, 28, 37), "span": (18, 24)},                      # antenna light
    {"view": "right", "box": (10, 58, 19, 59), "span": (9, 34), "inflate": 1, "inflate_reach": 2},   # shell disc
    {"view": "right", "box": (32, 59, 0, 40), "span": (8, 35), "inflate": 1, "inflate_reach": 3},        # body and foot
    {"view": "right", "box": (32, 59, 38, 59), "span": (8, 35), "span_to": (16, 27), "along": "cols", "inflate": 1, "inflate_reach": 4},   # tail taper
    {"view": "right", "box": (28, 46, 0, 14), "span": (10, 32), "inflate": 1, "inflate_reach": 4},        # head
]
SHAPES = [
    {"c": (12, 7, 26), "r": (1.4, 1.4, 7.5), "p": 2.0, "outside": True, "paint": True, "colour": "#9DE8B0"},   # left stalk
    {"c": (31, 7, 26), "r": (1.4, 1.4, 7.5), "p": 2.0, "outside": True, "paint": True, "colour": "#9DE8B0"},   # right stalk
    {"c": (11, 7, 13.5), "r": (6, 6, 6), "p": 2.0, "outside": True, "colour": "#F6E3BC"},     # left eye
    {"c": (31.5, 7, 13.5), "r": (6, 6, 6), "p": 2.0, "outside": True, "colour": "#F6E3BC"},   # right eye
]
SPIKES = [
    {"a": (21, 32, 10), "b": (21, 32, 4), "r": 1.2, "r_tip": 1.2, "square": True, "colour": "#8FDB3A"},    # antenna stalk
    {"a": (21, 32, 3), "b": (21, 32, 1), "r": 2.6, "r_tip": 2.6, "square": True, "colour": "#D5F54A", "colour_to": "#B6EE2E"},   # lime light cube
]
SHAPES += [
    {"c": (21, 32, 10), "r": (8, 8, 1.5), "p": 3.0, "outside": True, "paint": True, "colour": "#9A9AAE"},   # upper turret disc
    {"c": (21, 32, 12), "r": (10, 10, 1.5), "p": 3.0, "outside": True, "paint": True, "colour": "#2FB5B0"},  # teal band disc
]
SHAPES += [
    {"c": (11, 36, 15), "r": (4, 7, 3), "p": 4.0, "outside": True, "paint": True, "colour": "#B3B3C4"},   # gear plate, shell top left
    {"c": (31, 36, 15), "r": (4, 7, 3), "p": 4.0, "outside": True, "paint": True, "colour": "#B3B3C4"},   # gear plate, shell top right
    {"c": (21, 44, 17), "r": (9, 3, 4), "p": 4.0, "outside": True, "paint": True, "colour": "#A8A8BC"},   # gear plate, shell back rim
]
gstalk = lambda r, g, b: not (g > r and g > b + 20)
FILL = [("front", 19, 27, 8, 16, "#9DE8B0", gstalk), ("front", 19, 27, 27, 35, "#9DE8B0", gstalk)]
stray = lambda r, g, b: (g > r + 15 and g > b - 10) or (r > 180 and g > 150 and b < 120)
FILL += [("front", 12, 27, 13, 30, "#7D869E", stray)]
FINE = 4
CLEAR = [("front", 22, 26, 2, 3), ("right", 36, 46, 50, 59)]
eyecol = lambda r, g, b: (r + g + b < 200) or (g > 170 and b < 120 and r > 100) or (r > 235 and g > 235 and b > 235)
STAMP = [("front", 10, 21, 6, 18, eyecol), ("front", 10, 21, 25, 37, eyecol)]
# moving parts, in 60-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "feelerR", "front": (6, 19), "right": (3, 12), "rows": (8, 28), "pivot": "bottom"},    # the alien's right is the viewer's left
    {"name": "feelerL", "front": (26, 38), "right": (3, 12), "rows": (8, 28), "pivot": "bottom"},
    {"name": "antenna", "front": (18, 24), "right": (27, 37), "rows": (0, 9), "pivot": "bottom"},   # light on the shell
]
