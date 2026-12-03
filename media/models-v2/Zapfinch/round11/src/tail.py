import sys, math
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part

W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11"
CL, C, CM, CD, Y = "2BDCE9", "18BFE0", "08ACD1", "107B93", "F3D91F"
p = Part("tail", mover=False)
HUB = (0.0, 20.0)
EYES = []

# (angle from up, length, half width, yellow tip, eye position fraction or None)
RIGHT = [
    (160, 24, 5.5, True, 0.68),
    (140, 30, 6.0, True, 0.78),
    (115, 32, 6.2, True, 0.68),
    (90, 30, 6.3, False, 0.78),
    (62, 30, 6.3, False, 0.68),
    (36, 31, 6.3, False, 0.8),
    (20, 33, 6.0, False, 0.62),
]
MIDDLE = (0, 35, 6.2)


def hw(u, L, H):
    k = 0.7 * L
    if u < k:
        return min(H, 2.0 + 0.45 * u)
    uq = k + 2 * int((u - k) / 2)
    return max(0.6, H * (1 - (uq - k) / (L - k)))


def feather(a, L, H, ytip, idx):
    ar = math.radians(a)
    dx, dy = math.sin(ar), math.cos(ar)
    body = CL if idx % 2 == 0 else C
    cells = {}
    for x in range(-34, 35):
        for y in range(0, 58):
            rx, ry = x + 0.5 - HUB[0], y + 0.5 - HUB[1]
            u = rx * dx + ry * dy
            v = rx * dy - ry * dx
            if u < 2 or u > L:
                continue
            h = hw(u, L, H)
            av = abs(v)
            if av > h:
                continue
            col = CM if (h - av < 1.0 or u > L - 1.6) else body
            if ytip and u > 0.55 * L:
                col = "EFBB17" if (h - av < 1.0 or u > L - 1.6) else Y
            thin = u > L - 3
            cells[(x, y)] = (col, thin)
    return cells


def put(cells, mirror_half):
    for (x, y), (col, thin) in cells.items():
        if mirror_half and x < 0:
            continue
        for z in ((11,) if thin else (10, 11, 12)):
            p.set(x, y, z, col)


for i, (a, L, H, yt, ef) in enumerate(RIGHT):
    put(feather(a, L, H, yt, i), True)
    if ef:
        ar = math.radians(a)
        ue = ef * L
        EYES.append((round(HUB[0] + math.sin(ar) * ue - 0.5), round(HUB[1] + math.cos(ar) * ue - 0.5)))
a, L, H = MIDDLE
put(feather(0, L, H, False, len(RIGHT)), True)
mey = round(HUB[1] + 0.78 * L - 0.5)
p.mirror_x()

EC = {3: Y, 2: C, 1: Y, 0: CD}
for ex, ey in EYES:
    for dx in range(-3, 4):
        for dy in range(-3, 4):
            if abs(dx) == 3 and abs(dy) == 3:
                continue
            col = EC[max(abs(dx), abs(dy))]
            for z in (10, 11, 12, 13):
                for X in (ex + dx, -1 - (ex + dx)):
                    p.set(X, ey + dy, z, col)
for x in range(-4, 4):  # 8 wide, symmetric about x=-0.5
    for dy in range(-3, 4):
        ax = int(abs(x + 0.5) - 0.5 + 0.5)  # 0..3 (cell offset from centre pair)
        d = max(ax, abs(dy))
        if ax == 3 and abs(dy) == 3:
            continue
        col = EC[d] if d else CD
        for z in (10, 11, 12, 13):
            p.set(x, mey + dy, z, col)
p.save(W + "/parts_flat/tail.json")
