import sys, math, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Gaiabloom"
P = json.load(open(W + "/spec.json"))["palette"]
IV, IS, TN, TD = P["ivory"], P["ivory_shade"], P["tan"], P["tan_dark"]
LF, LD, LL = P["leaf"], P["leaf_dark"], P["leaf_light"]
PK, PL = P["pink"], P["pink_light"]
GD, WH, EG, INK, NS, EP = P["gold"], P["white"], P["eye_green"], P["ink"], P["nose"], P["ear_pink"]

def shell2(cells):
    """keep the outer two layers of a solid set of cells."""
    nb = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
    s = set(cells)
    surf = {c for c in s if any((c[0]+d[0], c[1]+d[1], c[2]+d[2]) not in s for d in nb)}
    l2 = {c for c in s if c not in surf and any((c[0]+d[0], c[1]+d[1], c[2]+d[2]) in surf for d in nb)}
    return surf | l2

def superell(c, h, n=4):
    out = set()
    for x in range(math.floor(c[0]-h[0]), math.ceil(c[0]+h[0])+1):
        for y in range(math.floor(c[1]-h[1]), math.ceil(c[1]+h[1])+1):
            for z in range(math.floor(c[2]-h[2]), math.ceil(c[2]+h[2])+1):
                d = (abs(x-c[0])/h[0])**n + (abs(y-c[1])/h[1])**n + (abs(z-c[2])/h[2])**n
                if d <= 1: out.add((x, y, z))
    return out

# ---------------- BODY
body = Part("body")
CX, CY, CZ = -0.5, 34, 1
for c in shell2(superell((CX, CY, CZ), (8.0, 9.4, 14.4), 2)):
    x, y, z = c
    col = IV
    ang = math.atan2(x - CX, z - CZ)
    row = y // 3
    sc = int(math.floor(ang * 5 + (row % 2) * 2)) % 4
    if y < 37 and sc in (1, 2) and y % 3 == 0: col = IS
    if z >= 0 and y <= 31:
        col = TN if (y <= 28 or sc in (0, 1)) else IV
        if y == 27 or (y == 29 and sc == 3): col = TD
    body.set(x, y, z, col)
# chest tufts hanging below, rows of 3
for ci, x0 in enumerate(range(-7, 6, 3)):
    for zi, z0 in enumerate((-13, -10, -7)):
        u = abs(x0 + 1 - CX)
        low = 22 + ((ci + zi) % 3) + (1 if u > 3 else 0) + (1 if zi == 2 else 0)
        for x in range(x0, x0 + 3):
            for z in range(z0, z0 + 3):
                for y in range(low, 29):
                    if (x, y, z) in body.cells and y >= 27: continue
                    k = (29 - y) // 3
                    body.set(x, y, z, IV if (k + ci) % 2 == 0 else IS)
        # pointed tip
        for x in range(x0, x0 + 3):
            for z in range(z0, z0 + 3):
                if (x, z) != (x0 + 1, z0 + 1) and not (x == x0 + 1 or z == z0 + 1):
                    body.clear(x, low, z)
body.save(W + "/parts/body.json")

# ---------------- NECK
neck = Part("neck")
solid = set()
for y in range(36, 55):
    t = (y - 36) / 18
    zb = round(-6 - 3 * t); zf = round(-14 - 3 * t)
    hw = 5 - round(1.0 * t)          # x -hw..hw-1 : 10 wide tapering to 8
    for x in range(-hw, hw):
        for z in range(zf, zb + 1):
            e = max(abs(x + 0.5) / (hw - 0.0), 0)
            if abs(x + 0.5) > hw - 1 and (z == zf or z == zb) and False: continue
            solid.add((x, y, z))
