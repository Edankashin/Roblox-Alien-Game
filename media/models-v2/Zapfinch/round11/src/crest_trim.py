import sys, math
sys.path.insert(0, "/Users/edankashin/Roblox-Alien-Game/tools/voxel")
from vox import Part
Y, G, C, CM, CD, CL = "F3D91F", "EFBB17", "18BFE0", "08ACD1", "107B93", "2BDCE9"
WH, WS = "F4F7FA", "D3DCE3"
HX, HY = 0, 25
OUT = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad/zap11/parts/"

crest = Part("crest", mover=False)

def big_outer_ok(ang, s, L):
    return s >= L * 0.5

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
            w = min(wmax, (L - s) * (0.4 if ang == 0 else 0.7) + 0.4, s * 0.6)
            w = math.floor(w * 2 + 0.5) / 2
            if abs(t) > w: continue
            px, py = HX + x, HY + y
            rim = abs(t) > w - rimw or s > L - rimw
            d = abs(px - cx) + abs(py - cy)
            if (not rim) and not big_outer_ok(ang, s, L):
                col = Y; zs = range(6, 10)
            elif rim:
                col = G if (big and (sg * t > w - 1 or s > L - 1)) else Y
                zs = range(6, 10)
            else:
                col = CL; zs = (6, 9)
                if big and d <= 2:
                    col = Y if d == 2 else CL
                    zs = range(6, 10) if d == 2 else (6, 9)
            for z in zs: crest.set(px, py, z, col)

for ang, L in [(0, 26), (30, 25), (-30, 25), (62, 22), (-62, 22), (95, 16), (-95, 16)]:
    feather(ang, L, 3.5 if ang == 0 else 5.5, True, 2 if abs(ang) <= 30 else 1)
for ang, L in [(125, 24), (-125, 24), (150, 18), (-150, 18)]:
    feather(ang, L, 3.5, False, 1, s0=6)

# hub plate
for x in range(-8, 8):
    for y in range(HY - 8, HY + 9):
        d = math.hypot(x + 0.5, y - HY)
        if d <= 6.5:
            col = CL if d < 1.3 else Y
            for z in (6, 7, 8, 9): crest.set(x, y, z, col)

# widen toward -z at y 24..40
for (x, y, z), c in list(crest.cells.items()):
    if z == 6 and 29 <= y <= 45:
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
for cx, cy in [(7, 36), (14, 23)]:
    medallion(cx, cy)
crest.cells = {k: v for k, v in crest.cells.items() if k[0] >= 0}
crest.mirror_x()
crest.save(OUT.replace("parts/", "parts_flat/") + "crest.json")

# ---- trim: yellow arch
trim = Part("trim", mover=False)
trim.box((0, 22, 4), (2, 42, 6), CL)
trim.box((3, 22, 4), (4, 42, 6), Y)
trim.box((4, 22, 4), (4, 42, 6), G)
trim.box((0, 22, 4), (4, 23, 6), Y)
trim.box((0, 41, 4), (4, 42, 6), Y)
for x, y in [(4, 42), (4, 41), (3, 42)]:
    for z in range(4, 7): trim.clear(x, y, z)
for y in range(25, 40):
    trim.set(0 if y % 4 < 2 else 1, y, 4, WH)
trim.cells = {k: v for k, v in trim.cells.items() if k[0] >= 0}
trim.mirror_x()
trim.save(OUT + "trim.json")
