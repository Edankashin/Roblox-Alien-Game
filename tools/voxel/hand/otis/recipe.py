"""Otis recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 52 rows.
An octopus of parts: glass helmet ball, two ear cups, a backpack with an antenna, a mantle, eight thick tentacles
(front pair, back pair, two side curls) painted purple with pink suckers."""
BLOCKS_TALL = 52
CHUNK = 2
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CRUMBS = 6
TRIM = [("front", 0, 51, 0, 62), ("right", 0, 51, 0, 51)]
pink = lambda r, g, b: r > 200 and g < 190 and b > 140 and r > g + 40
PU = "#9A50E0"
PK = "#F27AC0"
def tent(box, span, span_to=None):
    d = {"view": "front", "box": box, "span": span, "inflate": 1, "paint": PU, "mix": 0.35}
    if span_to:
        d["span_to"] = span_to
    p = dict(d)
    p["paint"] = PK
    p["test"] = pink
    return [d, p]
VOLUMES = []
VOLUMES += tent((36, 51, 14, 30), (6, 22), (0, 15))
VOLUMES += tent((36, 51, 31, 48), (6, 22), (0, 15))
VOLUMES += tent((36, 51, 14, 48), (20, 38), (30, 48))
VOLUMES += tent((32, 51, 0, 13), (12, 30))
VOLUMES += tent((32, 51, 49, 62), (18, 40))
VOLUMES += [
    {"view": "right", "box": (5, 33, 9, 37), "span": (12, 49), "inflate": 1, "paint": "#A9C8F0", "mix": 0.45},                  # glass helmet with face
    {"view": "front", "box": (9, 27, 9, 17), "span": (15, 29), "inflate": 0.5},                  # ear cup left
    {"view": "front", "box": (9, 27, 44, 52), "span": (15, 29), "inflate": 0.5},                 # ear cup right
    {"view": "right", "box": (12, 33, 38, 51), "span": (42, 58), "inflate": 0.4},                # backpack
    {"view": "front", "box": (0, 17, 52, 56), "span": (40, 44), "outside": True},                # antenna
]
SHAPES = [{"c": (31, 22, 36), "r": (15, 13, 6), "p": 2.4, "paint": True, "colour": PU}]          # mantle under the helmet
STAMP = [("front", 0, 31, 0, 62, lambda r, g, b: True), ("front", 32, 37, 25, 38, lambda r, g, b: r + g + b > 250)]
