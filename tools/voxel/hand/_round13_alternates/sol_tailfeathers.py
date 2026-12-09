"""Sol recipe for hullpaint.py. 48 rows. A phoenix as parts: board cells on head, neck, body and wing roots (FINE 4);
SPIKES for beak, crest flames, two fans of wing feathers (red to yellow), curling tail chains, legs and talons."""
BLOCKS_TALL = 48
CHUNK = 2
CHUNK_FILL = 0.25
CRUMBS = 8
COLOURS = 160
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 47, 0, 72), ("right", 0, 47, 0, 42)]
yellow = lambda r, g, b: r > 200 and g > 170 and b < 140
orange = lambda r, g, b: r > 200 and 90 < g <= 170 and b < 100
dark = lambda r, g, b: r + g + b < 200
RED = "#D8283A"
CX = 71  # mirror: x -> 71 - x

def hexc(c):
    return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))
def lerp(c1, c2, t):
    a, b = hexc(c1), hexc(c2)
    return "#%02x%02x%02x" % tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))
def mir(p):
    return (CX - p[0], p[1], p[2])
def both(spike):
    m = dict(spike)
    m["a"], m["b"] = mir(spike["a"]), mir(spike["b"])
    return [spike, m]
def chain(pts, r0, r1, c0, c1):
    """a curling feather: bars end to end, colour sliding c0 to c1, radius r0 to r1"""
    out = []
    n = len(pts) - 1
    for i in range(n):
        out.append({"a": pts[i], "b": pts[i + 1], "r": r0 + (r1 - r0) * i / n, "r_tip": r0 + (r1 - r0) * (i + 1) / n,
                    "colour": lerp(c0, c1, i / n), "colour_to": lerp(c0, c1, (i + 1) / n)})
    return out

def paint3(view, box, span, span_to=None, infl=0.5, mix=0.35):
    base = {"view": view, "box": box, "span": span, "inflate": infl}
    if span_to:
        base["span_to"] = span_to
    return [dict(base, paint=RED, mix=mix),
            dict(base, paint="#FF9A1E", test=orange, mix=mix),
            dict(base, paint="#FFD928", test=yellow, mix=mix)]

VOLUMES = []
VOLUMES += paint3("right", (20, 34, 15, 35), (30, 43), infl=1)         # body, back part
VOLUMES += paint3("right", (25, 34, 3, 14), (30, 43), infl=1)          # body, chest lowered to leave a long neck
VOLUMES += [{"view": "right", "box": (26, 31, 3, 11), "span": (34, 38), "inflate": 1, "paint": "#FFE070", "test": yellow, "mix": 0.3}]  # chest
VOLUMES += [{"view": "right", "box": (4, 13, 0, 15), "span": (32, 40), "inflate": 1, "paint": RED, "mix": 0.35}]  # head
#x, (10, 18), (8, 16), infl=0.5)   # left wing root
#x, (10, 18), (8, 16), infl=0.5)   # right wing root

# wings: front-view volumes, no paint, board feathers on both faces; tip at the back, root thick
VOLUMES += [{"view": "front", "box": (0, 28, 0, 28), "span": (22, 25), "span_to": (16, 20), "along": "cols", "inflate": 0.6, "outside": True},
            {"view": "front", "box": (0, 28, 44, 72), "span": (16, 20), "span_to": (22, 25), "along": "cols", "inflate": 0.6, "outside": True}]

SPIKES = []
G, OR, Y, R, DR = "#FFD928", "#FF9A1E", "#FFF060", "#D8283A", "#A81848"
# beak
SPIKES += [{"a": (36, 8, 10), "b": (36, 0, 11.5), "r": 3.4, "r_tip": 1.4, "colour": "#FFC820", "colour_to": "#FFE860", "square": True},
           {"a": (36, 2, 11.5), "b": (36, 0, 14.5), "r": 1.6, "r_tip": 0.8, "colour": "#FFA010", "square": True}]
# long curved neck: chest up to the head, S-curve
NECK = [(36, 8, 28), (36, 5, 23), (36, 4, 18), (36, 7, 13)]
SPIKES += [dict(b, square=True) for b in chain(NECK, 3.8, 3.0, "#E02838", "#F05A28")]
SPIKES += chain([(36, 4, 27), (36, 2, 22), (36, 2, 17), (36, 5, 13)], 2.0, 1.7, "#FFC030", "#FFD84A")
# tail: long sweeping feathers trailing behind and below
for tip, mid in [((12, 41, 46), (25, 36, 38)), ((28, 42, 47), (32, 36, 39)),
                 ((44, 42, 47), (40, 36, 39)), ((60, 41, 46), (47, 36, 38))]:
    SPIKES += [dict(b, square=True) for b in chain([(36, 30, 29), mid, tip], 2.3, 1.0, "#B01848", "#FFC02A")]
# bold tail feathers: thick, tapering, sweeping down and out from the rump
for pts in [[(28, 36, 30), (28, 38, 38), (28, 38, 44), (26, 38, 45)],
            [(44, 36, 30), (44, 38, 38), (44, 38, 44), (45, 38, 45)]]:
    SPIKES += [dict(b, square=True) for b in chain(pts, 3.0, 2.2, "#C81C40", "#FFD030")]
# crest flames
for dx, tx, ty, tz in [(-2, -6, 14, 0), (0, 0, 17, 0), (2, 6, 14, 0)]:
    SPIKES += [{"a": (36 + dx, 11, 5), "b": (36 + tx, ty, tz), "r": 1.7, "r_tip": 0.5, "colour": R, "colour_to": Y}]
# legs and talons
for sgn, x in ((1, 32), (-1, 39)):
    SPIKES += [{"a": (x, 18, 30), "b": (x - sgn * 1, 16, 36), "r": 2.0, "r_tip": 1.2, "colour": "#E8A020"}]
    for tx, ty in ((-2.5, 12), (0, 11), (2.5, 12)):
        SPIKES += [{"a": (x - sgn, 16, 36), "b": (x - sgn + tx, ty, 38.5), "r": 1.0, "r_tip": 0.4, "colour": "#FFD040", "colour_to": "#7A4A10"}]

SHAPES = [
    {"c": (30.5, 4.5, 8.5), "r": (1.5, 1.5, 1.6), "p": 4, "paint": True, "colour": "#FFE020", "outside": True},
    {"c": (41.5, 4.5, 8.5), "r": (1.5, 1.5, 1.6), "p": 4, "paint": True, "colour": "#FFE020", "outside": True},
    {"c": (30.9, 3.0, 8.5), "r": (0.8, 0.8, 1.0), "p": 4, "paint": True, "colour": "#101010", "outside": True},
    {"c": (41.1, 3.0, 8.5), "r": (0.8, 0.8, 1.0), "p": 4, "paint": True, "colour": "#101010", "outside": True},
]
STAMP = [("front", 5, 14, 29, 42, dark)]
FINE = 4
SPIKE_STEP = 2
# moving parts, in 48-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "wingR", "front": (0, 24), "right": (0, 40), "rows": (0, 30), "pivot": "centre"},    # the alien's right is the viewer's left
    {"name": "wingL", "front": (51, 76), "right": (0, 40), "rows": (0, 30), "pivot": "centre"},
    {"name": "tail", "front": (23, 49), "right": (33, 42), "rows": (31, 50), "pivot": "centre"},    # the two tail feathers; listed last so it wins the wing's edge
]
