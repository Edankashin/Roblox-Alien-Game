"""Yuki recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 56 rows.
A nine-tailed white fox of painted parts: head with ears (face stamped), body, four legs with red feet, nine tails built as chains
of painted shapes fanning out from the rump with red tips."""
BLOCKS_TALL = 56
CHUNK = 2
CRUMBS = 6
CALM = 14
SMOOTH = 1
COLOURS = 72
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
    v((10, 27, 3, 32), (22, 44), 0.8),         # head
    v((1, 12, 18, 33), (22, 29), 0.6),         # ears
    v((1, 12, 18, 33), (38, 45), 0.6),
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


def tail(pts, r0, r1, red_from=3):
    """pts: list of (front col, right col, row) from the rump out; shapes get thinner; the last ones are red."""
    n = len(pts)
    for i, c in enumerate(pts):
        rad = r0 + (r1 - r0) * i / max(1, n - 1)
        SHAPES.append({"c": c, "r": (rad, rad, rad), "p": 2.4, "paint": True, "colour": RED if i >= red_from else WHITE, "outside": True})


def line(a, b, k):
    return [tuple(a[j] + (b[j] - a[j]) * i / (k - 1) for j in range(3)) for i in range(k)]


R = (33, 50, 30)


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
    tail(bez(R, ctrl, end, 9), 5.2, 3.0, 6)
    if end[0] != 33:
        tail(bez(R, mirror(ctrl), mirror(end), 9), 5.2, 3.0, 6)
tail(bez(R, (33, 66, 24), (33, 88, 8), 9), 5.2, 3.0, 6)
tail(bez(R, (33, 74, 40), (33, 88, 46), 9), 5.2, 3.0, 6)
STAMP = [("front", 8, 27, 24, 44, face)]
