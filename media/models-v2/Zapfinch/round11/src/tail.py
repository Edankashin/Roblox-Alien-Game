import sys, math
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part

W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11"
CL, C, CM, CD, Y = "2BDCE9", "18BFE0", "08ACD1", "107B93", "F3D91F"
p = Part("tail", mover=False)
HUB = (0.0, 20.0)
EYES = []

# (angle from up, length, max half width, yellow tip, eye)
RIGHT = [
    (160, 18, 4.2, True, False),
    (142, 23, 4.4, True, False),
    (121, 24, 4.4, True, True),
    (90, 30, 4.0, False, True),
    (62, 30, 3.8, False, True),
    (36, 31, 3.8, False, True),
    (13, 37, 3.8, False, True),
]
MIDDLE = (0, 36, 3.8)


def hw(u, L, H):
    k = 0.55 * L
    if u < k:
        return max(0.8, H * (u / k) ** 1.4)
    return H * max(0.0, 1 - (u - k) / (L - k)) ** 1.1


def feather(a, L, H, ytip):
    ar = math.radians(a)
    dx, dy = math.sin(ar), math.cos(ar)
    cells = {}
    for x in range(-34, 35):
        for y in range(0, 58):
            rx, ry = x + 0.5 - HUB[0], y + 0.5 - HUB[1]
            u = rx * dx + ry * dy
            v = rx * dy - ry * dx
            if u < 2 or u > L:
                continue
            h = hw(u, L, H)
            if u > 0.6 * L:
                h += 0.5 if int(u) % 2 == 0 else -0.5
            av = abs(v)
            if av > h:
                continue
            if av < 0.9:
                col = CL
            elif h - av < 1.5:
                col = CM
            else:
                col = C
            if ytip and u > 0.55 * L and av >= 0.9:
                col = Y if h - av < 2.0 else C
            cells[(x, y)] = (col, (av < 0.6, 0.2 * L < u < 0.5 * L))
    ue = 0.62 * L
    eye = (round(HUB[0] + dx * ue - 0.5), round(HUB[1] + dy * ue - 0.5))
    return cells, eye


for a, L, H, yt, has_eye in RIGHT:
    cells, e = feather(a, L, H, yt)
    for (x, y), (col, spine) in cells.items():
        if x < 0:
            continue
        for z in (11, 12):
            p.set(x, y, z, col)
        if spine[0]:
            for z in (10, 13):
                p.set(x, y, z, Y if spine[1] else CL)
    if has_eye:
        EYES.append(e)

a, L, H = MIDDLE
cells, _ = feather(0, L, H, False)
for (x, y), (col, spine) in cells.items():
    if x < 0:
        continue
    for z in (11, 12):
        p.set(x, y, z, col)
    if spine[0]:
        for z in (10, 13):
            p.set(x, y, z, Y if spine[1] else CL)
mey = round(HUB[1] + 0.74 * L - 0.5)

p.mirror_x()

# side eyes: 5 across (right side, mirrored by hand)
for ex, ey in EYES:
    for dx in range(-2, 3):
        for dy in range(-2, 3):
            d = max(abs(dx), abs(dy))
            if abs(dx) == 2 and abs(dy) == 2:
                continue
            col = {2: Y, 1: C, 0: CD}[d]
            for z in (10, 11, 12, 13):
                for X in (ex + dx, -1 - (ex + dx)):
                    p.set(X, ey + dy, z, col)
# middle eye: 6 across, symmetric about x=-0.5
for x in range(-3, 3):
    for dy in range(-3, 3):
        d = max(int(abs(x + 0.5)), int(abs(dy + 0.5)))
        if d == 2 and abs(x + 0.5) > 2 and abs(dy + 0.5) > 2:
            continue
        col = {2: Y, 1: C, 0: CD}[d]
        for z in (10, 11, 12, 13):
            p.set(x, mey + dy, z, col)
p.save(W + "/parts_flat/tail.json")
