import sys
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
Y="F3D91F"; G="EFBB17"; W="F4F7FA"; WS="D3DCE3"; C="18BFE0"; CL="2BDCE9"; CM="08ACD1"; CD="107B93"
p = Part("crest", mover=True, pivot=(0, 26, 3))

# ---- base platform on the back mount: cyan checker, yellow stepped rim
for x in range(-9, 10):
    for z in range(0, 10):
        for y in range(24, 28):
            col = C if (x//2 + z//2 + y) % 2 == 0 else CM
            if y == 24: col = CD if (x+z) % 3 == 0 else CM
            p.set(x, y, z, col)
for x in range(-9, 10):
    for z in range(0, 10):
        edge = abs(x) >= 8 or z >= 9 or z <= 0
        if edge:
            p.set(x, 27, z, Y if (x+z) % 4 else G)
# stair blocks of yellow at the front and back corners
for s in (-1, 1):
    for i, (dz, h) in enumerate([(0,3),(1,2),(2,1)]):
        p.box((s*5, 28, dz), (s*7 if s>0 else s*7, 27+h, dz), Y)
        p.box((s*5, 28, 9-dz), (s*7, 27+h, 9-dz), Y if i else G)
    p.box((s*3, 28, 1), (s*4, 29, 2), G)

# ---- two lateral plumes of layered feathers (flat fans facing front), leaning out, yellow diamond medallions
tops = [44, 47, 52, 49, 47, 50, 46, 42, 38]       # top y per x-column 0..8 (jagged feather tips), inner to outer
def plume(s):
    for xi, top in enumerate(tops):
        for y in range(28, top + 1):
            lean = (y - 28) // 5
            x = s * (3 + xi + lean)
            k = top - y
            zl = (y - 28) // 4
            for z in range(2 + zl, 7 + zl):
                col = C
                if z - zl >= 5: col = CM                       # back face shaded
                if k < 2: col = CL                        # light feather tips
                elif (y + xi) % 5 == 0: col = CM          # feather layer lines
                elif (y // 3 + xi // 2) % 2 == 0 and z - zl == 2: col = CL
                p.set(x, y, z, col)
    # yellow diamond medallion on the front face
    cy, cx = 37, 7
    for y in range(cy - 5, cy + 6):
        for xi in range(cx - 5, cx + 6):
            d = abs(y - cy) + abs(xi - cx)
            if d <= 5:
                x = s * (xi + (y - 28) // 5)
                if d >= 4: col = Y
                elif d == 3: col = C
                elif d == 2: col = G
                else: col = CD if d == 0 else CL
                p.set(x, y, 1 + (y - 28) // 4, col)
    # yellow bottom stripe
    for xi in range(0, 12):
        for y in (28, 29):
            for z in range(1, 8):
                p.set(s * (3 + xi), y, z, Y if (y+xi) % 3 else G)
plume(-1); plume(1)

# ---- central yellow/gold arch column, tallest thing (y 53)
for s in (-1, 1):
    for y in range(28, 52):
        w = 2 if y < 46 else 1
        for x in range(s*2, s*(2+w), s):
            for z in (2, 3, 4):
                p.set(x, y, z, G if (y % 4 == 0) else Y)
    # stepped tops
    p.box((s*2, 52, 3), (s*2, 53, 4), Y)
p.box((-2, 48, 2), (2, 50, 4), Y)
p.box((-2, 49, 2), (2, 49, 4), G)
p.box((-1, 51, 2), (1, 53, 4), Y)
p.box((0, 52, 2), (0, 53, 4), G)
# small yellow prongs on the rim of the arch
for x in (-3, 3):
    p.box((x, 50, 3), (x, 51, 3), Y)
for x in (-1, 1):
    p.set(x, 54, 3, Y)

# ---- round white puff in the middle (about 6x6x6, y 40..46, z 2..8)
p.ellipsoid((0, 43, 5), (3.6, 3.6, 3.6), W)
p.paint_where(lambda x, y, z: abs(x) <= 3 and 39 <= y <= 47 and 2 <= z <= 8 and p.cells[(x, y, z)] == W and ((y < 42 and (x + z) % 2 == 0) or (z > 6 and y < 44 and x % 2 == 0)), WS)
# cyan plug under the puff
p.box((-2, 37, 3), (2, 39, 7), CM)
p.box((-1, 39, 4), (1, 39, 6), CL)

# ---- yellow plank across the front, sloping up into the puff
for i in range(9):
    p.box((-1, 28 + i, -1 + i // 2), (1, 29 + i, 0 + i // 2), Y)
p.box((-1, 36, 3), (1, 37, 3), G)

# ---- antennae: yellow stalks up and slightly forward, cyan balls
p.box((-3, 35, -2), (3, 36, 1), Y)
p.box((-3, 35, -2), (3, 35, -2), G)
for s in (-1, 1):
    for i, y in enumerate(range(37, 49)):
        z = -1 if y < 43 else -2
        xx = s*(3 + (y-37)*2//3)
        p.set(xx, y, z, Y if y % 3 else G)
        p.set(xx, y, z + 1, Y)
        p.set(xx + s, y, z, Y)
        p.set(xx, y, z - 1 if z > -2 else z, Y)
    bx = s*(3 + 11*2//3 + 1)
    p.box((bx-1, 49, -2), (bx+1, 51, 0), C)
    p.box((bx-1, 51, -2), (bx+1, 51, 0), CL)
    p.box((bx-1, 49, -2), (bx+1, 49, 0), CM)
    p.set(bx, 51, -2, CL); p.set(bx - s, 50, -2, CM)

p.save("/tmp/claude-0/work/Zapfinch/parts/crest.json")
