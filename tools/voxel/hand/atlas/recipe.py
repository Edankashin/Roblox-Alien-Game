"""Atlas recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 48 rows.
A stone golem of floating painted parts: head, torso with glowing core, two mossy upper-arm blocks, two big fists, floating rocks, two rock-stack legs."""
BLOCKS_TALL = 48
CHUNK = 2
CRUMBS = 6
CALM = 10
SMOOTH = 1
COLOURS = 160
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (0.9, 1.25)
TRIM = [("front", 0, 47, 0, 61), ("right", 0, 47, 0, 22)]
glow = lambda r, g, b: r > 225 and g > 195
eye = lambda r, g, b: r > 240 and 150 < g < 190 and b < 60
brown = lambda r, g, b: 120 < r < 175 and 70 < g < 110 and b < 60
dark = lambda r, g, b: r + g + b < 200
moss = lambda r, g, b: b < 60 and g > 150 and r < 205 and g > r * 0.88
warm = lambda r, g, b: r > 200 and g > 120 and b < 150
cyan = lambda r, g, b: g > 170 and b > 200 and r < 160
STONE = "#7650A0"
SKIN = "#8A5A62"
FIST = "#A8665A"
VOLUMES = [
    {"view": "front", "box": (0, 13, 20, 41), "span": (3, 13), "inflate": 0.5, "paint": STONE, "mix": 0.25},                 # head
    {"view": "front", "box": (0, 6, 22, 39), "span": (3, 12), "inflate": 0.5, "paint": "#78C422", "test": moss},
    {"view": "front", "box": (13, 30, 18, 45), "span": (3, 18), "span_to": (4, 17), "inflate": 0.8, "paint": SKIN, "mix": 0.25},  # torso
    {"view": "front", "box": (13, 30, 18, 45), "span": (4, 17), "inflate": 0.5, "paint": "#78C422", "test": moss},
    {"view": "front", "box": (12, 28, 3, 18), "span": (6, 15), "inflate": 0.5, "paint": STONE, "mix": 0.25},                   # upper arm L
    {"view": "front", "box": (12, 28, 43, 59), "span": (6, 15), "inflate": 0.5, "paint": STONE, "mix": 0.25},                  # upper arm R
    {"view": "front", "box": (12, 28, 3, 18), "span": (6, 15), "inflate": 0.5, "paint": "#78C422", "test": moss},
    {"view": "front", "box": (12, 28, 43, 59), "span": (6, 15), "inflate": 0.5, "paint": "#78C422", "test": moss},
    {"view": "front", "box": (26, 43, 0, 17), "span": (0, 11), "inflate": 0.5, "paint": FIST, "mix": 0.25},                    # fist L
    {"view": "front", "box": (26, 43, 44, 61), "span": (0, 11), "inflate": 0.5, "paint": FIST, "mix": 0.25},                   # fist R
    {"view": "front", "box": (36, 47, 18, 29), "span": (6, 14), "inflate": 0.5, "paint": STONE, "mix": 0.25},                  # leg L
    {"view": "front", "box": (36, 47, 33, 44), "span": (6, 14), "inflate": 0.5, "paint": STONE, "mix": 0.25},                  # leg R
    {"view": "front", "box": (24, 35, 19, 27), "span": (7, 14), "inflate": 0.5, "paint": STONE, "mix": 0.25},                  # floater L
    {"view": "front", "box": (24, 35, 35, 43), "span": (7, 14), "inflate": 0.5, "paint": STONE, "mix": 0.25},                  # floater R
    {"view": "front", "box": (2, 12, 11, 17), "span": (8, 14), "inflate": 0.5, "paint": STONE, "mix": 0.25, "outside": True},  # floater top left
    {"view": "front", "box": (30, 36, 0, 17), "span": (0, 11), "inflate": 0.5, "paint": "#FFB02A", "test": warm},  # fist glow L
    {"view": "front", "box": (30, 36, 44, 61), "span": (0, 11), "inflate": 0.5, "paint": "#FFB02A", "test": warm},
    {"view": "front", "box": (2, 12, 44, 51), "span": (8, 14), "inflate": 0.5, "paint": STONE, "mix": 0.25, "outside": True},  # floater top
]
def blob(c, r, col, p=2.4):
    return {"c": c, "r": r, "p": p, "paint": True, "colour": col, "outside": True}
MOSS = "#78C422"
def moss_cap(fc, rc, row, w, d):  # stepped: a wide low slab with two smaller blocks on top
    return [blob((fc, rc, row), (w * 0.8, d * 0.8, 0.8), MOSS, 6), blob((fc - w * 0.35, rc, row - 1.6), (w * 0.3, d * 0.4, 0.8), MOSS, 6),
            blob((fc + w * 0.4, rc - 1, row - 1.2), (w * 0.22, d * 0.3, 0.7), MOSS, 6)]
SHAPES = [blob((19.5, 9, 9.5), (5.0, 4.6, 3.2), "#A07088", 4), blob((19.5, 9, 11.8), (4.6, 4.2, 1.5), "#7E5A8E", 4),
          blob((43, 9, 8.5), (5.6, 4.8, 3.4), "#A07088", 4), blob((43, 9, 10.9), (5.2, 4.4, 1.6), "#7E5A8E", 4),
          blob((19.5, 9, 6.0), (4.0, 3.8, 1.0), MOSS, 6), blob((43, 9, 4.8), (4.8, 4.0, 1.0), MOSS, 6),
          blob((21.5, 9, 4.8), (1.8, 2.0, 0.9), MOSS, 6), blob((45, 9, 3.6), (2.0, 2.2, 0.9), MOSS, 6)]  # shoulder boulders
