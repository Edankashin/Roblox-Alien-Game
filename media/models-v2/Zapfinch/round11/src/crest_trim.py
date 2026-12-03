import sys, math
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
Y, G, C, CM, CD, CL = "F3D91F", "EFBB17", "18BFE0", "08ACD1", "107B93", "2BDCE9"
WH, WS = "F4F7FA", "D3DCE3"
HX, HY = 0, 20
OUT = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11/parts/"

crest = Part("crest", mover=False)
CD_, CM_ = CD, CM

def feather(ang, L, wmax, ring):
    a = math.radians(ang)
    dx, dy = math.sin(a), math.cos(a)
    nx, ny = dy, -dx
    s0 = 7
    cells = {}
    R = int(L + 6)
    sc = L * 0.6
    cx, cy = HX + sc * dx, HY + sc * dy
    for x in range(-R, R + 1):
        for y in range(-R, R + 1):
            s = x * dx + y * dy
            t = x * nx + y * ny
            if s < s0 or s > L: continue
            w = min(wmax, (L - s) * 0.6 + 0.4, s * 0.3)
            w = math.floor(w * 2 + 0.5) / 2
            if abs(t) > w: continue
            px, py = HX + x, HY + y
            rim = abs(t) > w - 0.9 or s > L - 1.2
            d = abs(px - cx) + abs(py - cy)
            spine = abs(t) < 0.6 and s < 14 and int(s) % 2 == 0
            if rim or spine:
                col = G if ((px + py) // 4) % 3 == 0 else Y
                zs = range(6, 10)
            else:
                col = CM if abs(t) > w - 2.0 else (CL if (int(s) // 3) % 2 and abs(t) < 1 else C)
                zs = (6, 9)
            if ring and d <= 3.6:
                if d >= 2.4: col = Y; zs = range(6, 10)
                elif d >= 1.5: col = CL; zs = (6, 9)
                else: col = CD_; zs = (6, 9)
            for z in zs: crest.set(px, py, z, col)
            cells[(px, py)] = col

angs = [0, 24, 48, 72, 96, 120, 144]
Ls = {0: 26, 24: 24, 48: 22, 72: 20.5, 96: 19.5, 120: 19, 144: 18}
for ang in angs:
    for sg in ((1, -1) if ang else (1,)):
        feather(sg * ang, Ls[ang], 4.6, ang in (0, 24, 72, 120))

# struts
for r in (11,):
    for k in range(0, 181, 2):
        a = math.radians(k)
        x = round(HX + r * math.cos(a)); y = round(HY + r * math.sin(a))
        for dx in range(1):
            for dy in range(1):
                for z in (6, 7):
                    crest.set(x + dx, y + dy, z, Y)
for ang in (12, 60, -12, -60):
    a = math.radians(ang)
    crest.line((HX + 5 * math.sin(a), HY + 5 * math.cos(a), 7), (HX + 14 * math.sin(a), HY + 14 * math.cos(a), 7), Y, 2)
crest.box((-3, 17, 6), (2, 23, 7), Y)
crest.box((-1, 19, 6), (0, 21, 7), CL)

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
for cx, cy in [(13, 30), (12, 14)]:
    medallion(cx, cy)
crest.cells = {k: v for k, v in crest.cells.items() if k[0] >= 0}
crest.mirror_x()
crest.save(OUT.replace("parts/", "parts_flat/") + "crest.json")

# ---- trim
trim = Part("trim", mover=False)
trim.box((0, 22, 2), (3, 46, 6), C)
trim.box((3, 22, 2), (3, 46, 6), Y)
trim.box((0, 22, 2), (3, 22, 6), Y)
trim.box((0, 46, 2), (3, 46, 6), Y)
for cy in (28, 39):
    for x in range(0, 4):
        for y in range(cy - 5, cy + 6):
            d = abs(x + 0.5) + abs(y - cy)
            if 3 <= d <= 4: trim.set(x, y, 2, Y)
            elif d < 3: trim.set(x, y, 2, CL)
for y in range(24, 45):
    xx = 0 if y % 4 < 2 else 1
    if abs(y - 28) > 5 and abs(y - 39) > 5 or True:
        trim.set(xx, y, 2, WH if y % 2 == 0 else WS)
# finial
trim.box((0, 47, 3), (2, 48, 5), Y)
trim.box((0, 49, 3), (1, 50, 5), C)
trim.box((0, 51, 3), (0, 52, 4), Y)
trim.cells = {k: v for k, v in trim.cells.items() if k[0] >= 0}
trim.mirror_x()
trim.save(OUT + "trim.json")
