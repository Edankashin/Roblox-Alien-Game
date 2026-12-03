import sys, math
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
Y, G, C, CM, CD, CL = "F3D91F", "EFBB17", "18BFE0", "08ACD1", "107B93", "2BDCE9"
WH, WS = "F4F7FA", "D3DCE3"
HX, HY = 0, 20
OUT = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11/parts/"

crest = Part("crest", mover=False)

def feather(ang, L, wmax, big, rimw, s0=7):
    a = math.radians(ang)
    dx, dy = math.sin(a), math.cos(a)
    nx, ny = dy, -dx
    sg = 1 if ang >= 0 else -1
    sc = L * 0.55
    cx, cy = HX + sc * dx, HY + sc * dy
    R = int(L + 6)
    for x in range(-R, R + 1):
        for y in range(-R, R + 1):
            s = x * dx + y * dy
            t = x * nx + y * ny
            if s < s0 or s > L: continue
            w = min(wmax, (L - s) * 0.7 + 0.4, s * 0.6)
            w = math.floor(w * 2 + 0.5) / 2
            if abs(t) > w: continue
            px, py = HX + x, HY + y
            rim = abs(t) > w - rimw or s > L - rimw
            d = abs(px - cx) + abs(py - cy)
            if rim:
                col = G if (big and (sg * t > w - 1 or s > L - 1)) else Y
                zs = range(6, 10)
            else:
                col = C; zs = (6, 9)
                if big and d <= 2:
                    col = Y if d == 2 else CM
                    zs = range(6, 10) if d == 2 else (6, 9)
            for z in zs: crest.set(px, py, z, col)

for ang, L in [(0, 24), (30, 24), (-30, 24), (62, 22), (-62, 22), (95, 20), (-95, 20)]:
    feather(ang, L, 5.5, True, 2)
for ang, L in [(125, 21), (-125, 21), (150, 14), (-150, 14)]:
    feather(ang, L, 3.5, False, 1, s0=6)

# hub plate
for x in range(-6, 6):
    for y in range(14, 27):
        d = math.hypot(x + 0.5, y - 20)
        if d <= 4.5:
            col = CM if d < 1.3 else (G if d > 3.6 and y < 20 else Y)
            for z in (6, 7, 8, 9): crest.set(x, y, z, col)

# widen toward -z at y 24..40
for (x, y, z), c in list(crest.cells.items()):
    if z == 6 and 24 <= y <= 40:
        for zz in (4, 5):
            if c in (C, CM, CL) and (x + y) % 3 == 0: crest.set(x, y, zz, c)

def medallion(cx, cy):
    for x in range(cx - 3, cx + 5):
        for y in range(cy - 3, cy + 5):
            d = math.hypot(x - cx - 0.5, y - cy - 0.5)
            if d > 2.8: continue
            col = CL if d < 1.0 else (WH if d < 1.7 else Y)
            if d >= 1.0 and d < 1.7 and not (abs(x - cx - 0.5) < 1 or abs(y - cy - 0.5) < 1): col = Y
            for z in range(4, 8): crest.set(x, y, z, col)
    for x in (cx, cx + 1):
        for y in (cy, cy + 1):
            for z in (4, 5, 6, 7): crest.set(x, y, z, C)
for cx, cy in [(7, 31), (14, 18)]:
    medallion(cx, cy)
crest.cells = {k: v for k, v in crest.cells.items() if k[0] >= 0}
crest.mirror_x()
crest.save(OUT.replace("parts/", "parts_flat/") + "crest.json")

# ---- trim
trim = Part("trim", mover=False)
trim.box((0, 22, 3), (3, 40, 6), C)
trim.box((3, 22, 3), (3, 40, 6), C)
for y in range(22, 41):
    trim.set(3, y, 3, Y)          # 1-cell yellow edge line on the -z face edge
trim.box((0, 22, 3), (3, 22, 6), Y)
trim.box((0, 40, 3), (3, 40, 6), Y)
trim.box((3, 22, 6), (3, 40, 6), Y)
for cy in (27, 35):
    for x in range(0, 4):
        for y in range(cy - 5, cy + 6):
            d = abs(x + 0.5) + abs(y - cy)
            if 3 <= d <= 4: trim.set(x, y, 3, Y)
            elif d < 3: trim.set(x, y, 3, CL)
for y in range(24, 39):
    trim.set(0 if y % 4 < 2 else 1, y, 3, WH if y % 2 == 0 else WS)
trim.box((0, 41, 3), (2, 42, 6), C)
trim.box((0, 43, 4), (1, 43, 5), C)
trim.set(0, 44, 4, Y)
trim.cells = {k: v for k, v in trim.cells.items() if k[0] >= 0}
trim.mirror_x()
trim.save(OUT + "trim.json")