MOSS = "#78C422"
SHAPES += (moss_cap(31, 7, 1.0, 5.5, 4.5) + moss_cap(11, 10, 14.0, 6, 5) + moss_cap(51, 10, 14.0, 6, 5)
          + moss_cap(22, 9, 11.0, 3, 2.5) + moss_cap(41, 9, 11.0, 3, 2.5))
SHAPES += [
    blob((31, 3.0, 4.2), (8.6, 2.4, 1.2), "#9A70C0", 4),      # brow ridge, top slab overhanging
    blob((31, 3.0, 5.7), (8.2, 2.0, 0.6), "#5A3E70", 4),      # brow underside, dark
    blob((26.5, 3.2, 8.4), (2.8, 1.6, 1.5), "#FFA818", 3),    # left eye
    blob((35.5, 3.2, 8.4), (2.8, 1.6, 1.5), "#FFA818", 3),    # right eye
    blob((27.5, 2.2, 8.2), (1.2, 0.6, 0.6), "#FFF4C0", 3),
    blob((34.5, 2.2, 8.2), (1.2, 0.6, 0.6), "#FFF4C0", 3),
    blob((31, 4.5, 8.4), (2.0, 2.0, 1.8), "#7E5A8E", 4),      # nose bridge
    blob((31, 3.0, 10.8), (4.5, 1.2, 1.3), "#B79CB0", 5),     # brick mouth
    blob((31, 2.0, 10.8), (3.5, 0.6, 0.35), "#4A3550", 5),
    blob((31, 2.5, 21), (5.5, 2, 5.5), "#FF9A1A", 1.4),       # core: orange surround
    blob((31, 1.5, 21), (3.8, 1.2, 3.8), "#FFE24A", 1.4),     # yellow diamond
    blob((31, 0.8, 21), (1.8, 0.6, 1.8), "#FFFBD8", 1.4),
    blob((22, 5, 17), (2.5, 1.5, 1.0), "#FF9A1A", 3), blob((41, 5, 17), (2.5, 1.5, 1.0), "#FF9A1A", 3),   # glow under shoulders
    blob((23.5, 9.5, 36), (2.0, 2.0, 0.8), "#FF9A1A", 3), blob((38.5, 9.5, 36), (2.0, 2.0, 0.8), "#FF9A1A", 3),  # leg tops
    blob((8.5, 1.5, 33), (7.5, 1.4, 1.3), "#FFB02A", 5), blob((52.5, 1.5, 33), (7.5, 1.4, 1.3), "#FFB02A", 5),   # fist glow bands
    blob((12, 5, 21), (1.6, 0.9, 1.6), "#35D8F5", 4),        # cyan gem, left arm
    blob((50, 5, 21), (1.6, 0.9, 1.6), "#35D8F5", 4),        # cyan gem, right arm
]

# ADDED: floating rock orbs and wide stacked feet, as the reference shows them
def orb(fc, rc, row, r, moss=True, gem=None):
    out = [blob((fc, rc, row), (r, r, r * 1.05), "#8A62B4", 4), blob((fc, rc, row + r * 0.55), (r * 0.8, r * 0.8, r * 0.35), "#6E4A98", 4)]
    if moss:
        out += [blob((fc, rc, row - r * 0.95), (r * 0.7, r * 0.7, 0.6), MOSS, 6), blob((fc - r * 0.2, rc, row - r * 1.5), (r * 0.3, r * 0.3, 0.5), MOSS, 6)]
    if gem:
        out.append(blob((fc - r * 0.8, rc - r * 0.8, row), (0.45, 0.4, 0.45), "#35D8F5", 4))
    return out
SHAPES += orb(25, 6, 33, 3.3, True, True) + orb(37, 6, 33, 3.3, True, True)
SHAPES += orb(22, 4.5, 25.5, 2.4) + orb(41, 4.5, 26, 2.4)
SHAPES += orb(50.5, 9, 5, 3.3, False) + [blob((50.5, 9, 9.7), (1.3, 1.3, 1.1), "#FFB02A", 3)]
SHAPES += [blob((45, 9, 7), (1.2, 1.2, 1.2), "#9A70C0", 4), blob((20, 9, 9), (1.2, 1.2, 1.2), "#9A70C0", 4)]
for fc in (23.5, 39.5):
    SHAPES += [blob((fc, 9.5, 45.4), (6.0, 6.5, 1.6), "#8A6A8E", 5), blob((fc - 2.5, 9.5, 46.2), (2.5, 6.8, 0.9), "#A4809E", 5),
               blob((fc + 3, 9.5, 43.5), (2.2, 5.5, 1.0), "#6E4A98", 5), blob((fc - 3.5, 7, 44.2), (1.6, 1.2, 0.6), MOSS, 6),
               blob((fc, 9.5, 36.2), (1.8, 1.8, 0.8), "#FF9A1A", 3)]
FINE = 4
# moving parts: front columns, right columns, rows
PARTS = [
    {"name": "armR", "front": (0, 18), "right": (0, 21), "rows": (2, 45), "pivot": "top"},    # the alien's right is the viewer's left
    {"name": "armL", "front": (44, 62), "right": (0, 21), "rows": (2, 45), "pivot": "top"},
    {"name": "legR", "front": (19, 34), "right": (0, 21), "rows": (30, 50), "pivot": "top"},
    {"name": "legL", "front": (35, 43), "right": (0, 21), "rows": (30, 50), "pivot": "top"},
]
