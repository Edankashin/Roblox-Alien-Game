"""Gus (Snailbyte) authored by parts. Units: U = one reference cube; the grid is 2 cells per U.
Axes (world u): x = left-right (0..32, centre 16), y = depth (face at y=0, tail at y~41), z = up.
python3 -I parts_gus.py [OUTDIR]  -> OUTDIR/cubes.npz (occ[z,x,y] top row first, rgb) and mesh.npz (V, UV, tex)."""
import sys, os, numpy as np
OUT = sys.argv[1] if len(sys.argv) > 1 else "media/models-v2/Snailbyte/parts1"
os.makedirs(OUT, exist_ok=True)
C = 0.5                                   # cell size in u
NX, NY, NZ = 64, 90, 90
Y0 = -1.0                                 # y of cell 0 edge (room for raised tongue)
xs = (np.arange(NX) + .5) * C; ys = Y0 + (np.arange(NY) + .5) * C; zs = (np.arange(NZ) + .5) * C
X, Y, Z = np.meshgrid(xs, ys, zs, indexing="ij")
occ = np.zeros((NX, NY, NZ), bool); rgb = np.zeros((NX, NY, NZ, 3), np.uint8)

def hx(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.uint8)
MINT, MINT_L, MINT_D = hx("#92eab2"), hx("#b4f6bc"), hx("#79d99f")
CREAM, CREAM_L, CREAM_D = hx("#fbe9c4"), hx("#fff6da"), hx("#efd8aa")
TEAL, TEAL_D = hx("#12aaac"), hx("#0b7f82")
STEEL, STEEL_L, STEEL_D = hx("#8b8aa4"), hx("#b6b4cf"), hx("#6c6b86")
LIME, LIME_P = hx("#d4f42a"), hx("#f4ffc4")
PINK, BLACK, BOLT, BOLT_D = hx("#f58aa2"), hx("#1a1a1c"), hx("#d3cbbb"), hx("#8d8795")
EYE, STALK = hx("#f3e2bc"), hx("#8fe3a8")

def put(mask, color, add=True):
    """set cells in mask to colour (solid when add)."""
    if add: occ[mask] = True
    rgb[mask] = color
def paint(mask, color): rgb[mask & occ] = color
def box(x0, x1, y0, y1, z0, z1): return (X >= x0) & (X < x1) & (Y >= y0) & (Y < y1) & (Z >= z0) & (Z < z1)
def ell(cx, cy, cz, rx, ry, rz, p=2.0):
    return (np.abs((X - cx) / rx) ** p + np.abs((Y - cy) / ry) ** p + np.abs((Z - cz) / rz) ** p) <= 1.0
def seg(p0, p1, w, d=None):
    """thick segment (stair-stepped by the grid), square cross-section w in x and d in y."""
    d = d or w; n = 40; m = np.zeros(X.shape, bool)
    for t in np.linspace(0, 1, n):
        px, py, pz = [a + (b - a) * t for a, b in zip(p0, p1)]
        m |= (np.abs(X - px) <= w / 2) & (np.abs(Y - py) <= d / 2) & (np.abs(Z - pz) <= C)
    return m

