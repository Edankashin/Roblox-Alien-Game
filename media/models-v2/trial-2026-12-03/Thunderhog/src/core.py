import sys; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from common import *
# ---- BODY
body = Part("body")
body.ellipsoid((-0.5, 20, 4), (13, 14, 13), NV, shell=2)
CZ = 4
for (x, y, z) in list(body.cells):
    u = abs(x + 0.5)
    row = (z + 20) // 3
    if y <= 18 or (y <= 21 and z < -4):
        c = GR if (y + z // 3) % 3 else WH
        if y <= 12 and (z//3) % 2: c = GR
    elif y >= 31:
        c = Y if u <= 2.5 else NV
    else:
        c = DP if row % 2 == 0 else NV
        if y >= 27 and row % 2 == 1: c = DP
        if u > 9 and 20 <= y <= 24 and row % 2 == 0: c = SK
    body.set(x, y, z, c)
# yellow energy lines on the flank (zigzag)
for (x, y, z) in list(body.cells):
    u = abs(x + 0.5)
    if u >= 9 and -9 <= z <= 20:
        zz = (z + 30) % 8; tri = zz if zz < 4 else 8 - zz
        if y in (17 + tri, 18 + tri, 19 + tri) and 17 <= y <= 24: body.set(x, y, z, Y)
body.save(W + "/parts/body.json")
# ---- HEAD
head = Part("head")
HX, HY, HZ = -0.5, 29, -16.5
for x in range(-11, 11):
    for y in range(15, 46):
        for z in range(-28, -4):
            n = 3.0
            if (abs(x - HX) / 9) ** n + (abs(y - HY) / 12) ** n + (abs(z - HZ) / 10) ** n <= 1:
                u = abs(x - HX)
                head.set(x, y, z, GR if (y <= 24 and u > 2.5) else (ST if y % 6 < 3 else NV))
for (x, y, z) in list(head.cells):  # hollow
    if all(((x + a, y + b, z + c) in head.cells) for a, b, c in [(2,0,0),(-2,0,0),(0,2,0),(0,-2,0),(0,0,2),(0,0,-2)]): head.clear(x, y, z)
for (x, y, z) in list(head.cells):
    if y >= 35 and z > -20 and abs(x + .5) > 3: head.set(x, y, z, DP)
# eyes: a flat plate on the head's front, right side then mirrored
ey = Part("eyes")
col = {}
for (x, y, z) in head.cells: col[(x, y)] = min(col.get((x, y), 99), z)
zp = min(col[(x, y)] for x in range(3, 9) for y in range(31, 37) if (x, y) in col) - 1
for x in range(3, 9):
    for y in range(31, 38):
        z0 = col.get((x, y), zp + 3)
        c = IN
        if 4 <= x <= 7 and 32 <= y <= 35: c = Y
        if 6 <= x <= 7 and 32 <= y <= 34: c = IN
        if x == 4 and y == 35: c = WH
        if y == 37 and x < 5: continue
        if y == 36 and x < 4: continue
        for z in range(zp, z0):
            ey.set(x, y, z, c)
xmax = {}
for (x, y, z) in head.cells: xmax[(y, z)] = max(xmax.get((y, z), -99), x)
for y in range(31, 38):
    for z in range(-25, -19):
        if (y, z) not in xmax: continue
        c = IN
        if 32 <= y <= 35 and -24 <= z <= -21: c = Y
        if 32 <= y <= 34 and -24 <= z <= -23: c = IN
        if y == 35 and z == -21: c = WH
        if y == 37 and z > -23: continue
        for x in range(xmax[(y, z)] + 1, xmax[(y, z)] + 3): ey.set(x, y, z, c)
ey.mirror_x()
ey.save(W + "/parts/eyes.json")
head.save(W + "/parts/head.json")
# ---- SNOUT + NOSE
sn = Part("snout")
sn.box((-3, 20, -31), (2, 28, -26), SN)
sn.box((-3, 28, -30), (2, 28, -26), GR)
sn.box((-4, 20, -33), (3, 27, -32), Y)
sn.box((-4, 27, -33), (3, 27, -33), GO)
for x in (-2, 1): sn.box((x, 23, -34), (x, 24, -33), IN)
sn.box((-2, 21, -33), (1, 21, -33), GO)
sn.save(W + "/parts/snout.json")
# ---- EARS
ea = Part("ears")
for k in range(7):
    w = 4 - k // 2
    ea.box((4, 37 + k, -20), (4 + w, 37 + k, -16), NV)
for k in range(1, 5):
    ea.box((5, 37 + k, -20), (4 + 3 - k // 2, 37 + k, -19), PK)
ea.mirror_x()
ea.save(W + "/parts/ears.json")
# ---- TUSKS
tu = Part("tusks")
pts = [(4, 20), (5, 22), (5, 24), (5, 26), (4, 28), (3, 29)]
for i, (x, y) in enumerate(pts):
    z = -25 - i // 2 if i < 4 else -28
    tu.box((x, y, z - 1), (x + 1, y + 1, z), IV if i < 4 else Y)
tu.box((5, 22, -28), (6, 23, -26), WH)
tu.mirror_x()
tu.save(W + "/parts/tusks.json")
