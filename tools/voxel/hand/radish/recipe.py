"""Radish recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 88 rows.
Painted parts: magenta radish ball with a cream face patch and a gold belt, green leaves, a purple sun disc with gold rim and rays,
small orbs and tassels, roots."""
BLOCKS_TALL = 88
CHUNK = 2
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 87, 0, 62), ("right", 0, 87, 0, 45)]
green = lambda r, g, b: g > r + 15 and g > b + 15
gold = lambda r, g, b: r > 200 and g > 140 and b < 170
leafy = lambda r, g, b: (g > r + 15 and g > b + 15) or (r > 180 and g < 150)
disc = lambda r, g, b: not ((g > r + 15 and g > b + 15) or (r > 180 and g < 130 and b < 150))
VOLUMES = []   # Round 7: halo, leaves, orbit and legs are hand-built in handbuild.py (hullpaint gives the radish body only)
SHAPES = [
    {"c": (38.5, 20, 60.5), "r": (18.8, 18.5, 15.2), "p": 2.0, "paint": True, "colour": "#D81E7E", "outside": True},                         # radish body
    {"c": (38.5, 20, 82.5), "r": (3.4, 3.2, 4.5), "p": 2.2, "paint": True, "colour": "#F4C9B4", "outside": True},      # root centre
]
SPIKES = [{"a": (38.5, 20, 64), "b": (38.5, 20, 82), "r": 15, "r_tip": 1.6, "colour": "#F4B8A8"}]   # tapering root tip
RINGS = [{"c": (38.5, 20, 58.5), "r": (18.9, 18.6), "tilt": 0, "dip": 22, "t": 1.4, "colour": "#F5C518"}]                   # gold belt
CLEAR = [("front", 46, 47, 14, 62), ("front", 48, 60, 14, 24), ("front", 48, 60, 53, 62), ("front", 61, 75, 14, 62), ("right", 46, 75, 0, 45), ("front", 59, 87, 0, 14)]
STAMP = [("front", 48, 61, 25, 52, lambda r, g, b: g > 120 or r < 120)]   # the board's serene closed-eye face
FINE = 4
# moving parts: front columns, right columns (0 = the face side), rows
PARTS = []   # Round 7: moving parts (halo, pendant, legR, legL) are added by handbuild.py
