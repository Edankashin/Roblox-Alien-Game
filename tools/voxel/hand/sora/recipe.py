"""Sora recipe: a serpentine sky dragon. Head with antlers and mane, an S body, a held pearl, clouds. No green."""
BLOCKS_TALL = 72
CHUNK = 2
CRUMBS = 8
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CALM = 14
TRIM = [("front", 0, 71, 0, 52), ("right", 0, 71, 0, 108)]
blue = lambda r, g, b: b > r + 50 and r < 140
cream = lambda r, g, b: r > 190 and g > 165 and b <= r and b > 120
pale = lambda r, g, b: r > 170 and g > 170 and b > r
VOLUMES = [
    {"view": "front", "box": (0, 16, 0, 52), "span": (30, 36), "span_to": (19, 25), "outside": True},
    {"view": "right", "box": (10, 40, 0, 60), "span": (18, 34), "inflate": 1, "paint": "#E6E4F8", "test": pale, "mix": 0.3},
    {"view": "right", "box": (10, 40, 0, 60), "span": (18, 34), "inflate": 1, "test": lambda r, g, b: not pale(r, g, b)},
    {"view": "front", "box": (14, 42, 0, 14), "span": (20, 32), "inflate": 1},
    {"view": "front", "box": (14, 42, 38, 52), "span": (20, 32), "inflate": 1},
    {"view": "right", "box": (41, 71, 26, 108), "span": (19, 33), "inflate": 1},
    {"view": "right", "box": (41, 71, 26, 108), "span": (19, 33), "inflate": 1, "paint": "#1E3FBE", "test": blue, "mix": 0.35},
    {"view": "right", "box": (41, 71, 26, 108), "span": (19, 33), "inflate": 1, "paint": "#E9DAC4", "test": cream, "mix": 0.35},
]
STAMP = [("front", 26, 41, 15, 37, lambda r, g, b: not pale(r, g, b))]
SHAPES = [
    {"c": (26, 11, 49), "r": (7.5, 7, 8), "p": 2.2, "paint": True, "colour": "#FFF3A8", "outside": True},
]
FINE = 4
PAINT = False
CALM = 0
