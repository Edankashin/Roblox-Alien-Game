import sys, math
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
C, CL, CM, CD = "18BFE0", "2BDCE9", "08ACD1", "107B93"
Y, G, W = "F3D91F", "EFBB17", "F4F7FA"

# Folded wing on the bird's left flank: x -14..-8, y 13..24, z -3..7; feathers point back (+z) and down.
p = Part("wingL", mover=True, pivot=(-8, 22, 2))
A = (-2.0, 23.5); B = (6.5, 13.5)           # root (front-top) to tip (back-bottom), in (z, y)
ax = (B[0] - A[0], B[1] - A[1]); L = math.hypot(*ax); ux, uy = ax[0] / L, ax[1] / L
for z in range(-3, 8):
    for y in range(13, 25):
        dz, dy = z - A[0], y - A[1]
        u = dz * ux + dy * uy; v = -dz * uy + dy * ux   # v>0: lower-front side... leading edge is v<0 (upper-back)
        if u < -0.5 or u > L + 0.5: continue
        t = u / L
        half = 1.5 + 3.6 * math.sin(math.pi * min(1, max(0, t * 0.9 + 0.05))) ** 0.8
        if t > 0.8: half = 1.4 + (1 - t) * 8
        if abs(v) > half: continue
        edge = v < -half + 1.9                      # leading (upper/back) edge
        rim = half - abs(v)
        if v > half - 1.3 and int(u + 0.5) % 3 == 0: continue   # serrated feather tips
        thick = 6 if rim > 2.2 else (4 if rim > 1.2 else 2)
        # shingled feather rows along the axis, each row stepped a cell further out
        row = int(u // 2.6)
        for k in range(thick):
            x = -8 - k
            if k == thick - 1:   # outer face
                col = Y if edge and u > 1 else (CL if row % 2 == 0 else C)
                if (u % 2.6) > 2.0 and u > 2: col = CM          # row shadow line
            else:
                col = CM if k == 0 else (C if row % 2 else CL)
                if k >= thick - 2 and k > 0: col = C if row % 2 else CM
            p.set(x, y, z, col)
# outer face x
OUT = min(k[0] for k in p.cells)
def disc(cz, cy, r, ring, mid, cen, x):
    for dz in range(-r, r + 1):
        for dy in range(-r, r + 1):
            d = max(abs(dz), abs(dy))
            if d == r and abs(dz) + abs(dy) == 2 * r: continue
            p.set(x, cy + dy, cz + dz, cen if d == 0 else (mid if d < r else ring))
# ring medallion (yellow ring, cyan_light, cyan centre) on the lower wing
face = lambda z, y: min(k[0] for k in p.cells if k[1] == y and k[2] == z)
disc(4, 17, 2, Y, CL, C, face(4, 17) - 1)
# small white root disc 3x3 near the pivot
disc(-1, 21, 1, W, W, CM, face(-1, 21) - 1)
p.save("/tmp/claude-0/work/Zapfinch/parts/wingL.json")
r = Part.load("/tmp/claude-0/work/Zapfinch/parts/wingL.json")
r.name = "wingR"; r.pivot = (8, 22, 2); r.cells = {}
l = Part.load("/tmp/claude-0/work/Zapfinch/parts/wingL.json")
for (x, y, z), c in l.cells.items(): r.cells[(-1 - x, y, z)] = c
r.save("/tmp/claude-0/work/Zapfinch/parts/wingR.json")