# ---------------------------------------------------------------- body: foot + head mound
CX = 16.0; DX = np.abs(X - CX)
def hw(z): return 0.97 * np.interp(z, [0, 1, 2, 4, 7, 12, 15.5, 18, 21.8, 22.6], [7.8, 11.0, 12.7, 13.5, 13.3, 11.2, 10, 8.5, 5, 3.5])
def yf(z): return np.where(z >= 14, 0.0, np.minimum(np.floor((14 - z) / 2 + .5), 6.0) * 0.8)
HW = hw(Z); YF = yf(Z)
def body():
    plan = np.where(Y > 29, (np.clip(Y - 29, 0, None) / 12.0) ** 2.6 + (DX / np.maximum(HW, .1)) ** 2.6 <= 1.0, DX <= HW)
    foot = (Z < 6.8) & (Y >= YF) & plan
    ztop = np.where(Y < 2, 20 + Y, np.where(Y < 5.5, 22.0, 22 - 0.6 * (Y - 5.5)))
    yb = 14 + np.clip(10 - Z, 0, None) * 0.9
    mound = (Y >= YF) & (Y <= yb) & (Z < ztop) & (Z >= 2.0) & (DX <= HW)
    m = foot | mound
    put(m, MINT)
    # light mint on the head top and face
    head = m & (Z >= 12.5) & (Y < 12)
    paint(head, MINT_L)
    paint(m & (Z >= 12.5) & (Y >= 12) & (Y < 15), MINT)
    # cream chest: trapezoid on the front, stepped
    hwc = np.interp(Z, [3, 4, 6, 8, 10, 12, 13.2], [13.5, 12.5, 11, 9.6, 7.8, 5.6, 4.1])
    chest = m & (Z < 13.2) & (Z >= 0) & (DX <= hwc) & (Y <= YF + 2.5)
    paint(chest, CREAM)
    paint(m & (Z >= 11.4) & (Z < 13.2) & (DX <= 4.2) & (Y <= YF + 1.5), CREAM_L)   # chin bar
    # cream belly stripes: darker line every 2u
    paint(chest & (np.floor(Z / 2) % 2 == 1) & (Z < 11), CREAM_D)
    # sole
    soleh = np.where(((np.floor(X / 2.0) * 7 + np.floor(Y / 2.0) * 5) % 4 == 0), 2.8, 1.6)
    paint(m & (Z < soleh) & (Z < 3) & (Y > 4), CREAM)
    paint(m & (Z < 1.6), CREAM)
    # flank markings
    side = m & (DX >= HW - 1.0)
    for (y, z, w) in [(9.5, 10, 2), (11.4, 8.4, 2), (13.9, 6.6, 2.4), (17.5, 5.0, 2.4)]:
        paint(side & (np.abs(Y - y) <= w / 2) & (np.abs(Z - z) <= .7), LIME)
        paint(m & (DX >= HW - 1.6) & (np.abs(Y - y) <= w / 2) & (np.abs(Z - z) <= .7) & (Y < 16), LIME)
    for (y, z, w, h) in [(7.7, 13.6, 2, 1.2), (8.5, 15.4, 1, 1)]:
        paint(m & (DX >= HW - 1.6) & (np.abs(Y - y) <= w / 2) & (np.abs(Z - z) <= h / 2), TEAL)
    # front corner lime stripes (seen in the front view on the foot flanks)
    for sgn in (-1, 1):
        for (z, d) in [(9.5, 0), (8.0, .5), (6.5, 1.0)]:
            paint(m & (np.abs(sgn * (X - CX) - (HW - .5)) < 1.0) & (np.abs(Z - z) <= .8) & (Y < YF + 3), LIME)
    return m
BODY = body()

# ---------------------------------------------------------------- face on y ~ 0 plane
def face():
    front = occ & (Y < 1.3) & (Z >= 14)
    for ex in (CX - 4.7, CX + 4.7):          # eye slits: 2 u wide, 1 u tall
        paint(front & (np.abs(X - ex) <= 1.2) & (np.abs(Z - 19.2) <= .6), BLACK)
    # open mouth (black), tongue raised
    mouth = front & (X >= 12.6) & (X < 19.9) & (Z >= 16.0) & (Z < 18.2)
    paint(mouth, BLACK)
    paint(front & (X >= 12.6) & (X < 19.9) & (Z >= 14.8) & (Z < 16.0) & ((X < 13.6) | (X >= 18.9)), BLACK)
    tong = (Y >= -0.5) & (Y < 1.0) & (((X >= 13.2) & (X < 19.3) & (Z >= 15.0) & (Z < 17.0)) | ((X >= 14.2) & (X < 18.3) & (Z >= 14.0) & (Z < 15.0)))
    put(tong & (Y < YF.min() + 0.01) | (tong & (Y >= -0.5) & (Y < 0)), PINK)
    paint(tong & (Y >= 0), PINK)
    for cx in (9.6, 22.4):                   # cheeks
        paint(front & (np.abs(X - cx) <= 1.2) & (np.abs(Z - 16.6) <= .7), PINK)
