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

def paint3(view, box, span, span_to=None, infl=0.5, mix=0.75):
    base = {"view": view, "box": box, "span": span, "inflate": infl}
    if span_to:
        base["span_to"] = span_to
    return [dict(base, paint=RED, mix=mix),
            dict(base, paint="#FF9A1E", test=orange, mix=mix),
            dict(base, paint="#FFD928", test=yellow, mix=mix)]

VOLUMES = []
VOLUMES += paint3("right", (20, 34, 3, 35), (30, 43), infl=1)          # body
VOLUMES += paint3("right", (11, 22, 3, 16), (33, 39), infl=1)          # neck
VOLUMES += [{"view": "right", "box": (21, 28, 3, 11), "span": (34, 38), "inflate": 1, "paint": "#FFE070", "test": yellow, "mix": 0.75}]  # chest
VOLUMES += [{"view": "right", "box": (4, 13, 0, 15), "span": (32, 40), "inflate": 1, "paint": RED, "mix": 0.6}]  # head
#x, (10, 18), (8, 16), infl=0.5)   # left wing root
#x, (10, 18), (8, 16), infl=0.5)   # right wing root

# wings: front-view volumes, no paint, board feathers on both faces; tip at the back, root thick
WV = [{"view": "front", "box": (0, 28, 0, 28), "span": (22, 25), "span_to": (16, 20), "along": "cols", "inflate": 0.6, "outside": True},
      {"view": "front", "box": (0, 28, 44, 72), "span": (16, 20), "span_to": (22, 25), "along": "cols", "inflate": 0.6, "outside": True}]
VOLUMES += [dict(v, paint=p, mix=0.65, **({"test": t} if t else {})) for v in WV for p, t in ((RED, None), ("#FF9A1E", orange), ("#FFD928", yellow))]
# tail plumes
VOLUMES += [dict(v, paint=p, mix=0.7, **({"test": t} if t else {})) for v in [{"view": "front", "box": (29, 47, 14, 56), "span": (26, 29), "span_to": (36, 39), "inflate": 0.5, "outside": True}] for p, t in ((RED, None), ("#FF9A1E", orange), ("#FFD928", yellow))]

SPIKES = []
G, OR, Y, R, DR = "#FFD928", "#FF9A1E", "#FFF060", "#D8283A", "#A81848"
# beak
SPIKES += [{"a": (36, 7, 8), "b": (36, 0, 10.5), "r": 3.0, "r_tip": 0.6, "colour": "#FFC820", "colour_to": "#FFE860"},
           {"a": (36, 6, 10), "b": (36, 2, 11.5), "r": 1.6, "r_tip": 0.5, "colour": "#FFA010"}]
# crest flames
for dx, tx, ty, tz in [(-2, -6, 14, 0), (0, 0, 17, 0), (2, 6, 14, 0)]:
    SPIKES += [{"a": (36 + dx, 11, 5), "b": (36 + tx, ty, tz), "r": 1.7, "r_tip": 0.5, "colour": R, "colour_to": Y}]
# sweeping tail feathers
for sg in (1, -1):
    for pts, c0, c1 in (([(36 + sg*3, 30, 30), (36 + sg*8, 32, 36), (36 + sg*13, 33, 41), (36 + sg*18, 33, 46)], "#A81848", "#FFD928"),
                        ([(36 + sg*1, 30, 31), (36 + sg*3, 33, 38), (36 + sg*4, 35, 43), (36 + sg*6, 36, 47)], RED, "#FFB020")):
        SPIKES += [dict(sp, square=True) for sp in chain(pts, 1.8, 1.0, c0, c1)]
# legs and talons
for sgn, x in ((1, 32), (-1, 39)):
    SPIKES += [{"a": (x, 18, 30), "b": (x - sgn * 1, 16, 36), "r": 2.0, "r_tip": 1.2, "colour": "#E8A020"}]
    for tx, ty in ((-2.5, 12), (0, 11), (2.5, 12)):
        SPIKES += [{"a": (x - sgn, 16, 36), "b": (x - sgn + tx, ty, 38.5), "r": 1.0, "r_tip": 0.4, "colour": "#FFD040", "colour_to": "#7A4A10"}]

SHAPES = [
    {"c": (32.5, 7, 9), "r": (1.4, 1.8, 1.8), "p": 4, "paint": True, "colour": "#FFE020", "outside": True},
    {"c": (39.5, 7, 9), "r": (1.4, 1.8, 1.8), "p": 4, "paint": True, "colour": "#FFE020", "outside": True},
    {"c": (31.6, 6, 9), "r": (0.7, 0.9, 1.0), "p": 4, "paint": True, "colour": "#101010", "outside": True},
    {"c": (40.4, 6, 9), "r": (0.7, 0.9, 1.0), "p": 4, "paint": True, "colour": "#101010", "outside": True},
]
STAMP = [("front", 5, 14, 29, 42, dark)]
FINE = 4
SPIKE_STEP = 2
# moving parts, in 48-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "wingR", "front": (0, 24), "right": (0, 40), "rows": (0, 30), "pivot": "centre"},    # the alien's right is the viewer's left
    {"name": "wingL", "front": (51, 76), "right": (0, 40), "rows": (0, 30), "pivot": "centre"},
]
