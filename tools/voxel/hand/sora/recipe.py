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
    {"view": "right", "box": (10, 33, 0, 60), "span": (16, 36), "inflate": 1, "paint": "#E6E4F8", "test": pale, "mix": 0.3},
    {"view": "right", "box": (10, 33, 0, 60), "span": (16, 36), "inflate": 1, "test": lambda r, g, b: not pale(r, g, b)},
    {"view": "front", "box": (14, 42, 0, 14), "span": (18, 34), "inflate": 1},
    {"view": "front", "box": (14, 42, 38, 52), "span": (18, 34), "inflate": 1},
    {"view": "right", "box": (34, 71, 26, 108), "span": (17, 35), "inflate": 1},
    {"view": "right", "box": (34, 71, 26, 108), "span": (17, 35), "inflate": 1, "paint": "#1E3FBE", "test": blue, "mix": 0.35},
    {"view": "right", "box": (34, 71, 26, 108), "span": (17, 35), "inflate": 1, "paint": "#E9DAC4", "test": cream, "mix": 0.35},
]
STAMP = [("front", 16, 40, 15, 37, lambda r, g, b: not pale(r, g, b))]
SHAPES = [
    {"c": (26, 14, 45), "r": (8, 7, 10.5), "p": 2.2, "paint": True, "colour": "#F4F0B0", "outside": True},
]
