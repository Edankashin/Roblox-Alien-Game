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
    if k == 0: return C if c in (1, 2) else CL
    return CL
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
    if z < -11 and 8 <= y <= 20 and u <= 7 and y % 2 == 0 and ((x // 2) + (y // 2)) % 2 == 0: body.set(x, y, z, C)
for (x, y, z) in list(body.cells):
    if abs(x - CX) >= 9 and y == 11: body.set(x, y, z, CM)
colmin = {}
for (x, y, z) in body.cells:
    colmin[(x, z)] = min(colmin.get((x, z), 999), y)
for (x, z), y0 in colmin.items():
    if z >= -2 and (z // 2) % 2 == 0:
        for k in (0, 1):
            body.clear(x, y0 + k, z)
for (x, z), y0 in colmin.items():
    if (x, y0 + 2, z) in body.cells and (x, y0 + 2, z) is not None:
        if (x, y0 + 1, z) in body.cells: body.set(x, y0 + 1, z, CM)
        elif (x, y0 + 2, z) in body.cells: body.set(x, y0 + 2, z, CM)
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
legs.cells = {(x + 1, y, z): c for (x, y, z), c in legs.cells.items()}
legs.mirror_x()
legs.save(W + "/parts/legs.json")

# ---------------- HEAD
head = Part("head")
HX, HY, HZ = -0.5, 28.5, -12.5
def rbox(x, y, z, rx, ry, rz, n=4):
    return (abs(x - HX) / rx) ** n + (abs(y - HY) / ry) ** n + (abs(z - HZ) / rz) ** n <= 1
shape = set()
for x in range(-8, 8):
    for y in range(21, 38):
        for z in range(-20, -4):
            if rbox(x, y, z, 5.6, 5.6, 5.6, 3.2) and y <= 33 and -18 <= z <= -7:
                if y > 33 - max(0, (-14 - z)) * 0.8: continue     # wedge slope to the beak
                shape.add((x, y, z))
for (x, y, z) in shape:
    nb = [(x+2,y,z),(x-2,y,z),(x,y+2,z),(x,y-2,z),(x,y,z+2),(x,y,z-2)]
    if all(n in shape for n in nb): continue
    top = max(yy for (xx, yy, zz) in shape if xx == x and zz == z)
    if y >= top - 1 and y >= 31: c = CL
    else: c = C if y % 3 == 0 else CL
    head.set(x, y, z, c)
# lighter flat cap and brow
for (x, y, z) in list(head.cells):
    if y == 33: head.set(x, y, z, CL)
for z in range(-17, -10):
    for x in (6, -7):
        head.set(x, 32, z, CL)       # brow ridge overhanging the eye
for y in range(25, 30):
    for x in (5, -6): head.set(x, y, -8, WS)
shift(head, 3, 2)
head.save(W + "/parts/head.json")

# ---------------- EYES
eyes = Part("eyes")
ex = 6
for z in range(-14, -8):
    for y in range(24, 31):
        if abs(z + 11.5) > 2 and abs(y - 27) > 2: continue
        eyes.set(ex, y, z, LA)
for z in range(-13, -9):
    for y in range(25, 30):
        eyes.set(ex, y, z, EG)
for z in (-12, -11):
    for y in (26, 27):
        eyes.set(ex, y, z, PU)
eyes.set(ex, 27, -12, EW)
eyes.mirror_x()
shift(eyes, 3, 2)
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
shift(beak, 3, 2)
beak.save(W + "/parts/beak.json")

# ---------------- ANTENNAE
ant = Part("antennae")
ant.line((2, 33, -11), (3, 39, -3), Y)
ant.box((3, 39, -3), (4, 40, -2), CL)
ant.mirror_x()
shift(ant, 3, 2)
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
for (tz, ty) in ((6, 10), (5, 7), (3, 6), (6, 13)):
    feather(10, 12, (-3, 19), (tz, ty), 2)
feather(10, 12, (-2, 20), (6, 19), 1)
# yellow rim along the top and spine
for z in range(-6, 7):
    y = 22 - max(0, (z + 6) // 6)
    wings.set(12, y, z, Y); wings.set(11, y, z, Y); wings.set(10, y, z, Y)
for k in range(0, 9):
    wings.set(12, round(19 - 0.9 * k), round(-3 + k), Y)
for dz in range(-1, 2):
    for dy in range(-1, 2):
        wings.set(13, 18 + dy, -3 + dz, WH if (dz or dy) else CL)
wings.mirror_x()
shift(wings, 0, 3)
wings.save(W + "/parts/wings.json")
