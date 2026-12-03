import sys, math
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part

W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11"
CL, C, CM, CD, Y, G = "2BDCE9", "18BFE0", "08ACD1", "107B93", "F3D91F", "EFBB17"
p = Part("tail", mover=False)
HUB = (0.0, 20.0)
EYES = []

# (angle from up, length, half width, yellow tip, eye fraction or None, yellow body, plateau fraction, eye radius)
RIGHT = [
    (180, 23, 1.5, True, None, False, 0.8, 0),   # straight down (half, mirrored)
    (160, 23, 1.6, True, None, False, 0.8, 0),
    (138, 28, 3.0, True, 0.74, False, 0.7, 3),
    (115, 30, 3.0, True, 0.70, False, 0.7, 3),
    (98, 33, 6.8, True, 0.78, False, 0.7, 3),
    (70, 33, 6.8, True, 0.72, False, 0.7, 3),
    (44, 32, 4.0, False, 0.55, True, 0.65, 3),
    (22, 38, 3.0, False, 0.58, False, 0.65, 2),
]
MIDDLE = (0, 39, 3.0)


def hw(u, L, H, kf=0.7):
    k = kf * L
    if u < k:
        return min(H, 1.5 + 0.45 * u)
    uq = k + 2 * int((u - k) / 2)
    return max(0.6, H * (1 - (uq - k) / (L - k)))


def feather(a, L, H, ytip, idx, ybody=False, kf=0.7):
    ar = math.radians(a)
    dx, dy = math.sin(ar), math.cos(ar)
    body = Y if ybody else CL
    stripe = Y if ybody else C
    cells = {}
    for x in range(-36, 37):
        for y in range(-6, 62):
            rx, ry = x + 0.5 - HUB[0], y + 0.5 - HUB[1]
            u = rx * dx + ry * dy
            v = rx * dy - ry * dx
            if u < 2 or u > L:
                continue
            h = hw(u, L, H, kf)
            av = abs(v)
            if av > h:
                continue
            col = body
            if int(u / 3) % 2 == 1 and av < h - 1:
                col = stripe
            lower = v * (-dx) < 0 if abs(dx) > 0.01 else v > 0
            if lower and h - av < 1.0:
                col = G if ybody else CM
            if ytip and u > L - 4:
                col = Y
            thin = u > L - 3
            cells[(x, y)] = (col, thin)
    return cells


def put(cells):
    for (x, y), (col, thin) in cells.items():
        if x < 0:
            continue
        for z in ((11,) if thin else (10, 11, 12)):
            p.set(x, y, z, col)


for i, (a, L, H, yt, ef, yb, kf, er) in enumerate(RIGHT):
    put(feather(a, L, H, yt, i, yb, kf))
    if ef:
        ar = math.radians(a)
        ue = ef * L
        EYES.append((yb, er, round(HUB[0] + math.sin(ar) * ue - 0.5), round(HUB[1] + math.cos(ar) * ue - 0.5)))
a, L, H = MIDDLE
put(feather(0, L, H, False, 1, True, 0.65))
mey = round(HUB[1] + 0.68 * L - 0.5)
p.mirror_x()

EC = {3: Y, 2: C, 1: Y, 0: CD}
for yb, er, ex, ey in EYES:
    for dx in range(-er, er + 1):
        for dy in range(-er, er + 1):
            if abs(dx) == er and abs(dy) == er and er == 3:
                continue
            d = max(abs(dx), abs(dy))
            col = EC[d + (3 - er)] if er == 3 else {2: Y, 1: C, 0: CD}[d]
            if yb and col == Y:
                col = G
            for z in (10, 11, 12, 13):
                for X in (ex + dx, -1 - (ex + dx)):
                    p.set(X, ey + dy, z, col)
for x in range(-3, 3):  # middle eye 6 wide, symmetric about x=-0.5
    for dy in range(-2, 3):
        ax = int(abs(x + 0.5))  # 0..2
        d = max(ax, abs(dy))
        col = {2: G, 1: C, 0: CD}[d]
        for z in (10, 11, 12, 13):
            p.set(x, mey + dy, z, col)
p.save(W + "/parts_flat/tail.json")
