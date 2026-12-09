"""Buzzlebee recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 40 rows.
A boxy bee body with a satchel behind (the base keeps both), six legs (the base's runs) and two wings: side-view cells, each
with its own width; the front outline gives the V they stand in."""
BLOCKS_TALL = 40
ROUND = 3.6
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 11, 0, 27), ("front", 34, 39, 0, 27), ("right", 34, 39, 0, 40)]
LEG = "#43295c"
SHAPES = [{"c": (fc, rc, 36.5), "r": (2.3, 2.3, 3.6), "p": 3.5, "paint": True, "colour": LEG, "outside": True}
          for fc in (6.5, 20.5) for rc in (12, 21.5, 30.5)]
RELIEF = [{"view": "right", "box": (11, 33, 28, 40), "amount": 3,
           "test": lambda r, g, b: (g > r + 15 and g > b + 25) or (b > r + 30 and g > r + 20)}]
VOLUMES = [
    {"view": "right", "box": (0, 14, 19, 40), "span": (2, 12)},     # wing on the alien's right
    {"view": "right", "box": (0, 14, 19, 40), "span": (15, 25)},    # wing on the alien's left
]
FINE = 4
SPROUT = [{"c": (fc, 34, 18), "r": (1.6, 3.4, 2.0), "p": 4, "paint": True, "colour": "#8fcf2a", "outside": True} for fc in (0.2, 26.8)] + \
         [{"c": (fc, 34, 25), "r": (1.6, 1.6, 4.5), "p": 4, "paint": True, "colour": "#7fb6c8", "outside": True} for fc in (0.2, 26.8)]
SHAPES += SPROUT
# added: longer legs with wider feet, as the reference's stepped boots
SHAPES += [{"c": (fc, rc, 40.0), "r": (2.4, 2.4, 5.0), "p": 4, "paint": True, "colour": LEG, "outside": True}
           for fc in (6.5, 20.5) for rc in (12, 21.5, 30.5)]
SHAPES += [{"c": (fc, rc, 44.0), "r": (3.2, 3.2, 1.8), "p": 4, "paint": True, "colour": "#563675", "outside": True}
           for fc in (6.5, 20.5) for rc in (12, 21.5, 30.5)]
PARTS = [
    {"name": "wingR", "front": (2, 10), "right": (18, 41), "rows": (0, 10), "pivot": "bottom"},   # the alien's right is the viewer's left
    {"name": "wingL", "front": (20, 28), "right": (18, 41), "rows": (0, 10), "pivot": "bottom"},
]
