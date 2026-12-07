"""Pebblet blockout. Board measured at N = 31 blocks tall (front figure 27 wide, right figure 26 deep); one cube per block
(LINE_EVERY = 1). Rows: r = 0 is the top block row of the board figure, r = 30 the bottom.
Axes: x right, y back (front faces -y), z up. Front column c -> cube i = OX + c; right column c -> cube j = OY + c (the right
figure has the front at its left); row r -> cube k = OZ + 30 - r.
Grid margin: 4 empty cubes on every side (35 = 27 + 8, 34 = 26 + 8, 39 = 31 + 8)."""
import numpy as np

ORDER = ["body", "legs", "stone_low", "stone_high", "pebble_top", "pebble_front", "pebble_back", "moss", "cheek_l",
         "cheek_r", "brow", "eye", "mouth", "tongue", "emblem"]
LINE_EVERY = 1
HERO_DIR = (-0.5, -1, 0.27)
GLOW = ()
OX, OY, OZ = 4, 4, 4
GRID = (35, 34, 39)

# per board row (0 = top): (first, last) filled column, from measure.py Pebblet 31
FRONT = [(12, 14), (11, 15), (11, 15), (11, 15), (10, 17), (9, 18), (9, 17), (6, 19), (6, 19), (5, 20), (4, 22), (3, 22),
         (2, 23), (3, 23), (1, 24), (1, 25), (1, 25), (0, 25), (0, 25), (0, 26), (0, 26), (0, 26), (1, 26), (2, 25), (3, 24),
         (4, 22), (6, 21), (6, 22), (6, 22), (6, 22), (6, 21)]
RIGHT = [(12, 14), (11, 16), (11, 16), (11, 15), (9, 17), (9, 17), (9, 17), (8, 19), (7, 20), (5, 20), (4, 21), (4, 22),
         (3, 23), (4, 23), (2, 24), (1, 24), (1, 25), (1, 25), (4, 25), (3, 25), (1, 25), (1, 25), (1, 25), (1, 24), (3, 23),
         (6, 22), (6, 21), (6, 21), (6, 21), (6, 21), (6, 21)]

# body face (y of the flat front, right column) per row where the eye, mouth, tongue and cheeks sit proud of it
FACE_Y0 = {r: RIGHT[r][0] for r in range(31)}
for _r in range(14, 18):
    FACE_Y0[_r] = 5
for _r in range(19, 24):
    FACE_Y0[_r] = 5

# Parts (bounding box in grid cubes; board rows / columns: front cols, right cols, back, left)
# body         i 4..30  j 8..29  k 8..30   rows 9..26; front 0..26; right 1..25 (face flat at right col 5)
# legs         i 10..26 j 10..25 k 4..11   rows 27..30; front 6..11 and 16..22; right 6..11 and 16..21
# stone_low    i 16..23 j 12..18 k 25..27  rows 7..9; front 12..19; right 8..14
# stone_high   i 13..21 j 13..21 k 28..30  rows 4..6; front 9..17; right 9..17
# pebble_top   i 15..19 j 15..20 k 31..34  rows 0..3; front 11..15; right 11..16
# pebble_front i 10..15 j 12..17 k 25..27  rows 7..9; front 6..11; right (hidden behind stone_low); left cols 14..18
# pebble_back  i 10..15 j 19..24 k 25..27  rows 7..9; front hidden; right 15..20; left cols 6..9; back cols 15..20
# moss         cap rows 10..12 all round (front right half purple), row 9 patches, rows 13..22 side patches and drips
# cheek_l      i 10..13 k 13..15  rows 19..21; front 6..9, flat on the face
# cheek_r      i 26..29 j 7..10 k 12..14  rows 20..22; front 22..25; right 3..5
# brow         i 12..16 k 17  row 17; front 8..12 (closed-eye arch)
# eye          i 20..26 j 5..8 k 11..17  rows 13..19; front 16..22; right 1..4 (white plate on the face, iris out)
# mouth        i 16..21 j 7..8 k 11..14  rows 20..23; front 12..17
# tongue       i 17..20 j 5..7 k 11..13  rows 21..23; front 13..16; right 1..2 (sticks out of the face)
# emblem       back view cols 10..17 rows 16..21 (peach square spiral flush on the back face)


def K(r):
    return OZ + 30 - r


def layer(g, r, x0, x1, y0, y1, p=4.0, slack=0.6, dz=0):
    """boolean mask: the superellipse in plan spanning inclusive board columns x0..x1 (front) and y0..y1 (right) at row r"""
    X0, X1, Y0, Y1 = OX + x0, OX + x1 + 1, OY + y0, OY + y1 + 1
    cx, cy = (X0 + X1) / 2.0, (Y0 + Y1) / 2.0
    hx, hy = (X1 - X0) / 2.0 + slack, (Y1 - Y0) / 2.0 + slack
    m = (np.abs((g.x - cx) / hx) ** p + np.abs((g.y - cy) / hy) ** p) <= 1.0
    m &= (g.x >= X0) & (g.x < X1) & (g.y >= Y0) & (g.y < Y1)
    k = K(r) + dz
    return m & (g.z >= k) & (g.z < k + 1)


def noise(i, j, k, s=0):
    return (((i * 73856093) ^ (j * 19349663) ^ (k * 83492791) ^ (s * 9973)) % 1000) / 1000.0


def cells(g, mask):
    return list(zip(*[a.tolist() for a in np.nonzero(mask)]))


def put_by(g, mask, pick):
    """place the cubes of mask; pick(i, j, k) returns the colour name"""
    for i, j, k in cells(g, mask):
        g.cubes([(i, j, k)], pick(i, j, k))
BLOCKS_TALL = 31
