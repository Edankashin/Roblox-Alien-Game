import sys, math
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
C="18BFE0";CL="2BDCE9";CM="08ACD1";CD="107B93";Y="F3D91F";G="EFBB17"
p = Part("tail", mover=True, pivot=(0,18,10))
def norm(v):
    l = math.sqrt(sum(a*a for a in v)); return tuple(a/l for a in v)
def cross(a,b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def feather(root, d, L, W, spot=0.55, wref=(1,0,0), spotr=3.6, tipY=False):
    L *= 0.84; W *= 0.88
    d = norm(d)
    dot = sum(a*b for a,b in zip(wref,d))
    w = norm(tuple(wref[i]-dot*d[i] for i in range(3)))
    t = cross(d, w)
    cells = set()
    n = int(L*4)
    for i in range(n+1):
        u = i/n
        hw = W*min(1.0, 0.45+u*2.0)*(1.0 if u < 0.6 else max(0.0, (1-u)/0.4)**0.8)
        v = -hw
        while v <= hw+1e-6:
            for s in (-1.0,-0.5,0.0,0.5,1.0):
                P = tuple(root[k]+d[k]*u*L+w[k]*v+t[k]*s for k in range(3))
                cells.add(tuple(round(c) for c in P))
            v += 0.35
    for c in cells:
        q = tuple(c[k]-root[k] for k in range(3))
        U = sum(q[k]*d[k] for k in range(3)); V = sum(q[k]*w[k] for k in range(3)); S = sum(q[k]*t[k] for k in range(3))
        band = int(U/2.5) % 2 == 0
        col = C if band else CM
        if S > 0.3: col = CL if band else C
        cy = root[1]+d[1]*spot*L; cz = root[2]+d[2]*spot*L
        dist = math.hypot(c[1]-cy, c[2]-cz)
        if spotr and dist <= 3.3:
            col = Y if dist <= 1.3 else CL if dist <= 2.3 else Y if dist <= 3.3 else col
        if tipY and U > L*0.86: col = Y
        p.set(*c, col)
R = (0,18,10)
# side-facing plates (normal along x) so the ring spots read as clean circles from the side; fanned in pitch and slightly in x
feather((4,19,11), (0.3, 0.8, 0.55), 17, 4.2, spot=0.55, wref=(0,-0.55,0.8), spotr=3.4)     # upper plate (near side)
feather((0,17,11), (0.0, 0.05, 1.0), 21, 4.2, spot=0.55, wref=(0,1,0), spotr=3.4, tipY=True)  # long plate straight back, yellow tip
feather((-4,16,11), (-0.3, -0.55, 0.78), 17, 4.2, spot=0.55, wref=(0,0.8,-0.55), spotr=3.4)  # lower plate (far side)
# yellow base block where they join: stacked stepped blocks
p.box((-3,14,8),(3,17,11), Y)
p.box((-2,18,8),(2,19,10), Y)
p.box((-3,18,9),(-3,18,11), G)
p.box((2,13,9),(4,15,11), Y)
p.box((-2,13,9),(1,13,11), G)
p.box((-1,16,8),(0,16,8), CM)
p.box((-4,15,10),(-4,16,11), G)
p.save("/tmp/claude-0/work/Zapfinch/parts/tail.json")
print(len(p.cells))
