import sys, math, json
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/trial/Gaiabloom"
P = json.load(open(W + "/spec.json"))["palette"]
IV, IS, TN, TD = P["ivory"], P["ivory_shade"], P["tan"], P["tan_dark"]
LF, LD, LL = P["leaf"], P["leaf_dark"], P["leaf_light"]
GO, GL, WH = P["gold"], P["gold_light"], P["white"]
LEAFS = [LF, LD, LF, LL]

# ---------------- LEGS (one side + mirror)
legs = Part("legs")
def leg(x0, z0, hock):
    x1 = x0 + 3
    def zz(y): return 1 if (hock and 10 <= y <= 16) else 0
    for y in range(4, 27):
        if y >= 17: base = IS if y % 3 == 0 else IV
        elif y == 16: base = None
        else: base = TD if y % 4 == 0 and y > 6 else TN
        if y <= 5: base = IV
        for x in range(x0, x1 + 1):
            for z in range(z0, z0 + 4):
                c = base if base else (IV if (x + z) % 2 else TN)
                legs.set(x, y, z + zz(y), c)
    # gold hoof, 5 wide
    for y in range(0, 4):
        for x in range(x0, x0 + 5):
            for z in range(z0 - 1, z0 + 4):
                legs.set(x, y, z, GL if y == 3 and (x + z) % 3 == 0 else GO)
    # leaf guard ring y 9..15
    for y in range(9, 16):
        for x in range(x0 - 1, x1 + 2):
            for z in range(z0 - 1, z0 + 5):
                if x0 <= x <= x1 and z0 <= z <= z0 + 3: continue
                zs = z + zz(y)
                if y == 9: c = LD
                else:
                    idx = ((x + z + 2 * ((y - 9) // 3)) // 3) % 4
                    c = LEAFS[idx]
                    if y == 15 and idx in (0, 2): c = LL
                legs.set(x, y, zs, c)
    # gold diamond on the outside face x1+1 (3 tall, white centre)
    xo = x1 + 1
    zc = z0 + 1 + 1  # middle of the 6 wide ring (z0-1..z0+4)
    zc += zz(12)
    legs.set(xo, 13, zc, GO); legs.set(xo, 11, zc, GO)
    legs.set(xo, 12, zc - 1, GO); legs.set(xo, 12, zc + 1, GO); legs.set(xo, 12, zc, WH)
leg(2, -10, False)   # front, x 2..5, z -10..-7
leg(3, 8, True)      # back, x 3..6, z 8..11
legs.mirror_x()
legs.save(W + "/parts/legs.json")

# ---------------- shared torso test
TC, TR = (-0.5, 34, 1), (8, 9, 14)
def td(x, y, z, grow=0.0):
    return ((x - TC[0]) / (TR[0] + grow)) ** 2 + ((y - TC[1]) / (TR[1] + grow)) ** 2 + ((z - TC[2]) / (TR[2] + grow)) ** 2

# ---------------- MANTLE
def edge(z):
    # lower edge of the leaf layer, with a 3-cell scallop dip
    if z <= 4: b = 43 - (z + 10) * 12 / 14
    elif z <= 22: b = 31 - (z - 4) * 2 / 18
    else: b = 29 - (z - 22) * 2 / 12
    return int(round(b)) + (0 if (z % 3) == 1 else 1)

mantle = Part("mantle")
shell = set()
def add_shell(c, r, zlo, zhi):
    for x in range(-14, 14):
        for y in range(22, 50):
            for z in range(zlo, zhi + 1):
                d = ((x - c[0]) / (r[0] + 1.2)) ** 2 + ((y - c[1]) / (r[1] + 1.2)) ** 2 + ((z - c[2]) / (r[2] + 1.2)) ** 2
                if d <= 1.0 and td(x, y, z) > 1.0: shell.add((x, y, z))
add_shell(TC, TR, -9, 16)
add_shell((-0.5, 33, 20), (6.5, 6, 11), 12, 28)   # rump trail
for (x, y, z) in shell:
    if x in range(-5, 4) and z <= -6: continue
    if td(x, y, z) <= 1.0: continue
    e = edge(z)
    if y < e: continue
    rel = y - e
    L = rel // 3
    if rel == 0: c = GO
    else:
        idx = ((z + 2 * (L % 2)) // 3) % 4
        c = LEAFS[idx]
        if rel % 3 == 1: c = LD if idx != 3 else LF   # scallop edge row of each shingle
    mantle.set(x, y, z, c)
# ivory feather strips hanging below the leaf layer
for z in range(6, 35):
    if z % 3 == 2: continue
    ln = 5 + ((z // 3) % 3) * 2
    for (x, y, zz_) in list(shell):
        if zz_ != z or y != edge(z): continue
        if td(x, y, z) <= 1.0 or (x in range(-5, 4) and z <= -6): continue
        for k in range(1, ln + 1):
            yy = y - k
            if yy < 22: break
            if td(x, yy, z, 0.0) <= 1.0: continue
            mantle.set(x, yy, z, IS if (k % 2 == 0 or k == ln) else IV)
mantle.save(W + "/parts/mantle.json")

# ---------------- TAIL plume
tail = Part("tail")
def blade(root, tip, width, x_thick=2):
    d = [tip[i] - root[i] for i in range(3)]
    n = int(math.sqrt(sum(v * v for v in d))) + 1
    # perpendicular across the blade: dir x (1,0,0)
    ln = math.sqrt(sum(v * v for v in d))
    u = [v / ln for v in d]
    pv = [0 * u[2] - 0 * u[1], u[2] * 1 - 0, 0 - u[1] * 1]  # cross(u,(1,0,0)) = (0, u2, -u1)
    pl = math.sqrt(sum(v * v for v in pv)) or 1
    pv = [v / pl for v in pv]
    for i in range(n * 2 + 1):
        t = i / (n * 2)
        p = [root[k] + d[k] * t for k in range(3)]
        w = math.sin(math.pi * min(1, t * 0.85 + 0.12)) * width / 2 + 0.5
        for a in range(-int(math.ceil(w)), int(math.ceil(w)) + 1):
            if abs(a) > w: continue
            for xt in range(x_thick):
                x = round(p[0]) + xt
                y = round(p[1] + pv[1] * a); z = round(p[2] + pv[2] * a)
                if td(x, y, z) <= 1.0: continue
                seg = int(t * ln) // 3
                if t > 0.88: c = IS if (int(t * ln) + abs(a)) % 2 else IV     # ivory feather tips
                elif a <= -int(w) and 0.15 < t < 0.88 and w > 1.5: c = GO     # gold edge row
                else:
                    c = LEAFS[(seg + (1 if abs(a) > w - 1 else 0)) % 4]
                    if abs(a) >= w - 0.5 and w > 2 and c == LF: c = LD
                tail.set(x, y, z, c)
tips = [(1, 41, 30), (2, 38, 36), (3, 34, 39), (4, 30, 39), (4, 26, 37), (2, 23, 32)]
for i, (tx, ty, tz) in enumerate(tips):
    blade((tx // 2 - 1 + (i % 2), 34 + (ty - 34) // 6, 16), (tx + 1, ty, tz), 10 if i not in (0, 5) else 8, 3)
    # gold tip
    tail.set(tx + 1, ty, tz, GO)
# centre-line blades poking further back
blade((-1, 34, 16), (-1, 34, 38), 6)
tail.set(-1, 41, 34, GO)
tail.mirror_x()
tail.save(W + "/parts/tail.json")
