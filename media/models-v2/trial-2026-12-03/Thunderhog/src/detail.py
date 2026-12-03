import sys; sys.path.insert(0, __import__("os").path.dirname(__import__("os").path.abspath(__file__)))
from common import *
q = Part("quills")
# (x base, y base, z base, dir, length, thickness)
rows = []
for i, z in enumerate(range(-1, 16, 5)):
    yb = 31
    for x, dx in ((0, 0.0), (7, 1.0)):
        yy = yb - (1 if x == 4 else 4 if x == 8 else 0)
        up = 1.4 if z < 0 else 1.0 if z < 8 else 0.55
        L = 28 - abs(z - 3) * 0.4 - (3 if x else 0)
        if x == 0 or z > 4: rows.append((x, yy, z, (dx, up, 0.8 + i * 0.12), L - (3 if z > 8 else 0), 3 if x == 0 else 2))
for x, yy, z, d, L, th in rows:
    cols = (NV, Y, Y) if (z // 4) % 2 else (ST, ST, Y)
    spike(q, (x, yy, z), d, L + 2, cols, th)
# long rump sprays
for k, (x, y, z, d) in enumerate([(3, 26, 16, (0.3, 0.4, 1)), (6, 22, 15, (0.9, 0.2, 1)), (7, 29, 14, (0.8, 0.8, 1))]):
    spike(q, (x, y, z), d, 18, (NV, ST, Y), 3)
for k in list(q.cells):
    if k[2] < -3 and k[1] < 46: del q.cells[k]
q.mirror_x()
q.save(W + "/parts/quills.json")
# crown
cr = Part("crown")
cr.box((-4, 38, -23), (3, 40, -19), Y)
cr.box((-3, 39, -24), (2, 43, -20), Y)
cr.box((-2, 38, -24), (1, 42, -24), ST)
cr.box((-1, 39, -25), (0, 41, -25), SK)
cr.set(-1, 41, -25, WH); cr.set(0, 40, -25, Y)
for x, h in ((-4, 44), (3, 44), (-2, 46), (1, 46)): cr.box((x, 41, -22), (x, h, -21), Y)
cr.save(W + "/parts/crown.json")
# medallions
md = Part("medallions")
for (cy, cz, r) in ((21, -3, 7.3), (23, 11, 5.0)):
    for y in range(int(cy - 7), int(cy + 8)):
        for z in range(int(cz - 7), int(cz + 8)):
            d = math.hypot(y - cy, z - cz)
            if d > r: continue
            c = WH if d > r - 1.6 else GR if d > r - 2.4 else NV if d > r - 3.4 else ST
            for x in (12, 13): md.set(x, y, z, c)
            if d <= r - 3.4: md.set(13, y, z, ST)
    bolt = [(0, 3), (1, 2), (0, 1), (-1, 0), (0, -1), (-1, -2), (0, -3), (1, 0), (0, 0)]
    for dy, dz in [(3,0),(2,0),(1,0),(1,1),(0,0),(0,1),(-1,0),(-2,0),(-3,-1),(2,-1),(0,-1)]:
        md.set(14, round(cy + dy), round(cz + dz), Y)
    for x in (13,): md.set(x, round(cy), round(cz) + 1, Y)
md.mirror_x()
# chest bolt
for dy, dz in [(5,0),(4,0),(3,1),(2,1),(1,0),(0,0),(0,-1),(-1,0),(-2,0),(-3,-1),(4,1),(2,0)]:
    for x in (-1, 0): md.set(x, 20 + dy, -12 - 0, Y) if False else None
for dy, dx in [(6,1),(5,1),(4,0),(3,0),(2,-1),(1,0),(0,0),(0,-1),(-1,-1),(-2,-1),(-3,-2),(5,0),(3,1),(1,1)]:
    md.set(dx, 15 + dy, -12, Y)
md.save(W + "/parts/medallions.json")
