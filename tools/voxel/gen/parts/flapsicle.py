"""Flapsicle built part by part as cubes (body, ears, wings, feet, eyes). Run: python3 -I tools/voxel/gen/parts/flapsicle.py media/models-v2/Flapsicle/parts1
Grid occ[x,y,z] z up, front faces -y, image-right = +x. 1 cube = 9.5 board px."""
import sys, os, json
sys.path.insert(0, "tools/voxel/gen")
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt
from zap_cubes import mesh
from cube_sheet import sheet

NX, NY, NZ = 149, 61, 100
K = 9.5
MX = 148   # mirror: x -> MX - x
PAL = [(140, 58, 194),   # 0 body purple
       (160, 72, 220),   # 1 rim purple (lit)
       (118, 44, 166),   # 2 foot / dark purple
       (73, 30, 120),    # 3 deep rim
       (228, 158, 255),  # 4 lilac
       (240, 180, 255),  # 5 lilac light
       (220, 146, 254),  # 6 lilac deep
       (150, 244, 255),  # 7 cyan light
       (130, 240, 255),  # 8 cyan
       (80, 226, 255),   # 9 cyan wing
       (56, 208, 252),   # 10 cyan wing deep
       (244, 236, 248),  # 11 white
       (50, 23, 70),     # 12 dark pupil
       (160, 74, 222),   # 13 strut
       (150, 66, 208),   # 14 ear back
       (168, 82, 230),   # 15 body light (top band)
       (126, 48, 176)]   # 16 body dark (low band)
BODY, RIM, FOOT, DEEP, LIL, LILL, LILD, CYL, CY, WCY, WCYD, WHITE, DARK, STRUT, EARB, BODYL, BODYD = range(17)

occ = np.zeros((NX, NY, NZ), bool)
col = np.zeros((NX, NY, NZ), np.int16)

def put(m, c):
    occ[m] = True; col[m] = c

def box(x0, x1, y0, y1, z0, z1, c, ch=None):
    """inclusive box with chamfers ch = (xz, xy, yz)"""
    x, y, z = np.meshgrid(np.arange(NX), np.arange(NY), np.arange(NZ), indexing="ij")
    m = (x >= x0) & (x <= x1) & (y >= y0) & (y <= y1) & (z >= z0) & (z <= z1)
    if ch:
        dx = np.minimum(x - x0, x1 - x); dy = np.minimum(y - y0, y1 - y); dz = np.minimum(z - z0, z1 - z)
        m &= (dx + dz >= ch[0]) & (dx + dy >= ch[1]) & (dy + dz >= ch[2])
    put(m, c); return m

def poly(pts):
    """board-px polygon -> bool mask [NX,NZ]"""
    im = Image.new("L", (NX, NZ), 0)
    ImageDraw.Draw(im).polygon([(px / K, NZ - 1 - (NZ - py / K)) if False else (px / K, py / K - (950 / K - NZ)) for px, py in pts], fill=1)
    return np.array(im).T[:, ::-1].astype(bool)      # [x,z], z up

def line(pts, w):
    im = Image.new("L", (NX, NZ), 0)
    q = [(px / K, py / K - (950 / K - NZ)) for px, py in pts]
    d = ImageDraw.Draw(im); d.line(q, fill=1, width=int(w));
    for p in q: d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=1)
    return np.array(im).T[:, ::-1].astype(bool)

def mir(pts): return [(1420 - x, y) for x, y in pts]
def mirm(m): return m[::-1]                       # mask [x,z] mirror about x=74 (NX odd)

def erode(m, r): return distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1] > r

# ---------------- body
box(49, 99, 2, 53, 8, 48, BODY, ch=(6, 6, 7))
box(62, 86, 10, 45, 49, 51, BODY, ch=(1, 2, 2))     # raised top plate
bm = occ.copy(); zz = np.arange(NZ)[None, None, :] * np.ones((NX, NY, 1))
col[bm & (zz >= 41)] = BODYL; col[bm & (zz <= 12)] = BODYD
# ---------------- feet
for x0 in (60, 79):
    box(x0, x0 + 9, 16, 30, 0, 9, FOOT, ch=(0, 1, 1))
# ---------------- eyes (raised plates, pupils, glints)
for (x0, p0, g0, gw) in ((55, 60, 65, 4), (79, 81, 84, 3)):
    box(x0, x0 + 15, 0, 5, 19, 37, WHITE, ch=(1, 0, 0))
    px1 = p0 + 8
    occ[p0:px1 + 1, 0:2, 22:35] = True; col[p0:px1 + 1, 0:2, 22:35] = DARK
    occ[g0:g0 + gw, 0:1, 30:30 + gw] = True; col[g0:g0 + gw, 0:1, 30:30 + gw] = WHITE
