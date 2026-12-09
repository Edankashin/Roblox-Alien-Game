"""Sol recipe for hullpaint.py. 48 rows. A phoenix of painted parts: head with crest and beak, neck, body, two wing fans
(front view, thin in depth, painted red with yellow tips), a long tail fan, two feet."""
BLOCKS_TALL = 48
CHUNK = 2
CRUMBS = 6
CALM = 12
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 47, 0, 72), ("right", 0, 47, 0, 42)]
yellow = lambda r, g, b: r > 200 and g > 170 and b < 140
orange = lambda r, g, b: r > 200 and 90 < g <= 170 and b < 100
dark = lambda r, g, b: r + g + b < 200
RED = "#D8283A"
def paint3(view, box, span, span_to=None, infl=0.5, mix=0.35):
    base = {"view": view, "box": box, "span": span, "inflate": infl}
    if span_to:
        base["span_to"] = span_to
    return [dict(base, paint=RED, mix=mix),
            dict(base, paint="#FF9A1E", test=orange, mix=mix),
            dict(base, paint="#FFD928", test=yellow, mix=mix)]
VOLUMES = []
VOLUMES += paint3("right", (20, 34, 3, 35), (30, 43), infl=1)          # body
VOLUMES += paint3("right", (13, 22, 3, 16), (32, 40), infl=1)          # neck
VOLUMES += [{"view": "right", "box": (21, 28, 3, 11), "span": (34, 38), "inflate": 1, "paint": "#FFE070", "test": yellow, "mix": 0.3}]
VOLUMES += [{"view": "right", "box": (2, 14, 0, 26), "span": (32, 40), "inflate": 1, "paint": RED, "mix": 0.35},
            {"view": "right", "box": (0, 6, 8, 26), "span": (33, 39), "inflate": 0.5, "paint": "#FFD928", "test": yellow, "mix": 0.3}]
VOLUMES += [{"view": "right", "box": (6, 10, 0, 6), "span": (34, 38), "paint": "#FFC820"}]  # beak
VOLUMES += paint3("front", (3, 29, 0, 30), (8, 16), (10, 18), infl=0.3)   # left wing
VOLUMES += paint3("front", (3, 29, 42, 72), (10, 18), (8, 16), infl=0.3)  # right wing
VOLUMES += paint3("front", (29, 47, 14, 58), (24, 34), infl=0.5)       # tail fan
SHAPES = [
    {"c": (32.5, 7, 9), "r": (1.4, 1.8, 1.8), "p": 4, "paint": True, "colour": "#FFE020", "outside": True},
    {"c": (39.5, 7, 9), "r": (1.4, 1.8, 1.8), "p": 4, "paint": True, "colour": "#FFE020", "outside": True},
    {"c": (31.6, 6, 9), "r": (0.7, 0.9, 1.0), "p": 4, "paint": True, "colour": "#101010", "outside": True},
    {"c": (40.4, 6, 9), "r": (0.7, 0.9, 1.0), "p": 4, "paint": True, "colour": "#101010", "outside": True},
    {"c": (33, 14, 33), "r": (1.8, 1.8, 3), "p": 4, "paint": True, "colour": "#FFD928", "outside": True},
    {"c": (40, 14, 33), "r": (1.8, 1.8, 3), "p": 4, "paint": True, "colour": "#FFD928", "outside": True},
]
STAMP = [("front", 5, 14, 29, 42, dark), ("right", 4, 9, 0, 10, dark)]
FINE = 4