face()

# ---------------------------------------------------------------- eye stalks and eyes
def eyes():
    for sgn in (-1, 1):
        sx = CX + sgn * 7.0; ey = 4.8 if sgn == -1 else 7.6
        stalk = seg((CX + sgn * 3.6, 6.6, 20.5), (CX + sgn * 5.6, ey - .4, 27.2), 2.5, 2.5)
        put(stalk & ~(Z > 26.6), STALK)
        # eyeball: rounded cream cube 7.6 x 6.4 x 7.4
        ball = ell(sx, ey, 29.9, 4.3, 3.5, 4.1, 4.2)
        put(ball, EYE)
        paint(ball & ((np.abs(X - sx) > 2.6) | (np.abs(Z - 30.2) > 2.6)) & (Z > 30.2), hx("#fbefd3"))
        paint(ball & (Z < 28.0), hx("#e7d3a8"))
        # pupil: black square 4.4 on the front face
        face_y = Y < ey - 2.4
        pupil = ball & face_y & (np.abs(X - sx) <= 2.6) & (np.abs(Z - 30.0) <= 2.6)
        paint(pupil, BLACK)
        paint(pupil & (X >= sx + .6) & (X < sx + 1.8) & (Z >= 31.2) & (Z < 32.6), hx("#f2f2f2"))     # white highlight upper right
        paint(pupil & (X >= sx - 2.0) & (X < sx + .8) & (Z >= 28.0) & (Z < 29.2), hx("#b6e900"))     # lime lower left
        paint(pupil & (X >= sx - 2.0) & (X < sx - .8) & (Z >= 29.2) & (Z < 30.2), hx("#b6e900"))
eyes()

# ---------------------------------------------------------------- shell
SY, SZ, R = 27.3, 17.2, 14.3
dy, dz = Y - SY, Z - SZ; RR = np.hypot(dy, dz); ANG = np.degrees(np.arctan2(dy, dz))     # 0 = up, +90 = tail side
def hx_surf(r): return np.minimum(13.8, 15.4 * np.sqrt(np.clip(1 - (r / (R + .1)) ** 2, 0, None)))
HS = hx_surf(RR)
def shell():
    m = (RR <= R) & (DX <= HS) & (Z > 1.5)
    put(m, STEEL)
    face_ = m & (DX >= HS - 1.0)                     # the side faces
    # peripheral colours: steel bands
    paint(m & (DX < 12), STEEL_D)
    paint(m & (DX < 9.5) & (DX >= 3.8), STEEL_D)
    paint(m & (DX >= 9.5) & (DX < 12) & (RR > 11), TEAL)
    # side face rings
    paint(face_ & (RR < 13.0), STEEL_L)
    paint(face_ & (RR >= 13.0), STEEL)
    paint(face_ & (RR < 9.8) & (RR >= 8.4), TEAL_D)
    return m
