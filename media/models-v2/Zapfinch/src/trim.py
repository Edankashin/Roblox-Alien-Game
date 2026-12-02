import sys
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
W, WS = "F4F7FA", "D3DCE3"
Y, G = "F3D91F", "EFBB17"
C, CL, CM = "18BFE0", "2BDCE9", "08ACD1"
p = Part("trim", mover=False)

# --- white open-frame panel (right side, mirrored): x 5..6, z -1..4, y 21..40
for y in range(26, 40):
    for z in range(-1, 5):
        edge = z in (-1, 4) or y in (26, 39)
        # corners clipped like the component's stepped frame
        if (y in (26, 39)) and z in (-1, 4): continue
        inner = 1 <= z <= 2 and 28 <= y <= 37
        bar = y in (32, 33)
        for x in (5, 6):
            if inner and not bar:
                col = CM if x == 5 else C
                if y in (28, 37): col = CL if x == 6 else C
            else:
                col = WS if (y < 28 or y > 37 and x == 5) or x == 5 else W
                if bar and x == 6: col = W
            p.set(x, y, z, col)
# gold top and bottom caps on the panel
for z in range(0, 4):
    p.set(6, 39, z, G); p.set(5, 39, z, G); p.set(6, 26, z, G); p.set(5, 26, z, G)

# --- gold arch plate on the outside: vertical bar at z -2..-1 curving back over the top
for y in range(25, 36):
    for z in (-2, -1):
        p.set(6, y, z, Y); p.set(7, y, z, Y if y % 6 else G)
arc = [(36, -2), (36, -1), (37, -1), (37, 0), (38, 0), (38, 1), (39, 1), (39, 2), (40, 2), (40, 3)]
for y, z in arc:
    p.set(6, y, z, Y); p.set(7, y, z, G)
# small gold foot block
for y in range(23, 26):
    for z in (-3, -2, -1):
        p.set(6, y, z, G); p.set(7, y, z, G)

# --- ring medallions (6x6, x 7..8 pair thick, z 3..8), centres y 18 and 26
def medallion(cy, z0):
    for dy in range(6):
        for dz in range(6):
            ay, az = abs(dy - 2.5), abs(dz - 2.5)
            if ay + az > 4: continue
            r = max(ay, az)
            col = W if r > 2 else (C if r > 1 else Y)
            if r > 2 and ay + az > 3.5: col = WS
            for x in (6, 7):
                p.set(x, cy - 3 + dy, z0 + dz, col if x == 7 else (W if col == WS else col))
medallion(20, 4)
medallion(27, 4)
# yellow connector between the two medallions
for y in range(22, 25):
    p.set(6, y, 6, G); p.set(7, y, 6, G)

# --- diamond plate on the back, xy plane, centre (0, 33), z 7..8
cx, cy = 0, 32
for dx in range(-5, 6):
    for dy in range(-5, 6):
        d = abs(dx) + abs(dy)
        if d > 5: continue
        col = G if d == 5 else (Y if d == 4 else (C if d in (2, 3) else Y))
        if d in (2, 3) and (dx + dy) % 7 == 0: col = CL
        for z in (7, 8):
            p.set(cx + dx, cy + dy, z, col if z == 8 else (G if d >= 4 else col))

p.mirror_x(about=0)
p.save("parts/trim.json")
