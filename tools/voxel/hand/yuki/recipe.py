"""Yuki recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 56 rows.
A nine-tailed white fox of painted parts: head with ears (face stamped), body, four legs with red feet, nine tails built as chains
of painted shapes fanning out from the rump with red tips."""
BLOCKS_TALL = 56
CHUNK = 2
CRUMBS = 6
CALM = 14
SMOOTH = 1
COLOURS = 160
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 55, 0, 64), ("right", 0, 55, 0, 90)]
WHITE = "#F6EEEE"
RED = "#D82832"
face = lambda r, g, b: (r + g + b < 260) or (r > 180 and g < 110 and b < 120) or (r > 200 and g > 150 and b < 120)
P = {"paint": WHITE, "mix": 0.35}


def v(box, span, inflate, paint=WHITE, mix=0.35, view="right"):
    d = {"view": view, "box": box, "span": span, "inflate": inflate, "paint": paint}
    if mix:
        d["mix"] = mix
    return d


VOLUMES = [
    v((26, 42, 15, 51), (25, 41), 1),          # body
    v((40, 55, 15, 29), (23, 31), 0.5),        # legs
    v((40, 55, 15, 29), (37, 45), 0.5),
    v((40, 55, 42, 56), (23, 31), 0.5),
    v((40, 55, 42, 56), (37, 45), 0.5),
    v((51, 55, 15, 29), (23, 31), 0, RED, 0),  # feet
    v((51, 55, 15, 29), (37, 45), 0, RED, 0),
    v((51, 55, 42, 56), (23, 31), 0, RED, 0),
    v((51, 55, 42, 56), (37, 45), 0, RED, 0),
]
SHAPES = []


def blob(c, r, colour=WHITE, p=2.6):
    SHAPES.append({"c": c, "r": r, "p": p, "paint": True, "colour": colour, "outside": True})


# head: skull, muzzle, cheek fluff, neck (the board's white head is missing from its outlines)
blob((33, 18, 17), (9, 8, 7))
blob((33, 4.5, 22.5), (3, 8.5, 2.6))
blob((33, 17, 25), (11, 7, 3.5))
blob((33, 23, 31), (8, 7.5, 7))
blob((33, 0.8, 21.5), (1.6, 1.2, 1.6), "#2A1C24")
blob((25, 21, 7), (3.2, 2.8, 6), p=2.4)      # ears
blob((41, 21, 7), (3.2, 2.8, 6), p=2.4)
blob((24, 21.5, 3), (2.4, 2.2, 3), RED, p=2.4)
blob((42, 21.5, 3), (2.4, 2.2, 3), RED, p=2.4)


def tail(pts, r0, r1, red_from=3):
    """pts: list of (front col, right col, row) from the rump out; shapes get thinner; the last ones are red."""
    n = len(pts)
    for i, c in enumerate(pts):
        rad = r0 + (r1 - r0) * i / max(1, n - 1)
        SHAPES.append({"c": c, "r": (rad, rad, rad), "p": 2.4, "paint": True, "colour": RED if i >= red_from else WHITE, "outside": True})


def line(a, b, k):
    return [tuple(a[j] + (b[j] - a[j]) * i / (k - 1) for j in range(3)) for i in range(k)]


R = (33, 53, 30)


def bez(a, c, b, k):
    out = []
    for i in range(k):
        t = i / (k - 1)
        out.append(tuple((1 - t) ** 2 * a[j] + 2 * t * (1 - t) * c[j] + t * t * b[j] for j in range(3)))
    return out


def mirror(p):
    return (66 - p[0], p[1], p[2])


for end, ctrl in [((33, 62, 3), (33, 52, 16)), ((20, 66, 4), (26, 54, 16)), ((6, 68, 14), (16, 54, 22)),
                  ((3, 68, 34), (12, 56, 36))]:
    tail(bez(R, ctrl, end, 9), 4.6, 2.6, 6)
    if end[0] != 33:
        tail(bez(R, mirror(ctrl), mirror(end), 9), 4.6, 2.6, 6)