SHELL = shell()
# spiral decal (cols 2..17, rows 1..12 of the reference grid at 1 u), lime cubes raised half a unit
SPI = [   # reference disc read at half-unit cubes: y = 17.28 + .5 (i + 2), z = 24 - .5 j.  D dark rim, T teal, c light teal, L lime
    ".................DDDDDDDD...........",
    ".........DDDDDDDDDDDDDDTDDD.........",
    "........DDDDTTTccccccccccDDD........",
    "......DDDDTTcccccccccccccDTDDD......",
    ".....DDDcccccccccccccccccccTDDD.....",
    ".....DTDcccccTcTTTTTTTTTTTccTTD.....",
    "....DDTDcccccTTTTTccTTTTTTccTTTD....",
    "...DDTTcccccTTTLLLLLLcTTTcccccTT....",
    "...DTTTcccTcTLLLLLLLLLLLTcccccTTD...",
    "..DDTDDcccTccLLLLLLLLLLLcccccTDDD...",
    "..DTTcccccTLLLLLLLLLLLLLLLTTTTcTDD..",
    ".DTTTccccTLLLLLLLLLLLLLLLLcTTTTTDD..",
    ".DTDTcTTTTLLLLLLccTTTTLLLLLcTTTTDD..",
    "DDTTccTTTLLLLLLLcTTTTTLLLLLLTcccTT..",
    "DDTDTTTTLLLLLccccTTTTTTcLLLLcccTTD..",
    ".DDDTTTTLLLLLccTTTLLTTTTLLLLcTcTDD..",
    ".DDDTTTTLLLLLccTTLLLTTTTLLLLTTTTTD..",
    ".DDDTTTTLLLLLTTTTLLLTTTTLLLLTTTTDD..",
    "..DDDTccLLLLLcTTTLLLLLLLLLcTTTDTD...",
    "....DTcccLLLLTTTTcLLLLLLLLcTTTDDD...",
    ".....DTTcLLLLTTTTTLLLcLLcTTTTTDD....",
    ".....DDDTTLLLLLDTTTTTTTTTTTDDDDD....",
    ".....DDDTTLLLLLTTTTTTTTTTTTDDDD.....",
    ".......DDDLLLLLLLTTTTDDDDDDDDD......",
    "........DDTTLLLLLLLLLLLLDDDD........",
    "........DDTTLLLLLLLLLLLLDD.........."]
SPA = np.array([[ch for ch in r] for r in SPI])
def spiral():
    """disc recessed 1 u, coloured from the pattern; lime cubes stand a half unit proud."""
    for sgn in (-1, 1):
        ym = Y if sgn == -1 else 2 * SY - Y
        i = np.floor((ym - 17.28) / 0.5).astype(int) - 2; j = np.floor((24.0 - Z) / 0.5).astype(int)
        ok = (i >= 0) & (i < SPA.shape[1]) & (j >= 0) & (j < SPA.shape[0])
        ch = np.full(X.shape, ".", dtype="<U1"); ch[ok] = SPA[j[ok], i[ok]]
        disc = ok & (ch != ".") & (np.sign(X - CX) == sgn)
        occ[disc & (DX > HS - 1.6)] = False
        for c, col in (("D", TEAL_D), ("T", TEAL), ("c", hx("#27c4c4")), ("L", LIME)):
            put(disc & (ch == c) & (DX >= HS - 2.6) & (DX <= HS - 1.6), col)
        put(disc & (ch == "L") & (DX > HS - 1.6) & (DX <= HS - 1.0), LIME)
spiral()

# plates with bolts
def plate(by, bz, a0=-3.0, a1=3.5, w=2.3):
    ddy, ddz = by - SY, bz - SZ; r0 = np.hypot(ddy, ddz); a1 = min(a1, R + .1 - r0); uy, uz = ddy / r0, ddz / r0
    for sgn in (-1, 1):
        yy = by if sgn == -1 else 2 * SY - by
        ay, az = (yy - SY), (bz - SZ)
        ay, az = ay / np.hypot(ay, az), az / np.hypot(ay, az)
        a = (Y - SY) * ay + (Z - SZ) * az; t = -(Y - SY) * az + (Z - SZ) * ay
        pm = (a >= r0 + a0) & (a <= r0 + a1) & (np.abs(t) <= w) & (np.abs(X - CX) <= HS + 1.0) & (np.sign(X - CX) == sgn) & (RR <= R + .5) & (Z > 3)
        put(pm & (np.abs(X - CX) >= HS - 1.0) | pm & (np.abs(X - CX) <= HS + 1.5) & (np.abs(X - CX) >= HS - 1.0), STEEL_L)
        # raise: add cells outward
        outer = (a >= r0 + a0) & (a <= r0 + a1) & (np.abs(t) <= w) & (np.sign(X - CX) == sgn) & (np.abs(X - CX) <= HS + 1.0) & (np.abs(X - CX) >= HS - 1.5) & (Z > 3)
        put(outer, STEEL_L); paint(outer & (np.abs(t) >= w - .6), STEEL)
        bolt = (np.hypot(a - r0, t) <= 1.5) & (np.sign(X - CX) == sgn) & (np.abs(X - CX) <= HS + 1.5) & (np.abs(X - CX) >= HS - 1.0)
        put(bolt & (np.abs(X - CX) >= HS + 0.4) | bolt & (np.abs(X - CX) >= HS - 1.0), BOLT)
        paint(bolt & (np.hypot(a - r0, t) <= .6), BOLT_D)
