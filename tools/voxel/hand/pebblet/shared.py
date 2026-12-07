"""Pebblet: shared grid, measured tables, helpers. Board measured at N = 44 blocks tall (front 39 wide, right 38 deep);
one cube per block (details are drawn at one block). Rows: 0 = top block row of the board figure, 43 = bottom.
Axes: x right, y back (front faces -y), z up. Front column c -> cube i = OX + c; right column c -> cube j = OY + c
(the right figure has the front at its left); row r -> cube k = OZ + 43 - r."""
import numpy as np

ORDER = ["body", "legs", "stone_high", "stone_low", "pebble_top", "pebble_mid", "cheek_l", "cheek_r", "mouth", "tongue",
         "eye", "brow", "emblem", "moss"]
LINE_EVERY = 1
HERO_DIR = (-0.62, -1, 0.42)
GLOW = ()
OX, OY, OZ = 4, 4, 4
GRID = (47, 46, 52)   # 39 + 8, 38 + 8, 44 + 8: four empty cubes of margin on every side

# per board row (0 = top): (first, last) filled column, from measure.py Pebblet 44
FRONT = [(18, 21), (17, 22), (16, 23), (16, 23), (16, 22), (16, 23), (14, 25), (13, 26), (13, 26), (11, 25), (9, 27), (9, 28),
         (9, 29), (8, 30), (6, 32), (5, 33), (4, 33), (3, 33), (3, 34), (4, 34), (2, 35), (1, 36), (1, 37), (1, 37), (1, 37),
         (0, 37), (0, 37), (0, 38), (0, 38), (0, 38), (0, 38), (2, 38), (2, 37), (3, 37), (4, 35), (5, 33), (7, 31), (8, 31),
         (8, 32), (8, 32), (8, 32), (8, 31), (8, 32), (8, 32)]
RIGHT = [(18, 21), (16, 23), (16, 23), (16, 23), (17, 23), (15, 23), (14, 25), (13, 25), (13, 25), (14, 25), (12, 28), (10, 29),
         (10, 29), (8, 29), (6, 30), (6, 31), (6, 33), (5, 34), (5, 35), (7, 35), (2, 35), (1, 35), (1, 36), (1, 37), (1, 37),
         (1, 37), (5, 37), (5, 37), (1, 37), (1, 37), (1, 37), (1, 37), (1, 36), (1, 36), (4, 35), (5, 33), (9, 33), (9, 31),
         (9, 31), (9, 31), (9, 31), (9, 31), (8, 31), (8, 31)]

# Body proper (front columns clipped to 1..37, front of the face flat at right column 5 where the eye, tongue and
# cheeks are separate parts): (x0, x1, y0, y1) per board row 13..37
BODY = {}
for _r in range(13, 38):
    _f, _b = FRONT[_r], RIGHT[_r]
    BODY[_r] = (max(1, _f[0]), min(37, _f[1]), max(5, _b[0]) if _r < 36 else _b[0], _b[1])

# Parts (bounding box in grid cubes; board rows / columns per view: front cols, right cols, back, left)
# body        i 5..41  j 9..41  k 8..34   rows 13..37; front 1..37; right 5..37
# legs        i 12..36 j 13..35 k 4..9    rows 38..43; front 8..16 and 24..32; right 9..17 and 23..31
# stone_high  i 17..30 j 18..29 k 38..42  rows 5..9;   front 13..26; right 13..25
# stone_low   i 22..33 j 14..26 k 34..37  rows 10..13; front 18..30; right 10..22 (front right of the stack)
# pebble_top  i 20..27 j 20..27 k 43..47  rows 0..4;   front 16..23; right 16..23
# pebble_mid  i 13..33 j 12..33 k 34..37  rows 10..13; front-left lump x 9..18, y 8..19; back lump x 19..29, y 23..29
# cheek_l     front 9..13 rows 27..30 on the face (right cols 3..7)
# cheek_r     front 33..38 rows 28..31 (right cols 4..9) on the front-right corner
# mouth       front 17..26 rows 28..31, flush on the face
# tongue      front 19..24 rows 29..33; right cols 1..4 (sticks out of the face)
# eye         front 24..33 rows 19..27 (white frame), iris x 26..31 rows 20..25; right cols 1..6
# brow        front 11..19 rows 22..25 (closed eye arch on the face)
# emblem      back view cols 13..25 rows 23..31 (nested square spiral on the back)
# moss        cap rows 13..16 all round, drips on the front, left and back, side patches


def K(r):
    return OZ + 43 - r


def noise(i, j, k, s=0):
    return (((i * 73856093) ^ (j * 19349663) ^ (k * 83492791) ^ (s * 9973)) % 1000) / 1000.0


def ell(g, cx0, cx1, cy0, cy1, k, p=3.0):
    """boolean xy mask (nx, ny) for the superellipse spanning inclusive cube ranges cx0..cx1, cy0..cy1"""
    x = np.arange(g.n[0])[:, None] + 0.5
    y = np.arange(g.n[1])[None, :] + 0.5
    a, b = (cx1 - cx0 + 1) / 2.0, (cy1 - cy0 + 1) / 2.0
    cx, cy = (cx0 + cx1 + 1) / 2.0, (cy0 + cy1 + 1) / 2.0
    return (np.abs((x - cx) / a) ** p + np.abs((y - cy) / b) ** p) <= 1.0


def row_fill(g, r, x0, x1, y0, y1, colfn, p=3.0):
    """fill board row r with the superellipse over front columns x0..x1 and right columns y0..y1"""
    m = ell(g, OX + x0, OX + x1, OY + y0, OY + y1, K(r), p)
    k = K(r)
    for i, j in zip(*np.nonzero(m)):
        g.cubes([(i, j, k)], colfn(i, j, k, r))
