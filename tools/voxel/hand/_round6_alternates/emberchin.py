"""Emberchin recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 60 rows.
A creature of parts: a painted purple cube body, four dark legs, two raised eyes, and flame spikes built by hand as stacked
boxy painted shapes (red base, orange middle, yellow tip) pointing straight up or straight out."""
BLOCKS_TALL = 60
CRUMBS = 6
CALM = 14
SMOOTH = 1
COLOURS = 72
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
def spike(f, d, row, direction, length, t=2.5):
    """f = front column, d = right column, row = where it leaves the body; direction up / left / right / back / front"""
    length *= 1.5
    out, seg = [], length / 3.0
    for i in range(3):
        m = (i + 0.5) * seg
        if direction == "up":
            out.append(box((f, d, row - m), (t, t, seg / 2), COLS[i]))
        elif direction == "left":
            out.append(box((f - m, d, row), (seg / 2, t, t), COLS[i]))
        elif direction == "right":
            out.append(box((f + m, d, row), (seg / 2, t, t), COLS[i]))
        elif direction == "back":
            out.append(box((f, d + m, row), (t, seg / 2, t), COLS[i]))
        else:
            out.append(box((f, d - m, row), (t, seg / 2, t), COLS[i]))
    return out
def eye(c):
    return [box((c, 5, 34.5), (4.2, 2.6, 7.5), "#E8B02A"), box((c, 2.8, 34.5), (1.2, 1.2, 5.0), "#F0E08A")]
SHAPES = eye(22) + eye(40)
for f, d, L in [(26, 24, 15), (36, 24, 15), (31, 24, 11), (18, 13, 8), (44, 13, 8), (18, 36, 8), (44, 36, 8),
                (31, 13, 6), (31, 36, 6), (20, 24, 6), (42, 24, 6)]:
    SHAPES += spike(f, d, 17, "up", L)
for f in (16, 24, 38, 46):
    SHAPES += spike(f, 8, 17, "up", 5)
for side, f0, name in [(-1, 11, "left"), (1, 51, "right")]:
    for row, d, L in [(22, 18, 9), (28, 31, 11), (35, 20, 12), (41, 30, 10), (47, 24, 8)]:
        SHAPES += spike(f0 + side * 0, d, row, name, L)
for f, row, L in [(18, 24, 8), (31, 30, 10), (44, 36, 9), (24, 42, 8), (38, 47, 8)]:
    SHAPES += spike(f, 44, row, "back", L)
for f in (15, 47):
    SHAPES += spike(f, 5, 48, "front", 6)
for f in range(14, 49, 4):
    SHAPES.append(box((f, 6, 16), (2, 1.4, 1.0), COLS[(f // 4) % 2]))
STAMP = [("front", 46, 52, 22, 38, dark)]
FINE = 4
# moving parts: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "quillR", "front": (-5, 10), "right": (0, 60), "rows": (19, 50), "pivot": "centre"},   # side quills; the alien's right is the viewer's left
    {"name": "quillL", "front": (52, 72), "right": (0, 60), "rows": (19, 50), "pivot": "centre"},
    {"name": "ember", "front": (10, 50), "right": (0, 45), "rows": (0, 17), "pivot": "bottom"},   # the crown of flames
]