for p in [(25.9, 25.9), (17.3, 20.0), (38.0, 20.0), (20.5, 10.2), (39.1, 11.4)]: plate(*p)
# lime light panels on the side rim
def lime_panel(by, bz, w, h):
    for sgn in (-1, 1):
        yy = by if sgn == -1 else 2 * SY - by
        pm = (np.abs(Y - yy) <= w / 2) & (np.abs(Z - bz) <= h / 2) & (np.sign(X - CX) == sgn) & (np.abs(X - CX) >= HS - 1.0) & occ & (RR > 9.5)
        paint(pm, LIME)
for p in [(34.1, 27.7, 2.4, 1.6), (39.1, 15.9, 1.2, 4.0), (28.6, 7.7, 5.0, 1.6), (17.7, 25.9, 1.6, 1.6)]: lime_panel(*p)

# belt (rear/top/front strap) with lime strips, crossbars
def belt():
    ring = (np.abs(X - CX) <= 3.8) & (RR <= R + .6) & (RR >= R - 3.0) & (Z > 3)
    put(ring, STEEL)
    paint(ring & (np.abs(X - CX) >= 2.2), STEEL_D)
    rear = (Y > SY + 2)
    for z0, z1 in [(22.3, 28.6), (8.6, 16.4)]:
        paint(ring & rear & (Z >= z0) & (Z < z1) & (np.abs(X - CX) < 2.2) & (RR > R - 2.2), LIME)
    for z0, z1, hw_ in [(28.2, 31.1, 4.7), (17.3, 21.8, 7.3), (5.5, 9.5, 4.5)]:
        pm = (np.abs(X - CX) <= hw_) & (Z >= z0) & (Z < z1) & (Y > SY) & (RR <= R + .9) & (RR >= R - 2.0)
        put(pm, STEEL_L); paint(pm & ((Z < z0 + .6) | (np.abs(X - CX) > hw_ - .6)), STEEL)
    for bx, bz in [(CX - 3.4, 19.5), (CX + 3.4, 19.5), (CX - 1.8, 7.5), (CX + 1.8, 7.5)]:
        bm = (np.hypot(X - bx, Z - bz) <= 1.0) & (Y > SY) & (RR <= R + 1.4) & (RR >= R - .4)
        put(bm, BOLT)
belt()

# front straps on the shell shoulders (seen above the head in the front view)
def straps():
    for sgn in (-1, 1):
        pm = (np.sign(X - CX) == sgn) & (DX >= 3.8) & (DX <= 12.5) & (Z >= 20.0 + 0.0 * DX) & (Z < 23.6) & (Y > SY - 14.6) & (Y < SY - 10.5) & (RR <= R + .6) & (RR >= R - 2.4)
        put(pm, hx("#7d7c96")); paint(pm & (Z >= 22.8), STEEL_L); paint(pm & (Z < 20.8), STEEL_D)
straps()

