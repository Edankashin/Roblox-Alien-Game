"""Otis recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 52 rows.
An octopus of parts: glass helmet ball, two ear cups, a backpack with an antenna, a mantle, eight thick tentacles
(front pair, back pair, two side curls) painted purple with pink suckers."""
BLOCKS_TALL = 52
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
CRUMBS = 6
TRIM = [("front", 0, 51, 0, 62), ("right", 0, 51, 0, 51)]
pink = lambda r, g, b: r > 200 and g < 190 and b > 140 and r > g + 40
PU = "#9A50E0"
PK = "#F27AC0"
import math
def curl(bx, y, d, R0=5.5, R1=2.0, row0=38, off=10, turn=300, r0=3.0, r1=1.3):
    cx, cr = bx + d * off, row0 + 3.5
    pts = [(bx, y, row0), (bx + d * off * 0.4, y, row0 + 5)]
    n = 12
    for i in range(n + 1):
        t = i / n
        R = R0 + (R1 - R0) * t
        th = math.radians(90 + turn * t)
        pts.append((cx - d * R * math.cos(th), y, cr + R * math.sin(th)))
    out = []
    m = len(pts) - 1
    for i in range(m):
        ra = r0 + (r1 - r0) * i / m
        rb = r0 + (r1 - r0) * (i + 1) / m
        a, b = pts[i], pts[i + 1]
        def sh(p):
            vx, vr = cx - p[0], cr - p[2]
            L = max(1e-6, math.hypot(vx, vr))
            return (p[0] + vx / L * 1.7, y - 1, p[2] + vr / L * 1.7)
        out.append({"a": a, "b": b, "r": ra, "r_tip": rb, "colour": PU})
        if i >= 1:
            out.append({"a": sh(a), "b": sh(b), "r": ra * 0.5, "r_tip": rb * 0.5, "colour": PK})
    return out
SPIKES = []
SPIKES += curl(23, 12, -1, 8, 3, off=12)
SPIKES += curl(43, 12, 1, 8, 3, off=12)
SPIKES += curl(26, 11, -1, 4.5, 2, off=5, row0=41, turn=290)
SPIKES += curl(36, 11, 1, 4.5, 2, off=5, row0=41, turn=290)
SPIKES += curl(20, 34, -1, 7, 2.5, off=10)
SPIKES += curl(44, 34, 1, 7, 2.5, off=10)
SPIKES += curl(10, 22, -1, 4, 1.8, off=4, row0=40)
SPIKES += curl(54, 22, 1, 4, 1.8, off=4, row0=40)
NR = 30
for _i in range(NR):   # thin cream rim of the helmet, a circle facing front
    t0 = 2 * math.pi * _i / NR
    t1 = 2 * math.pi * (_i + 1.2) / NR
    SPIKES.append({"a": (30 + 16.0 * math.cos(t0), 9.5, 20 + 14.0 * math.sin(t0)), "b": (30 + 16.0 * math.cos(t1), 9.5, 20 + 14.0 * math.sin(t1)),
                   "r": 1.2, "r_tip": 1.2, "colour": "#F2E8D4"})
RINGS = [{"c": (30, 23, 20 - 14 * k / 5), "r": (16.5 * (1 - (k / 5) ** 2) ** 0.5 + 0.5, 14.5 * (1 - (k / 5) ** 2) ** 0.5 + 0.5), "t": 0.5, "colour": "#CFE0F8"} for k in (1, 2, 3, 4)]
VOLUMES = []
VOLUMES += [
    {"view": "front", "box": (9, 27, 9, 17), "span": (15, 29), "inflate": 0.5},                  # ear cup left
    {"view": "front", "box": (9, 27, 44, 52), "span": (15, 29), "inflate": 0.5},                 # ear cup right
    {"view": "right", "box": (12, 33, 38, 51), "span": (42, 58), "inflate": 0.4},                # backpack
    {"view": "front", "box": (0, 17, 52, 56), "span": (40, 44), "outside": True},                # antenna
]
SHAPES = [{"c": (30, 22, 20), "r": (15.5, 12, 13.5), "p": 2.0},   # head inside the glass, board cells show
          {"c": (31, 22, 36), "r": (15, 13, 6), "p": 2.4, "paint": True, "colour": PU}]          # mantle under the helmet
STAMP = [("front", 8, 31, 0, 62, lambda r, g, b: True), ("front", 32, 37, 25, 38, lambda r, g, b: r + g + b > 250)]
FINE = 4
# clear glass: the near-white cloud over the forehead becomes the glass blue (above) and the face purple (below);
# the white streaks at columns 23-25 and 36-38 on rows 6-8 and the rim stay as the board has them
FILL = [
    ("front", 9, 11, 26, 42, "#8DB8EC", lambda r, g, b: r > 205 and g > 220 and b > 240),
    ("right", 9, 17, 8, 24, "#8DB8EC", lambda r, g, b: 200 < r < 246 and g > 215 and b > 240),
    ("left", 9, 17, 8, 24, "#8DB8EC", lambda r, g, b: 200 < r < 246 and g > 215 and b > 240),
    ("right", 9, 17, 8, 18, "#A9CCF5", lambda r, g, b: r > 225 and g > 235 and b > 240),
    ("left", 9, 17, 8, 18, "#A9CCF5", lambda r, g, b: r > 225 and g > 235 and b > 240),
    ("front", 12, 14, 26, 31, "#8460C8", lambda r, g, b: r > 200 and b > 240 and g < 225),
]
# the reference's eyes (about 0.20 of the head, 6 cells of 31): dark lid, yellow iris, orange lower edge, solid dark pupil, white shine; mirrored about column 31
EK, EY, EO, EP, EW = "#1C1830", "#FDB800", "#F5960A", "#0A0818", "#FFFFFF"
EYE = ["KKKKKK", "KYYPPK", "YYWPPY", "YYPPPY", "YYPPPY", "YOOPOY", "KOOOOK"]
_hx = {"K": EK, "Y": EY, "O": EO, "P": EP, "W": EW}
PIXELS = [("front", 18 + i, 23 + j, _hx[ch]) for i, rw in enumerate(EYE) for j, ch in enumerate(rw)]
PIXELS += [("front", 18 + i, 39 - j, _hx[ch]) for i, rw in enumerate(EYE) for j, ch in enumerate(rw)]
SPIKES_SHARP = False  # this recipe was tuned with spikes snapped to the CHUNK blocks
# moving parts, in 52-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "antenna", "front": (52, 58), "right": (39, 48), "rows": (0, 12), "pivot": "bottom"},
]
