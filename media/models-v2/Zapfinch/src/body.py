import sys, math
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
from vox import Part
W = "/tmp/claude-0/work/Zapfinch/parts/"
CL, C, CM, CD = "2BDCE9", "18BFE0", "08ACD1", "107B93"
Y, G, WH, WS = "F3D91F", "EFBB17", "F4F7FA", "D3DCE3"

def h(a, b, c, s=0):
    n = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ (s * 2654435761)
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0

CX, CY, CZ = 0, 14.7, 0
RX, RY, RZ = 7.5, 7.2, 10.5
b = Part("body", mover=False)
for x in range(-9, 10):
    for y in range(6, 26):
        for z in range(-12, 13):
            t = max(0.0, (y - CY) / RY)
            k = 1 - 0.1 * t * t                    # narrower at the top
            rx, rz = RX * k, RZ * k
            bump = (h(x // 2, y // 2, z // 2, 1) - 0.5) * 0.22
            d = (x / rx) ** 2 + ((y - CY) / RY) ** 2 + (z / rz) ** 2
            if d <= 1.0 + bump:
                b.set(x, y, z, C)
b.ellipsoid((0, 12.5, -3), (6.5, 5.5, 7.5), C)   # full round belly at the front-bottom
nb = [(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)]
def surface():
    return [k for k in b.cells if any((k[0]+d[0],k[1]+d[1],k[2]+d[2]) not in b.cells for d in nb)]
# side socket recesses (creature's +x side, image right)
for (y0, z0, s) in ((14, -3, 3), (12, 4, 2)):
    for y in range(y0, y0 + s):
        for z in range(z0, z0 + s):
            for x in range(-9, -4):
                b.clear(x, y, z)
    for y in range(y0, y0 + s):
        for z in range(z0, z0 + s):
            b.set(-5, y, z, CD)
# stepped colour texture
for (x, y, z) in surface():
    r = h(x // 2, y // 2, z // 2, 7)
    col = CL if r > 0.9 else (CM if r < 0.42 else C)
    if y >= 19: col = C if r > 0.3 else CM
    if y <= 9: col = CM if r > 0.3 else C
    b.set(x, y, z, col)
# front band: white, yellow edges, from the top front down and under
def bandw(y):
    return 1.5 + 2.2 * min(1.0, max(0.0, (19 - y) / 6.0))
for (x, y, z) in surface():
    if z < -1 or (y >= 17 and z < 3):
        if z >= -1 and y < 17: continue
        w = bandw(y) if y < 19 else 1.5
        # the band leans a little to the viewer's left going up (x shifts)
        xs = x + (0 if y < 14 else 0.0)
        ax = abs(xs)
        if ax <= w:
            col = WH if (ax > w - 0.01 or h(x, y, z, 3) > 0.12 or True) else WS
            if h(x // 2, y, z // 2, 5) > 0.9: col = WS
            b.set(x, y, z, col)
        elif ax <= w + (2.0 if xs > 0 else 1.4):
            b.set(x, y, z, Y)
# under-belly: the band continues under the chest
for (x, y, z) in surface():
    if y <= 9 and z < 0 and abs(x) <= 3: b.set(x, y, z, WH)
    elif y <= 9 and z < 0 and abs(x) <= 4.2: b.set(x, y, z, Y)
# raised white tab on the chest
b.box((-2, 12, -11), (-1, 17, -11), WH)

# yellow crescent low on the +x side
for (x, y, z) in surface():
    if y <= 12 and x <= -1:
        r = math.hypot(x + 1, z + 1)
        if 5.0 <= r <= 9.0 and y <= 10 - (r - 4.0) * 0.3 and (z > -2): b.set(x, y, z, Y if h(x, y, z, 9) > 0.15 else G)
# yellow top patches either side of the band
for (x, y, z) in surface():
    if y >= 18 and z < 5 and 2.6 < abs(x) < 5 and abs(z + 1) < 4:
        if True: b.set(x, y, z, Y if h(x // 2, z // 2, y, 6) > 0.2 else G)
# socket block on top with a hole
b.box((-2, 20, -1), (2, 22, 3), C)
b.box((-2, 22, -1), (2, 22, 3), CL)
b.box((0, 22, 1), (0, 22, 1), CD)
b.save(W + "body.json")
