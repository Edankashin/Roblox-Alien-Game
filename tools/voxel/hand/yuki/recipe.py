"""Yuki recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 56 rows.
A nine-tailed white fox of painted parts: head with ears (face stamped), body, four legs with red feet, nine tails built as chains
of painted shapes fanning out from the rump with red tips."""
BLOCKS_TALL = 56
CHUNK = 2
CRUMBS = 6
CALM = 14
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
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
]
SHAPES = []

SPIKES = []


def blob(c, r, colour=WHITE, p=2.6):
    SHAPES.append({"c": c, "r": r, "p": p, "paint": True, "colour": colour, "outside": True})


# head: skull, muzzle, cheek fluff, neck (the board's white head is missing from its outlines)
blob((33, 18, 17), (9, 8, 7))
blob((33, 6, 22.5), (3, 7, 2.6))
blob((33, 17, 25), (11, 7, 3.5))
blob((33, 23, 31), (8, 7.5, 7))
blob((33, 0.8, 21.5), (1.6, 1.2, 1.6), "#2A1C24")
for ex in (25, 41):
    sd = 1 if ex > 33 else -1
    SPIKES.append({"a": (ex - sd * 1, 21, 16), "b": (ex + sd * 1, 21, 6), "r": 5.6, "r_tip": 3.6, "colour": WHITE})
    SPIKES.append({"a": (ex + sd * 1, 21, 6), "b": (ex + sd * 2, 21, 0), "r": 3.4, "r_tip": 0.6, "colour": RED})
blob((24, 24, 9), (2, 1.6, 3.5), "#F2A0B0", p=2.4)
blob((42, 24, 9), (2, 1.6, 3.5), "#F2A0B0", p=2.4)


def tail(pts, r0, r1, red_from=3):
    """pts: list of (front col, right col, row) from the rump out; shapes get thinner; the last ones are red."""
    n = len(pts)
    for i, c in enumerate(pts):
        rad = r0 + (r1 - r0) * i / max(1, n - 1)
        SHAPES.append({"c": c, "r": (rad, rad, rad), "p": 2.4, "paint": True, "colour": RED if i >= red_from else WHITE, "outside": True})


def line(a, b, k):
    return [tuple(a[j] + (b[j] - a[j]) * i / (k - 1) for j in range(3)) for i in range(k)]


BASE = (33, 50, 32)
TIPS = [(20, 62, 3), (46, 62, 3), (33, 72, 4), (11, 76, 12), (55, 76, 12), (33, 84, 14), (5, 80, 28), (61, 80, 28), (33, 89, 42)]


def lerp(a, b, t):
    return tuple(a[j] + (b[j] - a[j]) * t for j in range(3))


for tip in TIPS:
    base = (BASE[0] + (tip[0] - 33) * 0.4, BASE[1] + (tip[1] - 66) * 0.15, BASE[2] + (tip[2] - 20) * 0.18)
    k = lerp(base, tip, 0.5)
    knee = (k[0], min(k[1] + 5, 92), min(k[2] + 3, 50))
    mid = lerp(knee, tip, 0.3)
    SPIKES.append({"a": base, "b": knee, "r": 3.2, "r_tip": 3.8, "colour": WHITE})
    SPIKES.append({"a": knee, "b": mid, "r": 3.7, "r_tip": 3.4, "colour": WHITE})
    SPIKES.append({"a": mid, "b": tip, "r": 3.6, "r_tip": 1.8, "colour": WHITE, "colour_to": RED})
    side = 1 if tip[0] >= 33 else -1
    if tip[0] == 33:
        side = 1
    blob((knee[0] + side * 3.8, knee[1], knee[2]), (1.2, 2.4, 2.4), RED, p=2.4)
    blob((knee[0] + side * 4.4, knee[1], knee[2]), (0.8, 1.2, 1.2), WHITE, p=2.4)
for lx in (27, 39):
    SPIKES.append({"a": (lx, 24, 39), "b": (lx, 24, 52), "r": 3.4, "r_tip": 2.7, "colour": WHITE})
    SPIKES.append({"a": (lx, 47, 37), "b": (lx, 48, 52), "r": 4.2, "r_tip": 2.8, "colour": WHITE})
    SPIKES.append({"a": (lx, 24, 52), "b": (lx, 21.5, 54), "r": 3.1, "r_tip": 3.0, "colour": RED})
    SPIKES.append({"a": (lx, 48, 52), "b": (lx, 45.5, 54), "r": 3.1, "r_tip": 3.0, "colour": RED})
STAMP = [("front", 8, 27, 24, 44, face)]
GOLD = "#F2B91E"
RINGS = [{"c": (33, 22, 33), "r": (8.5, 7.5), "tilt": 0, "dip": 25, "t": 1.4, "colour": RED}]
blob((33, 15, 38), (3.2, 2.8, 3.2), GOLD, p=2.4)       # bell on the collar
blob((26, 17, 36), (2.2, 2, 2.2), GOLD, p=2.4)
blob((40, 17, 36), (2.2, 2, 2.2), GOLD, p=2.4)
blob((22, 22, 21), (1.8, 1.8, 2.4), GOLD, p=2.4)   # bell earrings
blob((44, 22, 21), (1.8, 1.8, 2.4), GOLD, p=2.4)
def ghost(r, g, b):
    return not (r > 225 and g > 215 and b > 215) and not (r > 170 and g < 90 and b < 100) and not (r > 200 and g > 150 and b < 120)


FILL = [("right", 26, 46, 14, 52, WHITE, ghost), ("front", 26, 46, 8, 58, WHITE, ghost)]
FINE = 4
PAINT = False
CALM = 0
SPIKES_SHARP = False  # this recipe was tuned with spikes snapped to the CHUNK blocks
