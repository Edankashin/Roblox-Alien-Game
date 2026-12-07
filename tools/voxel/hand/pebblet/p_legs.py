"""legs: four short legs. Rows 27..28 lime moss cuff (row 26 gets 1-cell moss bumps on the outer face, stepped top, notch at
the middle in the back view), row 29..30 cream toes (2-3 chunky blocks per leg, narrow stone gaps), stone grey-purple elsewhere."""
from .shared import *
HEX = {"L1": "#A8D820", "L2": "#B8E030", "L3": "#98C818",
       "C": "#F0D8C8", "CH": "#F8E8DC",
       "S1": "#6A607A", "S2": "#7A7090", "S3": "#8A80A0", "S4": "#5A5068"}
PAL = {"legs_" + k: v for k, v in HEX.items()}
FRONT_Y = (6, 11)
BACK_Y = (16, 21)
LEFT_X = {27: (6, 11), 28: (6, 11), 29: (6, 11), 30: (6, 11)}
RIGHT_X = {27: (16, 22), 28: (16, 22), 29: (16, 22), 30: (16, 22)}
BUMPS = {"front": (1, 2, 3), "right": (1, 2, 3), "left": (1, 2, 3), "back": (1, 4)}


def c(n):
    return "legs_" + n


def moss(r, t, w):
    if r == 27:
        return "L2" if t not in (0,) else "L1"
    return "L3" if t in (0, w - 1) else "L1"


def toe(r, t, w, face):
    gap = (w - 1) // 2
    if t == gap:
        if r == 29:
            return "S3" if face == 0 else "S2"
        return "S4"
    if t in (0, w - 1):
        return "S2"
    return "CH" if r == 29 else "C"


def build(g):
    g.begin("legs")
    for r in range(27, 31):
        for (x0, x1), is_right in ((LEFT_X[r], False), (RIGHT_X[r], True)):
            for y0, y1 in (((6, 21),) if r == 27 else (FRONT_Y, BACK_Y)):
                m = layer(g, r, x0, x1, y0, y1, p=8.0, slack=0.2)
                for i, j, k in cells(g, m):
                    x, y = i - OX, j - OY
                    ds = [(y - y0 if y0 == 6 else 99, 0), (y1 - y if y1 == 21 else 99, 1),
                          (x1 - x if is_right else 99, 2), (x - x0 if not is_right else 99, 3)]
                    d, face = min(ds)
                    if d > 0 and r >= 27 and not (r >= 29 and d <= 1):
                        g.cubes([(i, j, k)], c("S4" if r < 29 else "S1"))
                        continue
                    if d > 1:
                        g.cubes([(i, j, k)], c("S1"))
                        continue
                    if face in (0, 1):
                        w = x1 - x0 + 1
                        t = x - x0 if face == 0 else x1 - x
                    else:
                        if y <= FRONT_Y[1]:
                            ya, yb = FRONT_Y
                        elif y >= BACK_Y[0]:
                            ya, yb = BACK_Y
                        else:
                            g.cubes([(i, j, k)], c("S4"))
                            continue
                        w = yb - ya + 1
                        t = y - ya if face == 2 else yb - y
                    n = moss(r, t, w) if r < 29 else toe(r, t, w, face)
                    g.cubes([(i, j, k)], c(n))
    # moss bumps on row 26 (outer faces only, only where a cube exists already)
    kk = K(26)
    for (x0, x1), is_right in ((LEFT_X[27], False), (RIGHT_X[27], True)):
        for ya, yb in (FRONT_Y, BACK_Y):
            for face, view in ((0, "front"), (1, "back"), (2, "right"), (3, "left")):
                if face == 2 and not is_right or face == 3 and is_right:
                    continue
                if face == 0 and ya != 6 or face == 1 and yb != 21:
                    continue
                w = (x1 - x0 + 1) if face < 2 else (yb - ya + 1)
                for t in BUMPS[view]:
                    if t >= w:
                        continue
                    if face == 0:
                        pos = (x0 + t, ya)
                    elif face == 1:
                        pos = (x1 - t, yb)
                    elif face == 2:
                        pos = (x1, ya + t)
                    else:
                        pos = (x0, yb - t)
                    ci, cj = OX + pos[0], OY + pos[1]
                    if g.v[ci, cj, kk] > 0:
                        g.cubes([(ci, cj, kk)], c("L2" if t != 1 else "L1"))
