"""Snowbun recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive.
42 rows. Parts: head (wide slab, face forward), body, tail puff, two leaning ears, four hand-placed feet."""
BLOCKS_TALL = 42
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4

FOOT = "#F3EDF4"
TRIM = [("front", 0, 41, 0, 37), ("right", 0, 41, 0, 50)]
VOLUMES = [
    # head: the front cells carry the face, depth 0..27 from the front
    {"view": "front", "box": (15, 35, 0, 37), "span": (0, 26), "inflate": 0.35, "inflate_reach": 3},
    # body behind the head
    {"view": "front", "box": (17, 35, 2, 35), "span": (19, 37), "inflate": 0.6, "inflate_reach": 4},
    # tail puff
    {"view": "right", "box": (14, 35, 33, 50), "span": (5, 32), "inflate": 1, "inflate_reach": 6},
    # ears: lean back going up (span at the top row first, then at the bottom row)
    {"view": "front", "box": (0, 14, 5, 17), "span": (26, 33), "span_to": (17, 24), "inflate": 0.5, "outside": True},
    {"view": "front", "box": (0, 14, 20, 34), "span": (26, 33), "span_to": (17, 24), "inflate": 0.5, "outside": True},
]
# feet: (front col, right col, row), radii (across, depth, tall); front feet under the head, back feet under the body
SHAPES = [
    {"c": (9.5, 8.0, 38.2), "r": (4.2, 4.2, 4.2), "p": 4, "paint": True, "colour": FOOT, "outside": True},
    {"c": (28.5, 8.0, 38.2), "r": (4.2, 4.2, 4.2), "p": 4, "paint": True, "colour": FOOT, "outside": True},
    {"c": (10.5, 30.0, 38.2), "r": (4.2, 4.2, 4.2), "p": 4, "paint": True, "colour": FOOT, "outside": True},
    {"c": (27.5, 30.0, 38.2), "r": (4.2, 4.2, 4.2), "p": 4, "paint": True, "colour": FOOT, "outside": True},
    # tail: a fluffy white cloud ball behind the rump, bumps on top and rear as in the reference
    {"c": (19.0, 41.0, 26.5), "r": (9.0, 8.5, 8.0), "p": 2.6, "paint": True, "colour": "#F7F2F6", "outside": True},
    {"c": (31.0, 40.0, 27.0), "r": (4.5, 5.0, 5.0), "p": 2.6, "paint": True, "colour": "#FBF7FA", "outside": True},
    {"c": (30.0, 44.5, 29.5), "r": (4.5, 5.0, 5.0), "p": 2.6, "paint": True, "colour": "#F7F2F6", "outside": True},
    {"c": (30.0, 43.0, 20.0), "r": (4.0, 4.5, 4.0), "p": 2.6, "paint": True, "colour": "#FBF7FA", "outside": True},
    {"c": (7.0, 43.0, 27.0), "r": (4.0, 5.0, 5.0), "p": 2.6, "paint": True, "colour": "#FBF7FA", "outside": True},
    {"c": (19.0, 47.0, 25.0), "r": (6.0, 3.5, 6.0), "p": 2.6, "paint": True, "colour": "#FBF7FA", "outside": True},
]
# the board drew the feet as grey ground shadow: make them white fur like the reference
FILL = [("front", 36, 41, 0, 37, "#E4D9EC"), ("right", 36, 41, 0, 50, "#E4D9EC")]
# moving parts: front columns, right columns, rows
PARTS = [
    {"name": "earR", "front": (4, 18), "right": (20, 34), "rows": (0, 10), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "earL", "front": (19, 34), "right": (20, 34), "rows": (0, 10), "pivot": "bottom"},
    {"name": "tail", "front": (8, 30), "right": (35, 50), "rows": (14, 37), "pivot": "centre"},
]
