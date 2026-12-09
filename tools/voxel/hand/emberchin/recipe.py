"""Emberchin recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A creature of parts: a painted purple cube body, four dark legs, two raised eyes, and flame spikes built by hand as stacked
boxy painted shapes (red base, orange middle, yellow tip) pointing straight up or straight out."""
BLOCKS_TALL = 60
CRUMBS = 6
CALM = 14
SMOOTH = 1
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
TRIM = [("front", 0, 59, 0, 61), ("right", 0, 59, 0, 52)]
dark = lambda r, g, b: r + g + b < 150
LEG = "#2E1040"
BODY = "#4C1A4E"
VOLUMES = [
    {"view": "right", "box": (16, 54, 5, 44), "span": (11, 51), "paint": BODY},
    {"view": "right", "box": (50, 59, 12, 18), "span": (16, 22), "paint": LEG},
    {"view": "right", "box": (50, 59, 12, 18), "span": (39, 45), "paint": LEG},
    {"view": "right", "box": (50, 59, 30, 36), "span": (16, 22), "paint": LEG},
    {"view": "right", "box": (50, 59, 30, 36), "span": (39, 45), "paint": LEG},
]
COLS = ["#C8281E", "#F07818", "#F8D830"]
def box(c, r, col):
    return {"c": c, "r": r, "p": 8, "paint": True, "colour": col, "outside": True}
def spike(f, d, row, direction, length, t=3.4):
    """f = front column, d = right column, row = where it leaves the body; direction up / left / right / back / front"""
    length *= 1.9
    out = []
    for i in range(3):
        seg = length * (0.3, 0.3, 0.4)[i]
        m = length * (0.0, 0.3, 0.6)[i] + seg / 2
        tt = t * (1.3, 1.0, 0.6)[i]
        if direction == "up":
            out.append(box((f, d, row - m), (tt, tt, seg / 2), COLS[i]))
        elif direction == "left":
            out.append(box((f - m, d, row), (seg / 2, tt, tt), COLS[i]))
        elif direction == "right":
            out.append(box((f + m, d, row), (seg / 2, tt, tt), COLS[i]))
        elif direction == "back":
            out.append(box((f, d + m, row), (tt, seg / 2, tt), COLS[i]))
        else:
            out.append(box((f, d - m, row), (tt, seg / 2, tt), COLS[i]))
    return out
def eye(c):
    return [box((c, 5, 34.5), (4.2, 2.6, 7.5), "#E8B02A"), box((c, 2.8, 34.5), (1.2, 1.2, 5.0), "#F0E08A")]
SHAPES = eye(22) + eye(40)
for f, d, L in [(26, 24, 22), (36, 24, 22), (31, 24, 14), (18, 13, 13), (44, 13, 13), (18, 36, 13), (44, 36, 13),
                (31, 13, 9), (31, 36, 9)]:
    SHAPES += spike(f, d, 17, "up", L)
for f in (16, 24, 38, 46):
    SHAPES += spike(f, 8, 17, "up", 5)
for side, f0, name in [(-1, 11, "left"), (1, 51, "right")]:
    for row, d, L in [(22, 18, 12), (28, 31, 14), (35, 20, 15), (41, 30, 13), (47, 24, 10)]:
        SHAPES += spike(f0 + side * 0, d, row, name, L)
for f, row, L in [(18, 24, 11), (31, 30, 13), (44, 36, 12), (24, 42, 11), (38, 47, 11)]:
    SHAPES += spike(f, 44, row, "back", L)
for f in (15, 47):
    SHAPES += spike(f, 5, 48, "front", 6)
for f in range(14, 49, 4):
    SHAPES.append(box((f, 6, 16), (2, 1.4, 1.0), COLS[(f // 4) % 2]))

def tick(a, b, r=3.0):
    return {"a": a, "b": b, "r": r, "r_tip": r * 0.8, "square": True, "colour": "#C8281E", "colour_to": "#F8D830"}
SPIKES = []
for side, x0, x1 in [(-1, 13, -4), (1, 49, 65)]:
    for d, row in [(12, 33), (38, 26), (40, 40), (26, 25), (10, 46)]:
        SPIKES.append(tick((x0, d, row), (x1, d, row), 3.6))
    for d, row in [(14, 21), (38, 22)]:
        SPIKES.append(tick((x0 - side * 3, d, row + 2), (x1 + (7 if side < 0 else -7), d, row - 11), 3.6))
PIXELS = [("front", r, c, "#2A0A30") for r in (44, 45, 46) for c in range(27, 37)]
STAMP = [("front", 41, 47, 26, 38, dark)]
FINE = 4
# moving parts: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "quillR", "front": (-5, 10), "right": (0, 60), "rows": (18, 51), "pivot": "centre"},   # side quills; the alien's right is the viewer's left
    {"name": "quillL", "front": (52, 72), "right": (0, 60), "rows": (18, 51), "pivot": "centre"},
    {"name": "ember", "front": (11, 51), "right": (0, 45), "rows": (0, 16), "pivot": "bottom"},   # the crown of flames
]
