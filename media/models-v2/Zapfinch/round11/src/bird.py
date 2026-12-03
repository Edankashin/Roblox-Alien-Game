import sys, math, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11"
P = {k: v for k, v in json.load(open(W + "/spec.json"))["palette"].items()}
CL, C, CM, CD = P["cyan_light"], P["cyan"], P["cyan_mid"], P["cyan_dark"]
Y, G, WH, WS = P["yellow"], P["gold"], P["white"], P["white_shade"]
EG, PU, EW, LA = P["eye_green"], P["pupil"], P["eye_white"], P["lash"]

def shift(p, dy, dz):
    p.cells = {(x, y + dy, z + dz): c for (x, y, z), c in p.cells.items()}
# ---------------- BODY
body = Part("body")
CX, CY, CZ = -0.5, 14.5, -5
RX, RY, RZ = 10, 10.5, 14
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
    if z < -11 and 8 <= y <= 20 and u <= 7 and y % 2 == 0 and ((x // 2) + (y // 2)) % 2 == 0: body.set(x, y, z, CL)
colmin = {}
for (x, y, z) in body.cells:
    colmin[(x, z)] = min(colmin.get((x, z), 999), y)
for (x, z), y0 in colmin.items():
    if z >= -2 and (z // 2) % 2 == 0:
        for k in (0, 1):
            body.clear(x, y0 + k, z)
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
HX, HY, HZ = -0.5, 27.5, -12.5
def rbox(x, y, z, rx, ry, rz, n=4):
    return (abs(x - HX) / rx) ** n + (abs(y - HY) / ry) ** n + (abs(z - HZ) / rz) ** n <= 1
shape = set()
for x in range(-7, 7):
    for y in range(21, 36):
        for z in range(-20, -4):
            if rbox(x, y, z, 4.6, 4.6, 5.6, 3.2) and y <= 31 and -18 <= z <= -7:
                if y > 31 - max(0, (-14 - z)) * 0.8: continue     # wedge slope to the beak
                shape.add((x, y, z))
for (x, y, z) in shape:
    nb = [(x+2,y,z),(x-2,y,z),(x,y+2,z),(x,y-2,z),(x,y,z+2),(x,y,z-2)]
    if all(n in shape for n in nb): continue
    top = max(yy for (xx, yy, zz) in shape if xx == x and zz == z)
    if y >= top - 0 and y >= 30: c = CL
    elif y == top and top >= 28: c = CL
    else: c = CM if y <= 24 else (C if (y + z) % 4 else CM)
    head.set(x, y, z, c)
# lighter flat cap and brow
for (x, y, z) in list(head.cells):
    if y == 31: head.set(x, y, z, CL)
for z in range(-17, -10):
    for x in (5, -6):
        head.set(x, 30, z, CL)       # brow ridge overhanging the eye
for y in range(25, 29):
    for x in (4, -5): head.set(x, y, -10, WS)
shift(head, 2, -1)
head.save(W + "/parts/head.json")

# ---------------- EYES
eyes = Part("eyes")
ex = 5
for z in range(-16, -10):
    for y in range(24, 30):
        if abs(z + 13.5) > 2 and abs(y - 26.5) > 2: continue
        eyes.set(ex, y, z, LA)
for z in range(-15, -11):
    for y in range(25, 29):
        eyes.set(ex, y, z, EG)
for z in (-14, -13):
    for y in (26, 27):
        eyes.set(ex, y, z, PU)
eyes.set(ex, 27, -14, EW)
eyes.mirror_x()
shift(eyes, 2, -1)
eyes.save(W + "/parts/eyes.json")

# ---------------- BEAK
beak = Part("beak")
for z in range(-24, -18):
    x0, x1 = (-1, 0) if z <= -23 else (-2, 1)
    t = (-19 - z) / 5.0
    top = 28 - int(t * 1.2); bot = 25 + int(t * 1.0)
    for y in range(bot, top + 1):
        for x in range(x0, x1 + 1):
            beak.set(x, y, z, G if y == bot else Y)
for y in (24, 23):
    beak.set(-1, y, -24, G); beak.set(0, y, -24, G)
shift(beak, 2, -1)
beak.save(W + "/parts/beak.json")

# ---------------- ANTENNAE
ant = Part("antennae")
ant.line((2, 31, -11), (3, 37, -3), Y)
ant.box((3, 37, -3), (4, 38, -2), CL)
ant.mirror_x()
shift(ant, 2, -1)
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