for (x, y, z) in shell2(solid):
    t = (y - 36) / 18
    zb = round(-6 - 3 * t)
    col = IV
    if (y // 3) % 2 == 0 and abs(x + 0.5) > 3: col = IS
    if z >= zb - 1 and abs(x + 0.5) <= 1.5:
        col = TN if (y // 3) % 2 == 0 else TD     # tan stripe down the back
    elif z >= zb - 1 and abs(x + 0.5) <= 2.5:
        col = TN
    neck.set(x, y, z, col)
# chest fluff ruff in front, rows of 3
for y in range(38, 51):
    t = (y - 36) / 18
    zf = round(-14 - 3 * t)
    k = (y - 38) // 3
    for x in range(-4, 4):
        if abs(x + 0.5) > 3 - (1 if y > 47 else 0): continue
        if (x + k) % 3 == 0 and y % 3 == 2: continue
        neck.set(x, y, zf - 1, IV if (k + (x + 8) // 3) % 2 == 0 else IS)
for y in range(41, 50, 3):
    t = (y - 36) / 18; zf = round(-14 - 3 * t)
    for x in range(-3, 3): neck.set(x, y, zf - 2, IS if (y // 3) % 2 else IV)
neck.save(W + "/parts/neck.json")

# ---------------- HEAD
head = Part("head")
hs = superell((-0.5, 55, -12.5), (4.9, 5.7, 5.3), 4)
hs = {c for c in hs if -4 <= c[0] <= 3 and 50 <= c[1] <= 60 and -17 <= c[2] <= -8}
for (x, y, z) in shell2(hs):
    col = IV
    if y >= 58 and z >= -16: col = TN
    if y >= 59 and z >= -15: col = TD if (x + z) % 4 == 0 else TN
    if y >= 57 and z < -16: col = TN
    if abs(x + 0.5) <= 1 and y >= 57: col = TN
    if y == 50 or (y <= 52 and z >= -11 and abs(x + 0.5) >= 3): col = IS
    head.set(x, y, z, col)
# muzzle: tapering box, tan upper face + nose stripe
ms = set()
for z in range(-26, -16):
    t = (-17 - z) / 9
    hw = 3 - round(1.0 * t)               # x -hw..hw-1 : 6 wide at back, 4 at tip
    y0 = 50 + round(0.7 * t); y1 = 55 - round(0.8 * t)
    for x in range(-hw, hw):
        for y in range(y0, y1 + 1):
            if t > 0.8 and abs(x + 0.5) > hw - 1 and (y == y0 or y == y1): continue
            ms.add((x, y, z))
for (x, y, z) in ms:
    t = (-17 - z) / 9
    y1 = 55 - round(0.8 * t)
    col = IV
    if y >= y1 - 0 or (y >= y1 - 1 and abs(x + 0.5) <= 1.5): col = TN
    if abs(x + 0.5) <= 0.6 and y >= y1 - 2: col = TN
    if y == 50 + round(0.7 * t): col = IS
    head.set(x, y, z, col)
# nose 4x2x2 and mouth line (smile curls up at the back end)
head.box((-2, 53, -27), (1, 54, -26), NS)
for z in range(-26, -19):
    for x in (-3, 2):
        if (x, 51, z) in head.cells or (x, 52, z) in head.cells:
            head.set(x, 51, z, INK)
for x in (-3, 2):
    head.set(x, 52, -20, INK)
for x in (-2, -1, 0, 1):
    head.set(x, 50, -26, INK) if (x, 50, -26) in head.cells else None
# eyes (right side x=4, mirrored to x=-5): ink outline, green iris, ink pupil, white highlight
eye = Part("eye")
for z in range(-17, -11):
    for y in range(54, 59):
        corner = z in (-17, -12) and y in (54, 58)
        if corner: continue
        edge = z in (-17, -12) or y in (54, 58)
        eye.set(4, y, z, INK if edge else EG)
for z, y in [(-15, 57)]: eye.set(4, y, z, WH)
for z in (-15, -14):
    for y in (55, 56): eye.set(4, y, z, INK)
eye.set(4, 57, -14, WH)  if False else None
for z in range(-17, -11):
    for y in range(55, 58):
        head.set(3, y, z, IV) if (3, y, z) not in head.cells else None
        head.set(2, y, z, IV) if (2, y, z) not in head.cells else None
eye.mirror_x()
head.cells.update(eye.cells)
# soft tan blush above the eye plates keeps them readable
for z in range(-17, -11):
    for sx in (4, -5):
        if (sx, 59, z) in head.cells: pass
# head leaves: cheek clusters and under-jaw clusters
def leafy(p, cx, cy, cz, sx):
    for dx, dy, dz, c in [(0,0,0,LF),(sx,0,0,LD),(0,1,0,LL),(0,-1,0,LD),(0,0,1,LD),(0,0,-1,LF),(sx,1,0,LF),(sx,0,1,LL),(2*sx,0,1,LD),(0,-1,-1,LF),(sx,-1,0,LD),(sx,0,-1,LD),(0,1,1,LF)]:
        p.set(cx + dx, cy + dy, cz + dz, c)
for sx, cx in ((1, 4), (-1, -5)):
    leafy(head, cx, 52, -10, sx)
    leafy(head, cx, 50, -13, sx)
    leafy(head, cx, 53, -12, sx)
leafy(head, -1, 48, -12, 1); leafy(head, -1, 48, -9, -1); leafy(head, 0, 47, -11, 1); leafy(head, -2, 47, -11, -1)
leafy(head, -2, 49, -9, -1)
head.save(W + "/parts/head.json")

# ---------------- EARS
ears = Part("ears")
r = Part("ear")
for i in range(0, 25):
    t = i / 24
    y = round(55 + 11 * t)
    cx = 5 + 4.5 * t
    z0 = round(-10 + 4 * t)
    w = 3.3 * math.sin(math.pi * min(1, t ** 0.7 * 1.0)) + 0.6 * (1 - t)
    for x in range(math.floor(cx - w), math.ceil(cx + w) + 1):
        if abs(x - cx) > w: continue
        rim = abs(x - cx) > w - 1.1 or t > 0.9
        for dz in (0, 1):
            col = IV if rim else (EP if dz == 0 else TN)
            if t < 0.12 and not rim: col = TN
            r.set(x, y, z0 + dz, col)
        if rim: r.set(x, y, z0 + 2, TN) if False else None
for k in list(r.cells): ears.cells[k] = r.cells[k]
ears.mirror_x()
ears.save(W + "/parts/ears.json")
