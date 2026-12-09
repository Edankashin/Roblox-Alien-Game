"""Twiglet recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A four-legged creature: front width times side depth would fill a slab as wide as the head along the whole body. So the base is
trimmed away and every part is a VOLUME: the cells of the side view inside a box, given their own width (front columns). The
four outlines still cut every volume to shape."""
BLOCKS_TALL = 40
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 39, 0, 25), ("right", 0, 39, 0, 45)]
CLEAR = [("right", 31, 39, 25, 32), ("left", 31, 39, 13, 20)]   # the board's side views show a third leg between the pairs; the creature has four
VOLUMES = [
    {"view": "right", "box": (16, 26, 0, 15), "span": (4, 20)},      # head
    {"view": "right", "box": (19, 30, 13, 41), "span": (7, 17)},     # torso, narrower than the head
    {"view": "right", "box": (17, 24, 36, 45), "span": (10, 14)},    # tail
    {"view": "front", "box": (0, 10, 0, 25), "span": (0, 12)},       # antennae: the side outline gives their lean
    {"view": "right", "box": (31, 39, 14, 20), "span": (4, 9)},      # front legs
    {"view": "right", "box": (31, 39, 14, 20), "span": (15, 19)},
    {"view": "right", "box": (31, 39, 33, 39), "span": (4, 9)},      # back legs
    {"view": "right", "box": (31, 39, 33, 39), "span": (15, 19)},
]
SHAPES = [{"c": (13, 14.5, 14.5), "r": (13.5, 15.5, 5.5), "p": 2.3}]   # leaf canopy: a flat round disc, cut by the outlines
FINE = 4
VC = "#5f9a1c"   # vein green, darker than the leaf
SPIKES = [   # leaf veins: thin flush marks on the top face, centre vein plus side veins
    {"a": (13, 5, 12.0), "b": (13, 25, 12.0), "r": 0.7, "r_tip": 0.7, "colour": VC, "square": True},
    {"a": (13, 9, 12.0), "b": (6, 6, 12.0), "r": 0.6, "r_tip": 0.6, "colour": VC, "square": True},
    {"a": (13, 9, 12.0), "b": (20, 6, 12.0), "r": 0.6, "r_tip": 0.6, "colour": VC, "square": True},
    {"a": (13, 15, 12.0), "b": (5, 11, 12.0), "r": 0.6, "r_tip": 0.6, "colour": VC, "square": True},
    {"a": (13, 15, 12.0), "b": (21, 11, 12.0), "r": 0.6, "r_tip": 0.6, "colour": VC, "square": True},
    {"a": (13, 21, 12.0), "b": (6, 24, 12.0), "r": 0.6, "r_tip": 0.6, "colour": VC, "square": True},
    {"a": (13, 21, 12.0), "b": (20, 24, 12.0), "r": 0.6, "r_tip": 0.6, "colour": VC, "square": True},
]
PARTS = [
    {"name": "antennaR", "front": (2, 11), "right": (0, 12), "rows": (0, 9), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "antennaL", "front": (15, 25), "right": (0, 12), "rows": (0, 9), "pivot": "bottom"},
    {"name": "legFR", "front": (5, 11), "right": (14, 21), "rows": (31, 41), "pivot": "top"},
    {"name": "legFL", "front": (14, 21), "right": (14, 21), "rows": (31, 41), "pivot": "top"},
    {"name": "legBR", "front": (5, 11), "right": (35, 41), "rows": (31, 41), "pivot": "top"},
    {"name": "legBL", "front": (14, 21), "right": (35, 41), "rows": (31, 41), "pivot": "top"},
    {"name": "tail", "front": (0, 27), "right": (41, 47), "rows": (19, 26), "pivot": "top"},
]
