"""Thunderhog recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 44 rows.
A boar of parts: snout, head, tusks, barrel body, four legs, and a fan of quills over the head, shoulders and back."""
BLOCKS_TALL = 44
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CHUNK = 2
CRUMBS = 8
TRIM = [("front", 0, 43, 0, 35), ("right", 0, 43, 0, 49)]
dark = lambda r, g, b: r + g + b < 150
eye = lambda r, g, b: r + g + b < 150 or (r > 225 and g > 225 and b > 225)
mark = lambda r, g, b: r > 225 and g > 200 and b < 120
VOLUMES = [
    {"view": "right", "box": (16, 24, 0, 8), "span": (12, 23), "inflate": 0.6, "paint": "#F6D22A", "keep": dark},                 # snout
    {"view": "right", "box": (10, 34, 6, 22), "span": (7, 28), "inflate": 0.7, "paint": "#3B6BE0", "keep": eye},                 # head
    {"view": "right", "box": (20, 39, 8, 44), "span": (3, 32), "span_to": (8, 27), "along": "cols", "inflate": 0.7, "paint": "#2F4FC4", "keep": mark},   # body
    {"view": "right", "box": (0, 12, 8, 24), "span": (12, 23), "inflate": 0.8, "paint": "#FFD92E"},                  # crown quills
    {"view": "right", "box": (0, 27, 16, 21), "span": (28, 30), "span_to": (6, 29), "outside": True, "paint": "#FFD92E"},   # quill strip
    {"view": "right", "box": (0, 27, 22, 27), "span": (5, 7), "span_to": (6, 29), "outside": True, "paint": "#FFD92E"},   # quill strip
    {"view": "right", "box": (0, 27, 28, 33), "span": (28, 30), "span_to": (6, 29), "outside": True, "paint": "#FFD92E"},   # quill strip
    {"view": "right", "box": (0, 27, 34, 39), "span": (5, 7), "span_to": (6, 29), "outside": True, "paint": "#FFD92E"},   # quill strip
    {"view": "right", "box": (0, 27, 40, 45), "span": (28, 30), "span_to": (6, 29), "outside": True, "paint": "#FFD92E"},   # quill strip
    {"view": "right", "box": (0, 27, 46, 49), "span": (5, 7), "span_to": (6, 29), "outside": True, "paint": "#FFD92E"},   # quill strip
]
SHAPES = [
    {"c": (8, 15, 40.5), "r": (3.5, 5, 3), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},    # feet
    {"c": (27, 15, 40.5), "r": (3.5, 5, 3), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},
    {"c": (8, 34, 40.5), "r": (3.5, 4.5, 3), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},
    {"c": (27, 34, 40.5), "r": (3.5, 4.5, 3), "p": 3, "paint": True, "colour": "#2a3aa0", "outside": True},
]
CLEAR = [("right", 40, 43, 0, 49), ("front", 40, 43, 0, 35)]