# cap + beacon
def cap():
    cy = 23.2
    low = (np.abs((X - CX) / 5.7) ** 2.4 + np.abs((Y - cy) / 7.3) ** 2.4 <= 1) & (Z >= 30.7) & (Z < 33.8)
    put(low, STEEL_L); paint(low & (Z < 32.0), STEEL); paint(low & (Z < 31.8) & (Z >= 30.9) & (np.abs(X - CX) < 3.2), TEAL)
    paint(low & (Z >= 33.0), STEEL_L)
    up = (np.abs((X - CX) / 3.4) ** 2.2 + np.abs((Y - cy) / 3.4) ** 2.2 <= 1) & (Z >= 33.8) & (Z < 35.6)
    put(up, STEEL_D)
    put((np.abs(X - CX) <= .75) & (np.abs(Y - cy) <= .75) & (Z >= 35.6) & (Z < 38.0), hx("#5fc84b"))
    bm = (np.abs(X - CX) <= 2.0) & (np.abs(Y - cy) <= 2.0) & (Z >= 38.0) & (Z < 41.8)
    put(bm, LIME)
    for sx_ in (-1, 1):
        paint(bm & (np.abs(Z - 39.9) <= .8) & (np.abs(Y - cy) <= .8) & (sx_ * (X - CX) >= 1.5), LIME_P)
        paint(bm & (np.abs(Z - 39.9) <= .8) & (np.abs(X - CX) <= .8) & (sx_ * (Y - cy) >= 1.5), LIME_P)
cap()

# ---------------------------------------------------------------- finish: shading noise, export
rng = np.random.RandomState(3)
n = (rng.rand(*occ.shape) - .5) * 8
rgb = np.clip(rgb.astype(float) + n[..., None], 0, 255).astype(np.uint8)
# arrays as [z(top row first), x, y]
o = np.transpose(occ, (2, 0, 1))[::-1].copy(); c = np.transpose(rgb, (2, 0, 1, 3))[::-1].copy()
# trim to bounds
zz = np.nonzero(o.any((1, 2)))[0]; xx = np.nonzero(o.any((0, 2)))[0]; yy = np.nonzero(o.any((0, 1)))[0]
o = o[zz[0]:zz[-1] + 1, xx[0]:xx[-1] + 1, yy[0]:yy[-1] + 1]; c = c[zz[0]:zz[-1] + 1, xx[0]:xx[-1] + 1, yy[0]:yy[-1] + 1]
occ_, rgb_ = o, c; N, wx, wy = o.shape
np.savez_compressed(f"{OUT}/cubes.npz", occ=occ_, rgb=rgb_)
cols, inv = np.unique(rgb_[occ_], axis=0, return_inverse=True)
tw = 64; th = (len(cols) + tw - 1) // tw; tex = np.zeros((th, tw, 3), np.uint8); tex.reshape(-1, 3)[:len(cols)] = cols
cid = np.full(occ_.shape, -1); cid[occ_] = inv; P = np.pad(occ_, 1); tris, uvs = [], []
D = [((0, 0, 1), [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)]), ((0, 0, -1), [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)]), ((1, 0, 0), [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)]),
     ((-1, 0, 0), [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)]), ((0, 1, 0), [(0, 1, 0), (0, 1, 1), (1, 1, 1), (1, 1, 0)]), ((0, -1, 0), [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)])]
s = 1.0 / N
for z, x, y in np.argwhere(occ_):
    for (ddx, ddy, ddz), q in D:
        if P[z - ddz + 1, x + ddx + 1, y + ddy + 1]: continue
        w = [((x + a) * s - wx * s / 2, (y + b) * s - wy * s / 2, (N - 1 - z + cc) * s) for a, b, cc in q]; ci = cid[z, x, y]; uv = ((ci % tw + 0.5) / tw, 1 - (ci // tw + 0.5) / th)
        tris += [[w[0], w[1], w[2]], [w[0], w[2], w[3]]]; uvs += [[uv] * 3, [uv] * 3]
np.savez_compressed(f"{OUT}/mesh.npz", V=np.array(tris), UV=np.array(uvs), tex=tex)
print("cubes", int(occ_.sum()), "grid", wx, wy, N, "colours", len(cols), "tris", len(tris))
