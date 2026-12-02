import sys, math
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
C="18BFE0";CL="2BDCE9";CM="08ACD1";CD="107B93";Y="F3D91F";G="EFBB17";W="F4F7FA"
p = Part("tail", mover=True, pivot=(0,20,4))
BASE_Y = 18.0
# shells: (z at base, z at tip, length scale, angles, half-width, body colours, thickness)
SHELLS = [  # (z base, z tip, length scale, angles, half width, colours, thickness, sideways bow back)
    (1.0, -2.0, 0.80, range(-60, 61, 30), 3.4, (CL, C), 3, 2.0),   # front shell, leans forward over the shoulders
    (3.0, 8.0, 0.92, range(-70, 71, 20), 3.6, (C, CM), 3, 5.0),    # middle shell
    (4.0, 12.0, 1.00, range(-80, 81, 16), 3.8, (CM, C), 3, 4.0),   # back shell, curls back behind the rump
]
WHITE_DISCS = {(1, 0), (2, 2), (2, 7)}  # (shell, feather index) with a white ring
def feather(si, fi, ang, sh):
    z0, z1, ls, _, wmax, cols, th, bow = sh
    a = math.radians(ang)
    c = math.cos(a)
    dx, dy = math.sin(a)*19.0*ls, 34.0*(abs(c)**0.6)*ls
    L = math.hypot(dx, dy); ux, uy = dx/L, dy/L; px, py = -uy, ux
    n = int(L*1.3)+1
    mt = 0.80
    mc = (dx*mt, BASE_Y+dy*mt)
    mz = z0+(z1-z0)*mt
    for i in range(n+1):
        t = i/n
        w = wmax*min(1.0, 0.3+t*2.4)*(1.0 if t < 0.82 else max(0.0, (1-t)/0.18)**0.6)
        cx, cy, cz = dx*t, BASE_Y+dy*t, z0+(z1-z0)*(t**1.3)+bow*abs(math.sin(a))*t
        s = -w
        while s <= w+1e-6:
            x = round(cx+px*s); y = round(cy+py*s)
            base = cols[int(t*7) % 2]
            col = base
            if t > 0.93 and abs(s) < w+1: col = Y
            elif abs(s) >= w-0.5 and t > 0.55: col = Y if int(t*20) % 2 == 0 else CL
            d = math.hypot(x-mc[0], y-mc[1])
            if w >= 2.5 and d <= 3.6:
                if (si, fi) in WHITE_DISCS:
                    col = Y if d <= 1.0 else CM if d <= 1.8 else W if d <= 2.7 else CL
                else:
                    col = Y if d <= 1.2 else CM if d <= 2.2 else CL if d <= 3.0 else C
            for z in range(round(cz), round(cz)+th):
                p.set(x, y, z, col)
            s += 0.5
for si, sh in enumerate(SHELLS):
    for fi, ang in enumerate(sh[3]):
        feather(si, fi, ang, sh)
# rump hub joining shells to the body
p.ellipsoid((0,19,4),(6,3,2),CD)
p.ellipsoid((0,19,3),(3,2,1),G)
p.save("/tmp/claude-0/work/Zapfinch/parts/tail.json")
print(len(p.cells))
