"""Sol recipe for hullpaint.py. 48 rows. A phoenix as parts: board cells on head, neck, body and wing roots (FINE 4);
SPIKES for beak, crest flames, two fans of wing feathers (red to yellow), curling tail chains, legs and talons."""
BLOCKS_TALL = 48
CRUMBS = 10
CALM = 12
SMOOTH = 1
COLOURS = 72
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
VOLUMES += paint3("right", (20, 34, 3, 35), (30, 43), infl=1)          # body
VOLUMES += paint3("right", (13, 22, 3, 16), (32, 40), infl=1)          # neck
VOLUMES += [{"view": "right", "box": (21, 28, 3, 11), "span": (34, 38), "inflate": 1, "paint": "#FFE070", "test": yellow, "mix": 0.3}]  # chest
VOLUMES += [{"view": "right", "box": (4, 13, 0, 15), "span": (32, 40), "inflate": 1, "paint": RED, "mix": 0.35}]  # head
VOLUMES += paint3("front", (10, 29, 17, 30), (10, 18), (8, 16), infl=0.5)   # left wing root
VOLUMES += paint3("front", (10, 29, 42, 55), (10, 18), (8, 16), infl=0.5)   # right wing root

SPIKES = []
G, OR, Y, R, DR = "#FFD928", "#FF9A1E", "#FFF060", "#D8283A", "#A81848"
# beak
SPIKES += [{"a": (36, 7, 8), "b": (36, 0, 10.5), "r": 3.0, "r_tip": 0.6, "colour": "#FFC820", "colour_to": "#FFE860"},
           {"a": (36, 6, 10), "b": (36, 2, 11.5), "r": 1.6, "r_tip": 0.5, "colour": "#FFA010"}]
# crest flames
for dx, tx, ty, tz in [(-2, -6, 14, 0), (0, 0, 17, 0), (2, 6, 14, 0), (-1, -3, 22, 2), (1, 3, 22, 2)]:
    SPIKES += [{"a": (36 + dx, 11, 5), "b": (36 + tx, ty, tz), "r": 1.7, "r_tip": 0.5, "colour": R, "colour_to": Y}]
# wing feathers: bases along the arm (shoulder to wrist), tips on the board's wing outline, red root to yellow tip
feathers = [(9, 0), (3, 3), (0, 8), (1, 13), (3, 18), (6, 22), (10, 26), (15, 29), (21, 31), (27, 33), (14, 5), (8, 11), (5, 16)]
for k, (tx, tz) in enumerate(feathers):
    ay = 14 if k % 2 else 17
    a = (28, ay, 19 + (k % 3) - 1)
    b = (tx, ay + (1 if k % 2 else -1), tz)
    mid = tuple(a[i] + (b[i] - a[i]) * 0.5 for i in range(3))
    SPIKES += both({"a": a, "b": mid, "r": 2.1, "r_tip": 1.7, "colour": R, "colour_to": "#F0501E"})
    SPIKES += both({"a": mid, "b": b, "r": 1.7, "r_tip": 1.3, "colour": "#F0501E", "colour_to": G})
# wing arm roll of gold coverts
SPIKES += both({"a": (29, 15, 19), "b": (20, 15, 9), "r": 2.4, "r_tip": 2.0, "colour": OR, "colour_to": Y})
# tail chains (curling): centre, inner pair, outer pair
SPIKES += chain([(36, 27, 30), (36, 31, 36), (35, 34, 41), (37, 37, 45), (40, 38, 47)], 2.4, 1.2, R, G)
for sgn in (1, -1):
    def px(x):
        return 36 + sgn * (x - 36) if sgn == 1 else 35 - (x - 36)
    SPIKES += chain([(px(33), 26, 30), (px(29), 29, 35), (px(26), 32, 40), (px(25), 35, 44), (px(28), 37, 46)], 2.2, 1.2, DR, Y)
    SPIKES += chain([(px(31), 25, 29), (px(22), 27, 33), (px(15), 30, 38), (px(12), 33, 42), (px(14), 36, 45), (px(19), 36, 46)], 2.2, 1.3, R, G)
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
