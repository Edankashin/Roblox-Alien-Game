import sys, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Gaiabloom"
P = json.load(open(W + "/spec.json"))["palette"]
AN, AD, G, GL, WH = P["antler"], P["antler_dark"], P["gold"], P["gold_light"], P["white"]
LF, LD, LL = P["leaf"], P["leaf_dark"], P["leaf_light"]
PK, PL, PD, FC = P["pink"], P["pink_light"], P["pink_dark"], P["flower_core"]

def pts(a, b):
    n = int(max(abs(b[i] - a[i]) for i in range(3))) + 1
    return [tuple(round(a[i] + (b[i] - a[i]) * k / max(1, n - 1)) for i in range(3)) for k in range(n)]

def path(poly):
    out = []
    for a, b in zip(poly, poly[1:]):
        for q in pts(a, b):
            if not out or out[-1] != q: out.append(q)
    return out

def mx(x, side): return x if side > 0 else -1 - x

def antler(p, side, v):
    def S(x, y, z, c): p.set(mx(x, side), y, z, c)
    beam = [(3, 56, -12), (4, 60, -10), (5, 64, -7), (6, 67, -3), (7, 69, 2), (8, 70, 7), (9, 69, 13), (11, 66, 19), (13, 62, 24)]
    for i, (x, y, z) in enumerate(path(beam)):
        for dx in (0, 1):
            for dy in (0, 1):
                c = AD if (i // 3) % 2 and dy == 0 else AN
                if i % 9 in (6, 7) and dy == 1: c = G
                S(x + dx, y + dy, z, c)
    tines = [((5, 64, -7), (9 + v, 70, -9), 2), ((6, 67, -3), (11, 71, -2 + v), 2), ((7, 69, 2), (12, 71, 4), 2), ((8, 70, 7), (15 - v, 70, 10), 2), ((9, 69, 13), (6, 71, 16 + v), 2), ((11, 66, 19), (15, 70, 22), 2), ((13, 62, 24), (13, 57, 26), 2), ((4, 60, -10), (8, 64, -14), 1), ((6, 67, -3), (3, 71, -3), 1)]
    for a, b, th in tines:
        q = path([a, b])
        for j, (x, y, z) in enumerate(q):
            c = AD if j % 3 == 2 else AN
            for t in range(th):
                S(x + t, y, z, c); S(x + t, y + 1, z, AN if c == AD else AD)
        x, y, z = q[len(q) // 2]; S(x, y, z, G)
    for (vx, vy, vz, bot) in [(12, 70, 4, 60), (13, 57, 26, 48)]:
        x = vx + v
        for y in range(vy, bot + 1, -1):
            S(x, y, vz, LF if y % 2 else LD)
            if (vy - y) % 3 == 1: S(x + 1, y, vz, LL)
            if (vy - y) % 3 == 2: S(x - 1, y, vz, LD)
        for dx in (0, 1):
            for dy in (0, 1):
                for dz in (0, 1): S(x + dx, bot + dy, vz + dz, GL)
        S(x, bot, vz, WH)

ant = Part("antlers")
antler(ant, +1, 0); antler(ant, -1, 1)
ant.mark_glow(GL, WH)

bl = Part("blossoms")
def flower(cx, cy, cz, plane="zy", petal=PK, dark=False, leaves=True):
    def put(a, b, c):
        if plane == "zy": bl.set(cx, cy + b, cz + a, c)
        elif plane == "xy": bl.set(cx + a, cy + b, cz, c)
        else: bl.set(cx + a, cy, cz + b, c)
    for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)): put(a, b, petal)
    put(0, 1, PL); put(-1, 0, PL)
    if dark: put(1, 0, PD)
    put(0, 0, FC)
    if leaves:
        put(2, -1, LF); put(-2, 1, LD); put(2, -2, LL)
fl = [  # antlers (3 per side: tips of beam and tines), right x>=0, left mirrored x -> -1-x
    *[(x, y, z, "zy") for (x, y, z) in [(9, 70, -9), (12, 72, -2), (13, 72, 4), (16, 71, 10), (7, 72, 15), (11, 63, 18), (7, 66, -4)]],
    *[(-1 - x, y, z, "zy") for (x, y, z) in [(10, 70, -9), (11, 72, -2), (13, 72, 4), (15, 71, 10), (6, 72, 15), (9, 63, 18), (8, 65, -4)]],
    # mantle: sides and back
    (10, 40, 2, "zy"), (10, 35, 10, "zy"), (10, 41, 16, "zy"), (10, 32, 22, "zy"),
    (-11, 38, 6, "zy"), (-11, 34, 17, "zy"),
    (0, 47, -4, "xz"), (4, 46, 8, "xz"), (-5, 46, 14, "xz"),
    # tail
    (8, 40, 30, "zy"), (8, 34, 36, "zy"), (-2, 38, 34, "xz"), (9, 38, 26, "zy"), (9, 30, 34, "zy"), (9, 26, 30, "zy"), (-10, 36, 28, "zy"), (-10, 30, 34, "zy"), (9, 38, 18, "zy"), (10, 44, 8, "zy"), (10, 36, -2, "zy"),
    # neck
    (5, 47, -12, "zy"), (-6, 41, -12, "zy")]
for i, (x, y, z, pl) in enumerate(fl):
    flower(x, y, z, pl, petal=PK if i % 3 else PD if i % 2 else PK, dark=(i % 4 == 0))
for (x, y, z) in [(6, 63, -12), (-7, 63, -12), (11, 70, -6), (19, 66, -5), (7, 37, 6), (-8, 30, 14), (5, 50, -13)]:
    bl.set(x, y, z, PK)       # buds
bl.set(11, 71, -6, LF); bl.set(-13, 71, -7, LF)

em = Part("emblem")
cy, cz = 32, -6
for a in range(-4, 5):
    for b in range(-4, 5):
        if (abs(a) + 1) * (abs(b) + 1) <= 6:
            for x in (7, 8): em.set(x, cy + b, cz + a, G)
for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
    em.set(8, cy + b, cz + a, PL); em.set(9, cy + b, cz + a, PL)
for a, b in ((1, 1), (-1, 1), (1, -1), (-1, -1)): em.set(8, cy + b, cz + a, PK)
em.set(9, cy, cz, WH); em.set(8, cy, cz, WH)
for b in range(-3, 4):
    for a in range(-1, 2):
        if abs(a) + abs(b) <= 3:
            for x in (7, 8): em.set(x, 24 + b, cz + a, G)
em.set(8, 24, cz, WH); em.set(8, 23, cz, GL); em.set(8, 25, cz, GL)
em.mark_glow(WH)

ha = Part("halo")
import math
for k in range(0, 181, 3):
    t = math.radians(k)
    x = round(-0.5 + 9 * math.cos(t)); y = round(60 + 9 * math.sin(t))
    if y >= 63: ha.set(x, y, -11, GL)
for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): ha.set(3 + dx, 69 + dy, -11, GL)
ha.set(3, 70, -11, WH); ha.set(3, 68, -11, WH); ha.set(3, 69, -11, WH); ha.set(2, 69, -11, WH); ha.set(4, 69, -11, WH)
ha.set(3, 71, -11, WH)
ha.mark_glow(GL, WH)

for n, p in (("antlers", ant), ("blossoms", bl), ("emblem", em), ("halo", ha)):
    p.save("%s/parts/%s.json" % (W, n))
