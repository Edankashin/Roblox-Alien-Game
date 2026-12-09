"""Shimmerlynx recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 66 rows.
A lynx of parts: head, crystal fan on the back, chest ruff, torso, curled tail and four legs are VOLUMES."""
BLOCKS_TALL = 66
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
SMOOTH = 2
CHUNK = 2
NOGREY = lambda r, g, b: not (abs(r - g) < 30 and b > r + 6 and 100 < r < 205)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 65, 0, 61), ("right", 0, 65, 0, 74)]
VOLUMES = [
    {"view": "right", "box": (22, 42, 2, 27), "span": (11, 50), "inflate": 0.5},       # head
    {"view": "front", "box": (3, 13, 19, 31), "span": (8, 16), "test": lambda r, g, b: r + g + b < 330 and b > g},    # left ear
    {"view": "front", "box": (3, 13, 32, 44), "span": (8, 16), "test": lambda r, g, b: r + g + b < 330 and b > g},    # right ear
    {"view": "right", "box": (30, 50, 4, 26), "span": (9, 52), "inflate": 0.5},         # chest ruff
    {"view": "right", "box": (36, 56, 10, 56), "span": (12, 50), "inflate": 0.6},     # torso
    {"view": "right", "box": (20, 50, 50, 74), "span": (46, 58), "inflate": 1},       # curled tail
]
FINE = 4

CY = "#6adff0"
PK = "#e55cf0"
PALE = "#b8f4ff"
def chain(pts, rs, cols):
    return [{"a": pts[i], "b": pts[i + 1], "r": rs[i], "r_tip": rs[i + 1], "colour": cols[i]} for i in range(len(pts) - 1)]
SPIKES = (
    chain([(26, 26, 28), (25, 26, 18), (24, 26, 9), (22, 26, 1)], [5.0, 4.4, 3.4, 0.8], [CY, CY, PK])
    + chain([(37, 27, 28), (38, 27, 18), (39, 27, 8), (40, 27, 0)], [5.0, 4.4, 3.4, 0.8], [CY, CY, PK])
    + chain([(44, 28, 28), (48, 28, 19), (53, 28, 10), (58, 28, 2)], [5.2, 4.6, 3.6, 0.8], [CY, CY, PK])
    + chain([(31, 24, 26), (30, 24, 14), (30, 24, 8)], [4.0, 3.0, 0.6], [PALE, PALE])
    + chain([(14, 26, 28), (10, 26, 17), (7, 26, 9)], [4.0, 3.0, 0.6], [CY, CY])
    + chain([(47, 36, 34), (52, 36, 27), (56, 36, 22), (61, 36, 18)], [4.0, 3.6, 3.0, 0.8], [CY, CY, PK])
    + chain([(48, 33, 36), (60, 34, 34)], [3.4, 0.8], [CY])
    + chain([(46, 36, 40), (56, 38, 46)], [3.4, 0.8], [CY])
    + chain([(12, 22, 30), (7, 22, 27), (3, 22, 24), (0, 22, 22)], [3.6, 3.2, 2.6, 0.8], [CY, CY, PK])
    + chain([(12, 22, 33), (0, 22, 33)], [3.6, 0.8], [CY])
    + chain([(11, 24, 38), (4, 26, 46)], [3.4, 0.8], [CY])
)

DK = "#4b3079"
EAR = (
    [{"a": (17, 15, 25), "b": (17, 15, 16), "r": 5.0, "r_tip": 2.5, "colour": DK, "square": True},
     {"a": (44, 15, 25), "b": (44, 15, 16), "r": 5.0, "r_tip": 2.5, "colour": DK, "square": True},
     {"a": (17, 10, 24), "b": (17, 10, 19), "r": 3.0, "r_tip": 1.5, "colour": "#f2b9c4", "square": True},
     {"a": (44, 10, 24), "b": (44, 10, 19), "r": 3.0, "r_tip": 1.5, "colour": "#f2b9c4", "square": True}]
)
TALL = [{"a": (28, 24, 22), "b": (26, 24, 2), "r": 4.0, "r_tip": 1.2, "colour": CY, "colour_to": PK, "square": True},
        {"a": (38, 28, 22), "b": (41, 28, 1), "r": 4.0, "r_tip": 1.2, "colour": CY, "colour_to": PK, "square": True}]
SPIKES = SPIKES + EAR + TALL

def _prism(a, b, r, rt):
    return {"a": a, "b": b, "r": r, "r_tip": rt, "colour": CY, "colour_to": PK, "square": True}
PRISMS = [
    _prism((26, 26, 27), (22, 26, 3), 4.0, 2.2),
    _prism((37, 27, 27), (40, 27, 3), 4.0, 2.2),
    _prism((44, 28, 27), (57, 28, 6), 4.5, 2.2),
    _prism((47, 36, 34), (60, 36, 20), 3.5, 2.0),
    _prism((12, 22, 29), (3, 22, 22), 3.5, 2.0),
    _prism((12, 22, 33), (2, 22, 32), 3.5, 2.0),
    _prism((11, 24, 38), (5, 26, 45), 3.2, 2.0),
]
SPIKES = SPIKES + PRISMS

SHAPES = []
for _fx in (22, 41):
    for _ry in (21, 45):
        SHAPES.append({"c": (_fx, _ry, 57), "r": (6, 6.5, 3.8), "p": 4, "paint": True, "outside": True, "colour": "#a583d6"})
        SHAPES.append({"c": (_fx, _ry, 62.5), "r": (6, 6.5, 3.2), "p": 4, "paint": True, "outside": True, "colour": "#eadfc8"})
SPIKES_SHARP = False  # this recipe was tuned with spikes snapped to the CHUNK blocks
# moving parts, in 66-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "legFR", "front": (14, 28), "right": (15, 33), "rows": (54, 66), "pivot": "top"},    # the alien's right is the viewer's left
    {"name": "legFL", "front": (33, 48), "right": (15, 33), "rows": (54, 66), "pivot": "top"},
    {"name": "legBR", "front": (14, 28), "right": (40, 58), "rows": (54, 66), "pivot": "top"},
    {"name": "legBL", "front": (33, 48), "right": (40, 58), "rows": (54, 66), "pivot": "top"},
    {"name": "tail", "front": (0, 62), "right": (57, 78), "rows": (18, 52), "pivot": "bottom"},
    {"name": "crestL", "front": (51, 62), "right": (0, 45), "rows": (8, 33), "pivot": "bottom"},
    {"name": "crestR", "front": (0, 10), "right": (0, 78), "rows": (10, 36), "pivot": "bottom"},
]

# glowing flank rune (flush colour, right view), 6x6 blocks of 2x2 cells, rows 40-51, cols 37-48: bright diamond line, dark gap, glowing core
_RUNE = ["..XX..", ".XooX.", "XoCCoX", "XoCCoX", ".XooX.", "..XX.."]
_RC = {"X": "#f4ffff", "o": "#6a3fb5", "C": "#4fe6ff"}
FILL = []
for _br, _line in enumerate(_RUNE):
    for _bc, _ch in enumerate(_line):
        if _ch in _RC:
            FILL.append(("right", 40 + 2 * _br, 41 + 2 * _br, 37 + 2 * _bc, 38 + 2 * _bc, _RC[_ch]))
