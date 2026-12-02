"""Zapfinch wings (round 6): a 3D fan of layered feathers sweeping back (+z) and down from a root medallion on the back."""
import sys, math
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
W_ = "/tmp/claude-0/work/Zapfinch"
CL, C, CM, CD, Y, G, W = "2BDCE9", "18BFE0", "08ACD1", "107B93", "F3D91F", "EFBB17", "F4F7FA"
RZ, RY = 4, 25
# (angle deg in z-y plane: 0 = back, +up), length, half width, x base (inner face, grows outward = more negative), yellow body?
FEATH = [(28, 11, 2.6, -9, False), (8, 16, 3.0, -10, False), (-16, 15, 3.0, -11, False), (-42, 12, 2.8, -12, True), (-68, 10, 2.5, -13, True)]
p = Part("wingL", mover=True, pivot=(-7, 24, 4))
for fi, (ang, L, hw, xb, yel) in enumerate(FEATH):
    a = math.radians(ang); dz, dy = math.cos(a), math.sin(a)
    for t10 in range(0, int(L * 10) + 1):
        t = t10 / 10.0
        cz, cy = RZ + t * dz, RY + t * dy
        f = t / L
        w = hw * (math.sin(math.pi * (0.12 + 0.88 * f) ** 0.9) ** 0.55 if f < 0.85 else (1 - f) / 0.15 * hw * 0.55 + 0.4)
        if f < 0.12: w = max(w, 2.2)
        for s10 in range(int(-w * 10), int(w * 10) + 1, 5):
            s = s10 / 10.0
            z = round(cz - s * dy); y = round(cy + s * dz)
            e = abs(s) / max(w, 0.1)               # 0 centre, 1 edge
            serr = (e > 0.75 and int(t) % 3 == 0 and f > 0.5)
            for lay in range(3):
                if lay > 0 and (e > 1 - 0.18 * lay or f < 0.1 * lay): continue
                if serr and lay == 0: continue
                x0 = xb - 2 * lay
                row = int(t // 2.5) % 2
                if lay == 0: col = CM
                elif lay == 1: col = C if row else CL if not yel else Y
                else:
                    col = Y if (e > 0.62 or f > 0.93) else (Y if yel else (C if row else CL))
                    if yel and 0.3 < f < 0.6 and e < 0.4: col = C        # cyan window in yellow feather
                    if not yel and f < 0.15: col = G
                if lay == 1 and yel: col = Y if e < 0.7 else G
                for k in range(2):
                    p.set(x0 - k, y, z, col)
    # eye-spot on the long feathers
    if fi in (1, 2):
        ct = L * 0.55; ez, ey = round(RZ + ct * dz), round(RY + ct * dy)
        top = min(k[0] for k in p.cells if k[1] == ey and k[2] == ez)
        for a_ in range(-2, 3):
            for b_ in range(-2, 3):
                d = max(abs(a_), abs(b_))
                if abs(a_) + abs(b_) > 3: continue
                p.set(top - 1, ey + b_, ez + a_, Y if d == 2 else (CL if d == 1 else Y))
# root medallion on the back, in the z-y plane facing outward (-x): white octagon ring, cyan band, yellow centre
top = min(k[0] for k in p.cells)
for dx in range(6):
    for dy in range(6):
        z, y = RZ - 3 + dx, RY - 3 + dy
        ex = min(dx, 5 - dx); ey = min(dy, 5 - dy)
        if ex + ey < 1: continue
        c = W if min(ex, ey) == 0 else (C if min(ex, ey) == 1 else Y)
        for x in range(-9, -15, -1): p.set(x, y, z, c)
        p.set(-15, y, z, c)
p.save(W_ + "/parts/wingL.json")
l = Part.load(W_ + "/parts/wingL.json")
r = Part("wingR", mover=True, pivot=(7, 24, 4))
for (x, y, z), c in l.cells.items(): r.cells[(-1 - x, y, z)] = c
r.save(W_ + "/parts/wingR.json")