tail(bez(R, (33, 66, 24), (33, 88, 8), 9), 4.6, 2.6, 6)
tail(bez(R, (33, 74, 40), (33, 88, 46), 9), 4.6, 2.6, 6)
STAMP = [("front", 8, 27, 24, 44, face)]
GOLD = "#F2B91E"
RINGS = [{"c": (33, 22, 33), "r": (8.5, 7.5), "tilt": 0, "dip": 25, "t": 1.4, "colour": RED}]
blob((33, 15, 38), (3, 2.6, 3), GOLD, p=2.4)       # bell on the collar
blob((26, 17, 36), (2.2, 2, 2.2), GOLD, p=2.4)
blob((40, 17, 36), (2.2, 2, 2.2), GOLD, p=2.4)
blob((33, 13, 42), (3.6, 3, 3.6), GOLD, p=2.4)    # big hanging bell
blob((27, 15, 41), (2.4, 2.2, 2.4), GOLD, p=2.4)   # bead gold
blob((39, 15, 41), (2.4, 2.2, 2.4), GOLD, p=2.4)
blob((22, 22, 25), (2.2, 2.2, 2.6), GOLD, p=2.4)   # dangling bell under the ear
blob((44, 22, 25), (2.2, 2.2, 2.6), GOLD, p=2.4)
blob((22, 22, 21), (1.8, 1.8, 2.2), GOLD, p=2.4)   # bell earrings
blob((44, 22, 21), (1.8, 1.8, 2.2), GOLD, p=2.4)
def ghost(r, g, b):
    return not (r > 225 and g > 215 and b > 215) and not (r > 170 and g < 90 and b < 100) and not (r > 200 and g > 150 and b < 120)


FILL = [("right", 26, 55, 14, 56, WHITE, ghost), ("front", 26, 55, 8, 58, WHITE, ghost),
        ("right", 51, 55, 14, 56, RED, lambda r, g, b: True), ("front", 51, 55, 22, 46, RED, lambda r, g, b: True)]
FINE = 4
PAINT = False
CALM = 0
# moving parts: front columns (viewer's left = alien's right), right columns (0 = face side), rows
PARTS = [
    {"name": "legFR", "front": (20, 33), "right": (10, 34), "rows": (46, 58), "pivot": "top"},
    {"name": "legFL", "front": (34, 48), "right": (10, 34), "rows": (46, 58), "pivot": "top"},
    {"name": "legBR", "front": (20, 33), "right": (40, 60), "rows": (46, 58), "pivot": "top"},
    {"name": "legBL", "front": (34, 48), "right": (40, 60), "rows": (46, 58), "pivot": "top"},
    {"name": "tails", "front": (0, 70), "right": (56, 91), "rows": (0, 50), "pivot": "bottom"},
]

for end, ctrl in [((33, 62, 3), (33, 52, 16)), ((20, 66, 4), (26, 54, 16)), ((3, 68, 34), (12, 56, 36))]:
    m = bez(R, ctrl, end, 9)[4]
    for c in (m, mirror(m)) if end[0] != 33 else (m,):
        SHAPES.append({"c": c, "r": (2.8, 2.8, 2.8), "p": 2.4, "paint": True, "colour": RED, "outside": True})
        SHAPES.append({"c": c, "r": (1.4, 1.4, 1.4), "p": 2.4, "paint": True, "colour": WHITE, "outside": True})

# face at the reference's size: 7x5-cell eyes (dark lid, red iris, gold ring, slit pupil, white shine), nose, pink inner ears (flush colour)
_EK, _ER, _EO, _EY, _EW = "#1A0A0C", "#FC1418", "#F5470A", "#EDD305", "#FFFFFF"
_EYE = ["KKKKKKK", "KRRRRRK", "KOYKYOK", "KRYKYRK", "KKRRRKK"]
_hx = {"K": _EK, "R": _ER, "O": _EO, "Y": _EY, "W": _EW}
PIXELS = [("front", 17 + i, c0 + j, _hx[ch]) for c0 in (25, 37) for i, rw in enumerate(_EYE) for j, ch in enumerate(rw)]
PIXELS += [("front", 19, 26, _EW), ("front", 19, 38, _EW)]
PIXELS += [("front", 24, c, "#2A1C24") for c in (33, 34, 35)] + [("front", 25, 34, "#2A1C24")]
_PINK = "#F2A6B8"
PIXELS += [("front", r, c, _PINK) for r, cs in {5: (24, 25), 6: (24, 25, 26), 7: (24, 25, 26), 8: (25, 26)}.items() for c in cs]
PIXELS += [("front", r, 66 - c, _PINK) for r, cs in {5: (24, 25), 6: (24, 25, 26), 7: (24, 25, 26), 8: (25, 26)}.items() for c in cs]
_streak = lambda r, g, b: (r + g + b < 300) or (r > 180 and g < 130 and b < 130) or (r > 200 and g > 150 and b < 120)
FILL = FILL + [("right", 14, 24, 4, 11, WHITE, _streak), ("left", 14, 24, 54, 62, WHITE, _streak)]
PIXELS += [("right", r, c, _PINK) for r in (5, 6, 7, 8) for c in (17, 18)] + [("left", r, c, _PINK) for r in (5, 6, 7, 8) for c in (73, 74)]
