import sys
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/tmp/claude-0/work/Zapfinch/parts/"
CL, C, CM, CD = "2BDCE9", "18BFE0", "08ACD1", "107B93"
Y, G, WH, WS = "F3D91F", "EFBB17", "F4F7FA", "D3DCE3"

# ---------- body (round 2): 17 wide, y 9..28, 19 deep, chest to z -11, side lobes down to y 7
b = Part("body", mover=False)
b.ellipsoid((0, 19, 0.5), (8.5, 10, 11.5), C)
b.ellipsoid((0, 16, 6.5), (6.5, 6.2, 5.6), C)          # rounded rump z 9..12
b.ellipsoid((0, 18, -3), (6.5, 6.2, 8.2), C)           # chest bulge to z -11
for sx in (-1, 1):
    b.ellipsoid((sx * 5.5, 10, 1.5), (3.2, 3.2, 7), C)  # lower flank lobes to y ~7
nb = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
surf = [k for k in b.cells if any((k[0]+d[0],k[1]+d[1],k[2]+d[2]) not in b.cells for d in nb)]
for (x, y, z) in surf:
    col = C
    r = y // 2
    xo = x + (2 if r % 2 else 0)
    if y % 2 == 0 and xo % 4 in (0, 1): col = CM
    elif y % 2 == 1 and xo % 4 in (2, 3): col = CL
    if y >= 27: col = CL
    if z < -4:                                          # front
        hw = max(0.0, 3.5 - ((y - 19) / 8.0) ** 2 * 2.8)
        if 12 <= y <= 26:
            if abs(x) <= hw: col = WH
            elif abs(x) <= hw + 1: col = Y              # ONE cell of yellow
        yc = 9 + x * x / 12.0
        if abs(x) <= 6 and 0 <= y - yc <= 1.6 and z < -1: col = G
    if z > 3 and 18 <= y <= 25 and 2 <= abs(x) <= 6:    # white shoulder patches on the back
        col = WH
    if abs(x) >= 6 and 8 <= y <= 13 and -5 <= z <= 8:   # check patches, lower flanks
        col = Y if ((x // 2) + (y // 2) + (z // 2)) % 2 == 0 else WH
    b.set(x, y, z, col)
b.save(W + "body.json")

# ---------- legs (round 2): shanks at x +-4, y 0..9
l = Part("legs", mover=False)
for sx in (-4, 4):
    l.box((sx-1, 4, -1), (sx+1, 9, 1), Y)          # shank
    l.box((sx-1, 2, -1), (sx+1, 3, 1), C)          # cyan ankle band
    l.box((sx-1, 6, -2), (sx+1, 7, -2), G)         # gold knee front
    l.box((sx-2, 0, -2), (sx+2, 1, 2), Y)          # foot pad
    l.box((sx-2, 0, 2), (sx+2, 0, 2), C)
    for tx, tz in ((0, -6), (-4, -5), (4, -5)):    # three wide toes
        l.line((sx + tx // 4, 0, -2), (sx + tx, 0, tz), Y)
        l.line((sx + tx // 4, 1, -2), (sx + tx, 1, tz), Y)
        for k in (0, 1):                           # cyan tips, 2 cells long
            l.set(sx + tx, k, tz, C); l.set(sx + tx, k, tz + 1, C)
    l.box((sx-1, 0, 2), (sx+1, 1, 3), G)           # heel toe
l.save(W + "legs.json")
