import sys, math, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11"
P = {k: v for k, v in json.load(open(W + "/spec.json"))["palette"].items()}
CL, C, CM, CD = P["cyan_light"], P["cyan"], P["cyan_mid"], P["cyan_dark"]
Y, G, WH, WS = P["yellow"], P["gold"], P["white"], P["white_shade"]
EG, PU, EW, LA = P["eye_green"], P["pupil"], P["eye_white"], P["lash"]

# ---------------- BODY
body = Part("body")
CX, CY, CZ = -0.5, 15, -4
RX, RY, RZ = 10, 10.5, 13
def scallop(x, y, z):
    ang = math.atan2(x - CX, z - CZ)
    arc = ang * 9.0
    row = (y - 1) // 3
    c = int(math.floor(arc + (row % 2) * 2)) % 4
    k = (y - 1) % 3
    if k == 0: return CL if c in (1, 2) else C
    if k == 1: return C if c in (1, 2) else CM
    return CM if c in (1, 2) else C
body.ellipsoid((CX, CY, CZ), (RX, RY, RZ), C, shell=2)
for (x, y, z) in list(body.cells):
    body.set(x, y, z, scallop(x, y, z))
for (x, y, z) in list(body.cells):
    u = abs(x - CX)
    # slim white/yellow stripe low on the back flank only
    if z > 4 and 10 <= y <= 21 and u >= 3:
        dz = abs(z - 7)
        if dz <= 1: body.set(x, y, z, WH)
        elif dz <= 2: body.set(x, y, z, Y)
    # chevron zigzag low on the flank
    if 5 <= y <= 12 and -10 <= z <= 3 and u >= 5:
        zz = (z + 20) % 6
        tri = zz if zz < 3 else 6 - zz
        yy = 8 + tri
        if y == yy or y == yy - 1: body.set(x, y, z, WH)
        elif y == yy + 1 or y == yy - 2: body.set(x, y, z, Y)
    # yellow crescent at the belly front
    if y <= 8 and z < 0 and u <= 6 and z >= -12:
        if y <= 5 or (y == 6 and u <= 4) or (y == 7 and u <= 2): body.set(x, y, z, Y if y > 5 else G)
    if z < -10 and 9 <= y <= 19 and u <= 5: body.set(x, y, z, CL if (y + z) % 3 else C)
body.save(W + "/parts/body.json")

# ---------------- LEGS
legs = Part("legs")
legs.box((3, 0, 3), (4, 5, 6), C)
legs.box((3, 2, 3), (4, 3, 6), Y)      # knee band
legs.box((3, 0, 3), (4, 1, 6), C)
def toe(x0, z0, x1, z1):
    n = 5
    for k in range(n + 1):
        t = k / n
        x = round(x0 + (x1 - x0) * t); z = round(z0 + (z1 - z0) * t)
        c = C if k >= n - 1 else Y
        legs.set(x, 0, z, c)
        if k < 3: legs.set(x, 1, z, Y)
toe(3, 3, 3, -2); toe(4, 3, 7, -2); toe(3, 3, 0, -2)
legs.box((3, 0, 6), (4, 0, 7), Y)
legs.mirror_x()
legs.save(W + "/parts/legs.json")

# ---------------- HEAD
head = Part("head")
HX, HY, HZ = -0.5, 28, -12.5
def rbox(x, y, z, rx, ry, rz, n=4):
    return (abs(x - HX) / rx) ** n + (abs(y - HY) / ry) ** n + (abs(z - HZ) / rz) ** n <= 1
shape = set()
for x in range(-7, 7):
    for y in range(21, 36):
        for z in range(-20, -4):
            if rbox(x, y, z, 5.4, 5.4, 5.8, 3.2) and y <= 33 and -18 <= z <= -7:
                shape.add((x, y, z))
for (x, y, z) in shape:
    inner = rbox(x, y, z, 3.4, 3.4, 3.8, 3.2) and (x, y + 1, z) in shape
    if inner and (x, y - 1, z) in shape: continue
    if y == 33 and not (-3 <= x <= 2 and -16 <= z <= -9): continue
    c = CL if y >= 31 else (C if (y + z) % 4 else CM)
    if y <= 24: c = CM
    head.set(x, y, z, c)
head.box((-2, 33, -15), (1, 33, -10), CL)
for (x, y, z) in list(head.cells):
    if abs(x - HX) >= 4.0 and abs(y - 28) <= 2 and -17 <= z <= -9 and (y <= 26 or z >= -10): head.set(x, y, z, WH)
head.save(W + "/parts/head.json")

# ---------------- EYES
eyes = Part("eyes")
ex = 5
ECZ, ECY = -13, 28
for dz in range(-2, 3):
    for dy in range(-2, 3):
        z, y = ECZ + dz, ECY + dy
        r = max(abs(dz), abs(dy))
        if abs(dz) == 2 and abs(dy) == 2: continue
        eyes.set(ex, y, z, LA if r == 2 else EG)
for z in (ECZ - 1, ECZ):
    for y in (ECY - 1, ECY):
        eyes.set(ex, y, z, PU)
eyes.set(ex, ECY + 1, ECZ - 1, EW)
eyes.mirror_x()
eyes.save(W + "/parts/eyes.json")

# ---------------- BEAK
beak = Part("beak")
for z in range(-23, -18):
    if z <= -22: x0, x1 = -1, 0
    else: x0, x1 = -2, 1
    t = (-19 - z) / 4.0
    top = 29 - int(t * 1.2); bot = 26 + int(t * 1.0)
    for y in range(bot, top + 1):
        for x in range(x0, x1 + 1):
            beak.set(x, y, z, G if y == bot else Y)
beak.set(-1, 25, -23, G); beak.set(0, 25, -23, G)
beak.save(W + "/parts/beak.json")

# ---------------- ANTENNAE
ant = Part("antennae")
ant.line((2, 33, -12), (3, 38, -5), Y)
ant.line((2, 34, -12), (3, 38, -6), Y)
ant.box((3, 38, -4), (4, 39, -3), CL)
ant.box((3, 38, -4), (3, 39, -3), C)
ant.mirror_x()
ant.save(W + "/parts/antennae.json")

# ---------------- WINGS
wings = Part("wings")
def feather(x0, x1, root, tip, wid):
    (rz, ry), (tz, ty) = root, tip
    n = int(max(abs(tz - rz), abs(ty - ry))) + 1
    for k in range(n + 1):
        t = k / n
        z = rz + (tz - rz) * t; y = ry + (ty - ry) * t
        w = wid * (1 - 0.65 * t)
        for dy in range(-int(w), int(w) + 1 + (1 if w >= 1 else 0)):
            c = CL if (k + dy) % 4 == 0 else C
            for x in range(x0, x1 + 1):
                wings.set(x, round(y) + dy, round(z), c)
for (tz, ty) in ((6, 12), (5, 9), (3, 8), (6, 14)):
    feather(10, 12, (-3, 16), (tz, ty), 2)
feather(10, 12, (-2, 17), (6, 16), 1)
# yellow rim along the top and spine
for z in range(-6, 7):
    y = 18 - max(0, (z + 6) // 6)
    wings.set(12, y, z, Y); wings.set(11, y, z, Y); wings.set(10, y, z, Y)
for k in range(0, 9):
    wings.set(12, round(16 - 0.6 * k), round(-3 + k), Y)
for dz in range(-1, 2):
    for dy in range(-1, 2):
        wings.set(13, 15 + dy, -3 + dz, WH if (dz or dy) else CL)
wings.mirror_x()
wings.save(W + "/parts/wings.json")
