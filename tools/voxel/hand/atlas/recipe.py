"""Atlas recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 48 rows.
A stone golem of floating painted parts: head, torso with glowing core, two mossy upper-arm blocks, two big fists, floating rocks, two rock-stack legs."""
BLOCKS_TALL = 48
CHUNK = 2
CRUMBS = 6
CALM = 10
SMOOTH = 1
COLOURS = 72
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 47, 0, 61), ("right", 0, 47, 0, 22)]
glow = lambda r, g, b: r > 225 and g > 195
eye = lambda r, g, b: r > 240 and 150 < g < 190 and b < 60
brown = lambda r, g, b: 120 < r < 175 and 70 < g < 110 and b < 60
dark = lambda r, g, b: r + g + b < 200
moss = lambda r, g, b: b < 60 and g > 150 and r < 205 and g > r * 0.88
cyan = lambda r, g, b: g > 170 and b > 200 and r < 160
STONE = "#7B58C4"
SKIN = "#B98093"
FIST = "#C58C7E"
VOLUMES = [
    {"view": "front", "box": (0, 12, 22, 39), "span": (3, 12), "inflate": 0.5, "paint": STONE},                 # head
    {"view": "front", "box": (0, 6, 22, 39), "span": (3, 12), "inflate": 0.5, "paint": "#7BC21E", "test": moss},
    {"view": "front", "box": (13, 30, 18, 45), "span": (3, 18), "span_to": (4, 17), "inflate": 0.8, "paint": SKIN},  # torso
    {"view": "front", "box": (13, 30, 18, 45), "span": (4, 17), "inflate": 0.5, "paint": "#7BC21E", "test": moss},
    {"view": "front", "box": (12, 28, 3, 18), "span": (6, 15), "inflate": 0.5, "paint": STONE},                   # upper arm L
    {"view": "front", "box": (12, 28, 43, 59), "span": (6, 15), "inflate": 0.5, "paint": STONE},                  # upper arm R
    {"view": "front", "box": (12, 28, 3, 18), "span": (6, 15), "inflate": 0.5, "paint": "#7BC21E", "test": moss},
    {"view": "front", "box": (12, 28, 43, 59), "span": (6, 15), "inflate": 0.5, "paint": "#7BC21E", "test": moss},
    {"view": "front", "box": (26, 43, 0, 17), "span": (0, 11), "inflate": 0.5, "paint": FIST},                    # fist L
    {"view": "front", "box": (26, 43, 44, 61), "span": (0, 11), "inflate": 0.5, "paint": FIST},                   # fist R
    {"view": "front", "box": (36, 47, 18, 29), "span": (6, 14), "inflate": 0.5, "paint": STONE},                  # leg L
    {"view": "front", "box": (36, 47, 33, 44), "span": (6, 14), "inflate": 0.5, "paint": STONE},                  # leg R
    {"view": "front", "box": (24, 35, 19, 27), "span": (7, 14), "inflate": 0.5, "paint": STONE},                  # floater L
    {"view": "front", "box": (24, 35, 35, 43), "span": (7, 14), "inflate": 0.5, "paint": STONE},                  # floater R
    {"view": "front", "box": (2, 12, 44, 51), "span": (8, 14), "inflate": 0.5, "paint": STONE, "outside": True},  # floater top
]
def blob(c, r, col, p=2.4):
    return {"c": c, "r": r, "p": p, "paint": True, "colour": col, "outside": True}
SHAPES = [
    blob((31, 7, 1.0), (5.5, 4.5, 1.3), "#8DBE2A"),            # moss cap on the head
    blob((11, 10, 14.5), (6, 5, 1.3), "#8DBE2A"),          # moss on the left upper arm
    blob((51, 10, 14.5), (6, 5, 1.3), "#8DBE2A"),          # moss on the right upper arm
    blob((22, 9, 10.5), (3, 2.5, 1.1), "#8DBE2A"),           # moss on the left shoulder
    blob((41, 9, 10.5), (3, 2.5, 1.1), "#8DBE2A"),           # moss on the right shoulder
    blob((28, 3.5, 7.5), (2.4, 1.3, 1.5), "#FF9A1A", 2.6),   # left eye
    blob((35, 3.5, 7.5), (2.4, 1.3, 1.5), "#FF9A1A", 2.6),   # right eye
    blob((28, 2.5, 7.5), (1.2, 0.8, 0.8), "#FFF4C0", 2.6),
    blob((35, 2.5, 7.5), (1.2, 0.8, 0.8), "#FFF4C0", 2.6),
    blob((31, 2.5, 21), (4.5, 2, 4.5), "#FFD83A", 3),        # glowing core
    blob((31, 1.5, 21), (2.2, 1, 2.2), "#FFF6C8", 3),
    blob((12, 5, 21), (1.6, 0.9, 1.6), "#35D8F5", 4),        # cyan gem, left arm
    blob((50, 5, 21), (1.6, 0.9, 1.6), "#35D8F5", 4),        # cyan gem, right arm
]
