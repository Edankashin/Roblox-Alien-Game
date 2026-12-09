"""Atlas recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 48 rows.
A stone golem of floating painted parts: head, torso with glowing core, two mossy upper-arm blocks, two big fists, floating rocks, two rock-stack legs."""
BLOCKS_TALL = 48
CHUNK = 2
CRUMBS = 6
CALM = 12
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 47, 0, 61), ("right", 0, 47, 0, 22)]
glow = lambda r, g, b: r > 225 and g > 150 and b < 140
dark = lambda r, g, b: r + g + b < 200
moss = lambda r, g, b: g > 150 and r > 110 and r < 220 and b < 110 and g > r
cyan = lambda r, g, b: g > 170 and b > 200 and r < 160
STONE = "#8E64B4"
SKIN = "#B98093"
FIST = "#C58C7E"
VOLUMES = [
    {"view": "front", "box": (0, 12, 22, 39), "span": (3, 12), "inflate": 0.5, "paint": STONE},                 # head
    {"view": "front", "box": (0, 12, 22, 39), "span": (3, 12), "inflate": 0.5, "paint": "#F5A623", "test": glow},
    {"view": "front", "box": (9, 30, 18, 45), "span": (4, 17), "span_to": (5, 16), "inflate": 0.5, "paint": SKIN},  # torso
    {"view": "front", "box": (9, 30, 18, 45), "span": (4, 17), "inflate": 0.5, "paint": "#FFD23A", "test": glow},
    {"view": "front", "box": (12, 28, 3, 18), "span": (6, 15), "inflate": 0.5, "paint": STONE},                   # upper arm L
    {"view": "front", "box": (12, 28, 43, 59), "span": (6, 15), "inflate": 0.5, "paint": STONE},                  # upper arm R
    {"view": "front", "box": (26, 43, 0, 17), "span": (0, 11), "inflate": 0.5, "paint": FIST},                    # fist L
    {"view": "front", "box": (26, 43, 44, 61), "span": (0, 11), "inflate": 0.5, "paint": FIST},                   # fist R
    {"view": "front", "box": (36, 47, 18, 29), "span": (6, 14), "inflate": 0.5, "paint": STONE},                  # leg L
    {"view": "front", "box": (36, 47, 33, 44), "span": (6, 14), "inflate": 0.5, "paint": STONE},                  # leg R
    {"view": "front", "box": (24, 35, 19, 27), "span": (7, 14), "inflate": 0.5, "paint": STONE},                  # floater L
    {"view": "front", "box": (24, 35, 35, 43), "span": (7, 14), "inflate": 0.5, "paint": STONE},                  # floater R
    {"view": "front", "box": (2, 12, 44, 51), "span": (8, 14), "inflate": 0.5, "paint": STONE, "outside": True},  # floater top
]
STAMP = [("front", 5, 9, 25, 37, dark), ("front", 5, 9, 25, 37, glow)]
