import sys
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/tmp/claude-0/work/Zapfinch/parts/"
CL, C, CM, CD = "2BDCE9", "18BFE0", "08ACD1", "107B93"
Y, G = "F3D91F", "EFBB17"
WH, WS = "F4F7FA", "D3DCE3"
EG, PU, EW, LA = "3DBE4C", "15181F", "FFFFFF", "2A2F3F"

h = Part("head", mover=False)
X0, X1, Y0, Y1, Z0, Z1 = -5, 5, 27, 36, -11, -2
for x in range(X0, X1 + 1):
    for y in range(Y0, Y1 + 1):
        for z in range(Z0, Z1 + 1):
            if (x in (X0, X1)) + (y in (Y0, Y1)) + (z in (Z0, Z1)) >= 2: continue  # chamfer edges
            if y >= 36: col = CL if (x + z) % 4 else C
            elif y >= 33: col = C
            elif y >= 30: col = C if z < -5 else CM
            else: col = CM if (x + y) % 3 else CD
            if z >= -3 and y < 36: col = CM
            h.set(x, y, z, col)
# nostril bumps on the front face
h.set(-1, 33, -11, CD); h.set(1, 33, -11, CD)
# white cheek panels below the eye
for x in (X0, X1):
    for z in range(-9, -3):
        for y in (28, 29, 30): h.set(x, y, z, WH)
        h.set(x, 27, z, WS) if False else None
    for z in range(-9, -3): h.set(x, 28, z, WS) if z in (-9, -4) else None

def eye(x, xo):
    # sclera disc on the face, raised iris layer on top
    for y in range(31, 36):
        for z in range(-10, -3):
            if y in (31, 35) and z in (-10, -4): continue
            h.set(x, y, z, EW)
    # level lash line, curving up at the back (happy)
    for z in range(-9, -4): h.set(x, 35, z, LA)
    h.set(x, 36, -4, LA); h.set(x, 36, -3, LA); h.set(x, 35, -3, LA)
    # raised iris 4x4 rounded (forward-looking), pupil 2x2, shine
    for y in range(31, 35):
        for z in range(-9, -5):
            h.set(xo, y, z, EG)
    for y in (32, 33):
        for z in (-8, -7): h.set(xo, y, z, PU)
    h.set(xo, 34, -8, EW)  # shine
eye(X0, X0 - 1)
eye(X1, X1 + 1)
h.save(W + "head.json")

b = Part("beak", mover=False)
b.box((-1, 29, -15), (1, 30, -12), Y)      # upper bill
b.box((-1, 28, -15), (1, 28, -12), G)      # gold underside
b.box((0, 29, -16), (0, 30, -16), Y)
b.set(0, 28, -16, G)
b.box((0, 28, -17), (0, 29, -17), Y)       # hook tip dips down
b.set(0, 27, -17, G) if False else None
b.set(-1, 29, -12, PU); b.set(1, 29, -12, PU)  # mouth corners
b.save(W + "beak.json")
