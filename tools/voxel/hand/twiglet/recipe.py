"""Twiglet recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A four-legged creature: front width times side depth would fill a slab as wide as the head along the whole body. So the base is
trimmed away and every part is a VOLUME: the cells of the side view inside a box, given their own width (front columns). The
four outlines still cut every volume to shape."""
BLOCKS_TALL = 40
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 25), ("right", 0, 39, 0, 45)]
CLEAR = [("right", 31, 39, 25, 32), ("left", 31, 39, 13, 20)]   # the board's side views show a third leg between the pairs; the creature has four
VOLUMES = [
    {"view": "right", "box": (16, 26, 0, 15), "span": (4, 20)},      # head
    {"view": "right", "box": (19, 30, 13, 41), "span": (5, 19)},     # torso, narrower than the head
    {"view": "right", "box": (17, 24, 36, 45), "span": (9, 15), "inflate": 1},    # tail
    {"view": "front", "box": (0, 10, 0, 25), "span": (0, 12)},       # antennae: the side outline gives their lean
    {"view": "right", "box": (31, 39, 14, 20), "span": (4, 9)},      # front legs
    {"view": "right", "box": (31, 39, 14, 20), "span": (15, 19)},
    {"view": "right", "box": (31, 39, 33, 39), "span": (4, 9)},      # back legs
    {"view": "right", "box": (31, 39, 33, 39), "span": (15, 19)},
]
SHAPES = [{"c": (13, 14.5, 14.5), "r": (13.5, 15.5, 3.3), "p": 2.2, "paint": True, "colour": "#82C81C"},
          {"c": (13, 14.5, 12.5), "r": (8, 9, 3.0), "p": 2.0, "paint": True, "colour": "#9FDD28"},
          {"c": (13, 14.5, 11.6), "r": (0.8, 13, 1.0), "p": 3.0, "paint": True, "colour": "#5FA812", "outside": True},
          {"c": (8.5, 12, 11.9), "r": (5, 0.8, 1.0), "p": 3.0, "paint": True, "colour": "#5FA812", "outside": True},
          {"c": (17.5, 12, 11.9), "r": (5, 0.8, 1.0), "p": 3.0, "paint": True, "colour": "#5FA812", "outside": True},
          {"c": (8.5, 18, 11.9), "r": (5, 0.8, 1.0), "p": 3.0, "paint": True, "colour": "#5FA812", "outside": True},
          {"c": (17.5, 18, 11.9), "r": (5, 0.8, 1.0), "p": 3.0, "paint": True, "colour": "#5FA812", "outside": True}]   # leaf canopy: a flat round disc, cut by the outlines
FINE = 4