# ---------------- ears (slab turned about z by TH so the panel faces front and outward)
EAR = [(372, 0), (322, 70), (308, 200), (342, 360), (465, 535), (545, 480), (655, 445), (650, 325), (530, 165), (405, 12)]
TH = np.radians(float(os.environ.get("TH", 24))); XA, Y0, TV = 66.0, float(os.environ.get("Y0", 23)), float(os.environ.get("TV", 9))
def ear_left():
    from scipy.ndimage import minimum_filter1d
    m0 = poly(EAR); m = m0; r_ = int(round(TV * abs(np.sin(TH)) * float(os.environ.get('SH', 0.9)))); m = minimum_filter1d(m, size=2 * r_ + 1, axis=0, mode='constant') if r_ else m; d_in = distance_transform_edt(np.pad(m > 0, 1))[1:-1, 1:-1]; inner = distance_transform_edt(np.pad(m0, 1))[1:-1, 1:-1] > float(os.environ.get('IN', 4.0))
    x, y, z = np.meshgrid(np.arange(NX), np.arange(NY), np.arange(NZ), indexing="ij")
    dx = x - XA; dy = y - Y0; c, s_ = np.cos(TH), np.sin(TH)
    u = -dx * c + dy * s_; v = -dx * s_ - dy * c          # u outward along the slab, v toward the panel face
    xf = np.rint(XA - u * c).astype(int); ok = (xf >= 0) & (xf < NX)
    xfc = np.clip(xf, 0, NX - 1); din = np.where(ok, d_in[xfc, z], 0); inn = np.where(ok, inner[xfc, z], False)
    dv = np.minimum(v + TV, TV - v)                         # distance to the nearest face
    bev = np.where(dv < 1, 3.4, np.where(dv < 2, 2.2, np.where(dv < 3, 1.0, 0)))
    body = ok & (np.abs(v) <= TV) & (din > bev)
    face = v > TV - 3.2                                      # front 3 layers: carved where the panel is
    body &= ~(face & inn & (v > TV - 3))
    floor = body & inn & (v > TV - 4) & (v <= TV - 3)
    occ[body] = True; col[body] = RIM
    zmin = np.nonzero(inner.any(0))[0].min(); zmax = np.nonzero(inner.any(0))[0].max(); xs = np.nonzero(inner.any(1))[0]; cx = 0.5 * (xs.min() + xs.max())
    for X, Z in zip(*np.nonzero(floor.any(1))):
        pass
    idx = np.argwhere(floor)
    for X, Y, Z in idx:
        xf_ = int(xfc[X, Y, Z]); ub = int(np.floor(u[X, Y, Z] / 4)); bz = (Z // 4) * 4 + 2; bx = XA - (ub * 4 + 2) * np.cos(TH); k = (ub + Z // 4) % 2
        tb = (bz - zmin) / max(1, zmax - zmin); ob = (cx - bx) / max(1, 0.5 * np.ptp(xs)); w = tb - 0.2 * ob
        if w < 0.30: cc = CYL if k else CY
        elif w < 0.45: cc = CYL if k else LILD
        elif w < 0.70: cc = LIL if k else LILD
        else: cc = LILL if k else LIL
        col[X, Y, Z] = cc
    rear = body & (v < -TV + 5); col[rear] = EARB
ear_left()
# mirror the left ear to the right
for arr in (occ, col):
    r = arr[::-1].copy()
    if arr is occ: pass
mo = occ.copy(); mc = col.copy()
add = mo[::-1] & ~occ
occ[add] = True; col[add] = mc[::-1][add]
# ---------------- wings
WING = [(295, 490), (55, 630), (10, 775), (55, 765), (170, 748), (240, 848), (330, 782), (385, 752), (448, 775), (462, 700), (462, 630), (385, 582)]
LEAD = [(462, 630), (385, 582), (295, 490), (55, 630), (10, 775)]
STRUTL = [(295, 495), (240, 845)]
WY0 = float(os.environ.get("WY0", 41)); WSL = float(os.environ.get("WSL", 0.4))
def wing(pts, lead, strut):
    m = poly(pts); ld = line(lead, 7) & m; st = line(strut, 5) & m
    wd = distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1]
    xs, zs = np.nonzero(m)
    for x, z in zip(xs, zs):
        yc = int(round(WY0 + WSL * (48 - z)))
        if ld[x, z]:
            for y in range(yc - 8, yc + 4): occ[x, y, z] = True; col[x, y, z] = RIM
        elif st[x, z]:
            for y in range(yc - 3, yc + 4): occ[x, y, z] = True; col[x, y, z] = STRUT
        elif wd[x, z] < 2.3:
            for y in range(yc - 1, yc + 4): occ[x, y, z] = True; col[x, y, z] = STRUT
        else:
            bx, bz = x // 5, z // 5
            c = WCY if (bx + bz) % 2 else (CYL if z > 33 and (bx + bz) % 3 == 0 else WCYD if z < 24 and (bx + bz) % 3 == 0 else WCY)
            for y in range(yc, yc + 3): occ[x, y, z] = True; col[x, y, z] = c
wing(WING, LEAD, STRUTL)
wing(mir(WING), mir(LEAD), mir(STRUTL))

# ---------------- output
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
size = 0.01; origin = np.array([-NX * size / 2, -NY * size / 2, 0.0])
Vq, Q, qc = mesh(occ, col, size, origin)
st = json.load(open("media/models-v2/Flapsicle/bake4/stats.json"))["views"]
pal = np.array(PAL, np.uint8)
sheet(Vq, Q, qc, pal, st, "media/models-v2/Flapsicle/board1", os.path.join(out, "Flapsicle_cube_views.jpg"))
ijk = np.argwhere(occ)
np.savez(os.path.join(out, "cubes.npz"), ijk=ijk, col=col[occ], palette=pal, size=size, origin=origin)
json.dump({"cubes": int(occ.sum()), "triangles": int(2 * len(Q))}, open(os.path.join(out, "stats.json"), "w"))
print(occ.sum(), 2 * len(Q))
