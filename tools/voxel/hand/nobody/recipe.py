"""Nobody recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 48 rows.
A round void body with a gold-framed hood (the base keeps it) and a thin pink orbit ring. The board shows the ring only as
stubs at the sides, which would make slabs, so they are trimmed and the ring is built whole as a RING."""
BLOCKS_TALL = 48
ROUND = 2.0
CRUMBS = 40
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 47, 0, 8), ("front", 0, 47, 47, 55), ("right", 28, 36, 0, 8), ("right", 14, 22, 36, 39)]
RINGS = [{"c": (27.5, 23, 24), "r": (27, 20), "tilt": 16, "dip": 22, "t": 1.0, "colour": "#E870F2"},
         {"c": (27.5, 23, 24), "r": (27, 20), "tilt": 16, "dip": 22, "t": 1.15, "colour": "#FFB020", "arc": (25, 62)},
         {"c": (27.5, 23, 24), "r": (27, 20), "tilt": 16, "dip": 22, "t": 1.15, "colour": "#FFB020", "arc": (150, 200)}]
FINE = 4
SHAPES = [
    {"c": (29, 20, 3), "r": (6, 2.6, 2.2), "p": 4, "paint": True, "colour": "#FFB020", "outside": True},
    {"c": (29, 20, 3), "r": (2.2, 2.6, 6), "p": 4, "paint": True, "colour": "#FFB020", "outside": True},
    {"c": (29, 20, 3), "r": (2.8, 3.6, 2.8), "p": 4, "paint": True, "colour": "#FF3CF0", "outside": True},
    {"c": (48, 8, 18), "r": (6, 2.6, 2.2), "p": 4, "paint": True, "colour": "#FFB020", "outside": True},
    {"c": (48, 8, 18), "r": (2.2, 2.6, 6), "p": 4, "paint": True, "colour": "#FFB020", "outside": True},
    {"c": (48, 8, 18), "r": (2.8, 3.6, 2.8), "p": 4, "paint": True, "colour": "#FF3CF0", "outside": True},
    {"c": (21, 4, 34), "r": (6, 2.6, 2.2), "p": 4, "paint": True, "colour": "#FFB020", "outside": True},
    {"c": (21, 4, 34), "r": (2.2, 2.6, 6), "p": 4, "paint": True, "colour": "#FFB020", "outside": True},
    {"c": (21, 4, 34), "r": (2.8, 3.6, 2.8), "p": 4, "paint": True, "colour": "#FF3CF0", "outside": True}]
GOLD = lambda r, g, b: r > 170 and g > 90 and b < 140 and r > b + 80
FILL = [("right", 0, 47, 0, 39, "#5B2FA0", GOLD), ("left", 0, 47, 0, 39, "#5B2FA0", GOLD)]
BRIGHT = lambda r, g, b: (r > 170 and g > 90 and b < 140 and r > b + 80) or (r > 200 and g > 160)
VOLUMES = [
    {"view": "front", "box": (6, 40, 8, 50), "span": (8, 36), "paint": "#5A2EA8", "mix": 0.25, "keep": BRIGHT, "inflate": 1, "inflate_reach": 13},
    {"view": "front", "box": (15, 34, 16, 40), "span": (8, 22), "paint": "#12081E", "mix": 0.3, "keep": lambda r, g, b: r > 170 and g > 100 and b < 160},
]
STAMP = [("front", 20, 31, 17, 38, lambda r, g, b: (r > 170 and g > 100 and b < 160) or (r > 230 and g > 200))]
PARTS = [
    # the whole ring as one part (the thin structure standing off the body), so it can turn; as two boxed halves the arcs across
    # the front and back stayed on the body and the halves could only bob
    {"name": "ring", "thin": (2, 1.5, True), "pivot": "centre"},
    {"name": "shard", "front": (39, 49), "right": (24, 34), "rows": (0, 6), "pivot": "centre"},
]
# Eyes rebuilt at the reference's size (5 x 4 cells each, about 0.10 of the head): bright yellow U, pale hot tips and centre, amber corners, dark hollow.
_EYE = ["PdddP", "YdddY", "YdddY", "AYWYA"]
_HX = {"P": "#FFF59D", "Y": "#FFE64C", "W": "#FFFBE0", "A": "#F4B921", "d": "#14081E"}
PIXELS = [("front", 21 + i, c0 + j, _HX[ch]) for c0 in (23, 31) for i, rw in enumerate(_EYE) for j, ch in enumerate(rw)]
