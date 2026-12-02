import sys
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/tmp/claude-0/work/Zapfinch/parts/"
CL, C, CM, CD = "2BDCE9", "18BFE0", "08ACD1", "107B93"
Y, G = "F3D91F", "EFBB17"
WH, WS = "F4F7FA", "D3DCE3"
EG, PU, EW, LA = "3DBE4C", "15181F", "FFFFFF", "2A2F3F"

# ---------------- head shell: x -5..4, y 27..37, z -11..-2
h = Part("head", mover=False)
X0, X1, Y0, Y1, Z0, Z1 = -5, 4, 27, 34, -12, -2
def inside(x, y, z):
    e = (x in (X0, X1)) + (y in (Y0, Y1)) + (z in (Z0, Z1))
    if e >= 2: return False
    if y == Y1 and (x in (X0, X1) or z == Z0): return False
    return True
for x in range(X0, X1 + 1):
    for y in range(Y0, Y1 + 1):
        for z in range(Z0, Z1 + 1):
            if not inside(x, y, z): continue
            if y == Y1: col = CL if (x + z) % 5 else C
            elif y >= 35: col = C if (x + z) % 4 else CL
            elif y >= 31: col = C if (x + y + z) % 3 else CM
            elif y >= 29: col = CM if (x + z) % 3 else C
            else: col = CM if (x + y) % 3 else CD
            if z >= -4 and y < Y1: col = CM if (x + y) % 2 else C
            h.set(x, y, z, col)
# stepped top plate (lighter)
for x in range(-3, 3):
    for z in range(-9, -3): h.set(x, Y1 + 1, z, CL if (x + z) % 3 else C)
# raised cube bumps on the side (cube texture)
for x in (X0 - 1, X1 + 1):
    for (y, z) in [(34, -3), (33, -6), (30, -2), (27, -9), (27, -5), (33, -2), (34, -11)]:
        sx = X0 if x < 0 else X1
        if (sx, y, z) in h.cells: h.set(x, y, z, CM if (y + z) % 2 else CL)
# nostril bumps on the front face
h.set(-1, 32, Z0, CD); h.set(0, 32, Z0, CD); h.set(-2, 30, Z0, CM); h.set(1, 30, Z0, CM)
# white eye patch (octagon) on each side; the eye piece sits in it
def patch(x):
    for y in range(28, 35):
        for z in range(-11, -2):
            dz, dy = abs(z + 7), abs(y - 31)
            if dz + dy > 5 or not inside(x, y, z): continue
            h.set(x, y, z, WS if dz + dy > 4 and y < 31 else WH)
for x in (X0, X1): patch(x)
# cheek panel
for x in (X0, X1):
    for z in range(-9, -4): h.set(x, 27, z, WH)
h.save(W + "head.json")

# ---------------- eyes: FLAT on the head side (one layer at x=-6 / x=5): iris, pupil, shine, thick lash
e = Part("eyes", mover=False)
def build(f):
    for z in range(-10, -3):
        for y in range(28, 35):
            dz, dy = abs(z + 7), abs(y - 31)
            m, s = max(dz, dy), dz + dy
            if s > 4: continue
            if m == 3 or s == 4: e.set(f, y, z, PU)          # thin black outline
            elif m <= 2: e.set(f, y, z, EG)                   # large green iris
    for z in (-8, -7, -6):
        for y in (30, 31): e.set(f, y, z, PU)                 # pupil
    e.set(f, 32, -8, EW); e.set(f, 33, -9, EW) if False else None
    # thick lash along the top, flicking up at the back
    for z in range(-11, -3): e.set(f, 34, z, LA)
    for z in range(-10, -4): e.set(f, 33, z, LA) if abs(z + 7) >= 2 else None
    for z, y in [(-3, 34), (-2, 35), (-3, 35), (-1, 36)]: e.set(f, y, z, LA)
build(-6)
build(5)
e.save(W + "eyes.json")

# ---------------- beak: x -2..1, y 28..31, z -16..-12 (points to -z); short wedge, gold lip, hooked tip
b = Part("beak", mover=False)
L = 5
for z in range(-11 - L, -11):
    t = z + 11 + L                       # 0 tip .. 4 base
    xr = range(-1, 1) if t < 1 else range(-2, 2)
    top = (30, 30, 31, 31, 31)[t]
    for x in xr:
        for y in range(29, top + 1):
            b.set(x, y, z, Y)
        if (x + z) % 3 == 0: b.set(x, 29, z, G)
for x in (-2, 1):
    for z in range(-15, -11):
        if (x, 30, z) in b.cells: b.set(x, 30, z, G)
b.set(-1, 31, -13, G); b.set(0, 31, -13, G)
for z in (-16, -15):
    b.set(-1, 28, z, Y); b.set(0, 28, z, Y)
b.set(-1, 28, -16, G); b.set(0, 28, -16, G)
b.save(W + "beak.json")
