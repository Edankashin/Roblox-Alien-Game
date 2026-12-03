import sys, math, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Pebblet"
P = json.load(open(W + "/spec.json"))["palette"]
RL, R, RD, CH, INK = P["rock_light"], P["rock"], P["rock_dark"], P["charcoal"], P["ink"]
CX, CY, CZ, RX, RY, RZ = -0.5, 13, 0, 15.5, 10.5, 13.5
body = Part("body")
body.ellipsoid((CX, CY, CZ), (RX, RY, RZ), R, shell=2)
body.ellipsoid((CX, 7.5, CZ), (14.5, 5.5, 12.5), R, shell=2)
for (x, y, z) in list(body.cells):
    h = ((x // 2) * 7 + (y // 2) * 13 + (z // 2) * 17) % 7
    col = RL if h in (0, 1) or (y >= 17 and h == 2) else (RD if h == 3 and y < 15 else R)
    if y <= 5: col = CH if y <= 4 else RD
    body.set(x, y, z, col)
body.save(W + "/parts/body.json")
def front(x, y):
    zs = [z for (xx, yy, z) in body.cells if xx == x and yy == y]
    return min(zs) if zs else None
face = Part("face")
# big eye on -x side
ex, ey = -5, 15
for x in range(ex - 4, ex + 4):
    for y in range(ey - 4, ey + 4):
        r = max(abs(x - ex), abs(y - ey))
        if (x in (ex - 4, ex + 3) and y in (ey - 4, ey + 3)): continue
        z0 = front(x, y)
        if z0 is None: continue
        for z in range(z0 - 2, z0 + 1): face.set(x, y, z, P["white"])
        if ex - 2 <= x <= ex + 1 and ey - 2 <= y <= ey + 1:
            for z in (z0 - 3,): face.set(x, y, z, P["eye_dark"] if x in (ex - 2, ex + 1) or y in (ey - 2, ey + 1) else P["eye_green"])
for x in (ex - 1, ex):
    for y in (ey - 1, ey):
        z0 = front(x, y); face.set(x, y, z0 - 4, INK)
z0 = front(ex - 1, ey); face.set(ex - 1, ey, z0 - 4, P["white"])
# wink arch +x side
wx, wy = 5, 15
for dx, dy in [(-3, 0), (-2, 1), (-1, 1), (0, 2), (1, 1), (2, 1), (3, 0)]:
    for k in (0, 1):
        x, y = wx + dx, wy + dy - k
        z0 = front(x, y)
        if z0 is not None: face.set(x, y, z0 - 1, INK)
# mouth
for x in range(-4, 4):
    t = (x + 0.5) / 4.0
    ytop = 10 - int(round(1.0 * (1 - t * t)))
    for y in range(6, 11):
        if y <= ytop and y >= 6 + int(round(2.2 * t * t)):
            z0 = front(x, y)
            if z0 is not None: face.set(x, y, z0 - 1, INK if y >= ytop else P["pink_dark"])
for x in range(-3, 0):
    for y in range(3, 8):
        z0 = front(x, 9)
        if z0 is None: continue
        face.set(x, y, z0 - 1, P["pink"] if y > 4 else P["pink_dark"])
for x in (-3, 0):
    z0 = front(x, 10)
face.save(W + "/parts/face.json")
# cheeks
ch = Part("cheeks")
for (cx0, cy0) in [(8, 5), (-13, 8)]:
    for x in range(cx0, cx0 + 3):
        for y in range(cy0, cy0 + 2):
            z0 = front(x if x < 11 else 10, y) if True else 0
            zz = front(max(-12, min(11, x)), y)
            if zz is None: zz = -4
            for z in range(zz - 1, zz + 1): ch.set(x, y, z, P["beige_light"] if y == cy0 + 2 else P["beige"])
ch.save(W + "/parts/cheeks.json")
