"""Gus (Snailbyte) authored by parts. Units: U = one reference cube; the grid is 2 cells per U.
Axes (world u): x = left-right (0..32, centre 16), y = depth (face at y=0, tail at y~41), z = up.
python3 -I parts_gus.py [OUTDIR]  -> OUTDIR/cubes.npz (occ[z,x,y] top row first, rgb) and mesh.npz (V, UV, tex)."""
import sys, os, numpy as np
OUT = sys.argv[1] if len(sys.argv) > 1 else "media/models-v2/Snailbyte/parts2"
os.makedirs(OUT, exist_ok=True)
C = 0.5                                   # cell size in u
NX, NY, NZ = 64, 90, 90
Y0 = -1.0                                 # y of cell 0 edge (room for raised tongue)
xs = (np.arange(NX) + .5) * C; ys = Y0 + (np.arange(NY) + .5) * C; zs = (np.arange(NZ) + .5) * C
X, Y, Z = np.meshgrid(xs, ys, zs, indexing="ij")
occ = np.zeros((NX, NY, NZ), bool); rgb = np.zeros((NX, NY, NZ, 3), np.uint8)

def hx(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.uint8)
MINT, MINT_L, MINT_D = hx("#7dd689"), hx("#bcf4b1"), hx("#4eb66e")
CREAM, CREAM_L, CREAM_D = hx("#fce5bb"), hx("#fff1d2"), hx("#e3bb81")
TEAL, TEAL_D, TEAL_L = hx("#038d8b"), hx("#09605c"), hx("#11b0ab")
GREY, GREY_L, GREY_D = hx("#8a838d"), hx("#a69aaa"), hx("#5a555e")
LIME, LIME_P = hx("#e1f606"), hx("#f6fa46")
PINK, BLACK, BOLT, BOLT_D = hx("#fb8c9e"), hx("#181716"), hx("#e3d9c6"), hx("#9a9298")
EYE, STALK = hx("#f7e5c4"), hx("#7dd689")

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
    # layered cream skirt, wider than the body, scalloped along the length
    scal = 0.45 * (np.floor(Y / 1.5) % 2)
    for k, (z0, z1, ex_, col) in enumerate([(0.0, 0.5, -0.8, CREAM_D), (0.5, 1.0, 0.0, CREAM), (1.0, 1.5, 0.5, CREAM_L), (1.5, 2.2, 0.9, CREAM), (2.2, 2.8, 0.4, CREAM_D)]):
        sk = (Z >= z0) & (Z < z1) & (Y >= YF - (0.0 if z0 > 3 else 0.0)) & (DX <= HW + ex_ + scal) & (np.where(Y > 29, (np.clip(Y - 29, 0, None) / (12.0 + ex_)) ** 2.6 + (DX / np.maximum(HW + ex_ + scal, .1)) ** 2.6 <= 1.0, True)) & (Y >= 5.0)
        put(sk, col)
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
    mouth = front & (X >= 12.2) & (X < 20.3) & (Z >= 15.6) & (Z < 18.4)
    paint(mouth, BLACK)
    paint(front & (X >= 12.2) & (X < 20.3) & (Z >= 14.6) & (Z < 15.6) & ((X < 13.4) | (X >= 19.1)), BLACK)
    tong = (Y >= -0.5) & (Y < 1.0) & (((X >= 13.0) & (X < 19.5) & (Z >= 15.0) & (Z < 17.2)) | ((X >= 14.0) & (X < 18.5) & (Z >= 14.0) & (Z < 15.0)))
    put(tong & (Y < YF.min() + 0.01) | (tong & (Y >= -0.5) & (Y < 0)), PINK)
    paint(tong & (Y >= 0), PINK)
    for cx in (9.6, 22.4):                   # cheeks
        paint(front & (np.abs(X - cx) <= 1.2) & (np.abs(Z - 16.6) <= .7), PINK)
face()

# ---------------------------------------------------------------- eye stalks and eyes
def eyes():
    for sgn in (-1, 1):
        sx = CX + sgn * 7.0; ey = 4.8 if sgn == -1 else 7.6
        stalk = seg((CX + sgn * 3.4, 6.4, 20.5), (CX + sgn * 6.0, ey - .6, 27.2), 1.6, 1.6)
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
dy, dz = Y - SY, Z - SZ; RR = np.hypot(dy, dz); ANG = np.degrees(np.arctan2(dy, dz))     # 0 = up, +90 = tail side, +-180 = down
def hx_surf(r): return np.minimum(13.8, 15.4 * np.sqrt(np.clip(1 - (r / (R + .1)) ** 2, 0, None)))
HS = hx_surf(RR)
SGN = np.sign(X - CX)
def shell():
    m = (RR <= R) & (DX <= HS) & (Z > 1.5)
    put(m, GREY_D)
    paint(m & (DX >= 3.8) & (DX < 6.6), GREY)
    paint(m & (DX >= 6.6) & (DX < 9.4) & (Z > SZ + 1), GREY_L)
    paint(m & (DX >= 9.4) & (DX < 12.2), TEAL_D)
    paint(m & (DX >= 9.4) & (DX < 12.2) & (RR > 10.5) & (np.floor(Z / 2) % 2 == 0), TEAL)
    face_ = m & (DX >= HS - 1.0)
    paint(face_ & (RR >= 9.4) & (RR < 12.8), hx("#b7acbb"))
    paint(face_ & (RR >= 12.8), GREY)
    paint(face_ & (RR < 9.4) & (RR >= 8.0), TEAL_D)
    paint(face_ & (RR >= 9.4) & (RR < 12.8) & (ANG > -170) & (ANG < 30) & (RR < 11.4), hx("#cfc3d2"))
shell()
# eight-ish armour plates: five bolted plates and four lime light strips, one cube proud of the ring
def plate(by, bz, a0=-3.4, a1=3.8, w=2.8):
    r0 = np.hypot(by - SY, bz - SZ); a1 = min(a1, R + .1 - r0)
    for sgn in (-1, 1):
        yy = by if sgn == -1 else 2 * SY - by
        ay, az = yy - SY, bz - SZ; nrm = np.hypot(ay, az); ay, az = ay / nrm, az / nrm
        a = (Y - SY) * ay + (Z - SZ) * az; t = -(Y - SY) * az + (Z - SZ) * ay
        side = (SGN == sgn) & (Z > 3)
        pm = side & (a >= r0 + a0) & (a <= r0 + a1) & (np.abs(t) <= w) & (DX <= HS + 1.5) & (DX >= HS - 1.0)
        put(pm, GREY); paint(pm & (DX > HS + 0.4), GREY_L)
        edge = pm & ((np.abs(t) >= w - .5) | (a >= r0 + a1 - .5) | (a <= r0 + a0 + .5)); paint(edge, GREY_D); paint(edge & (DX > HS + 1.0), GREY)
        d = np.hypot(a - r0, t); bm = side & (d <= 1.6) & (DX >= HS - 0.5) & (DX <= HS + 2.6 - 0.8 * (d / 1.6) ** 2)
        put(bm, BOLT); paint(bm & (DX >= HS + 1.6) & (d <= 0.6), hx("#4a4650")); paint(bm & (d > 1.2), BOLT_D)
for p_ in [(25.9, 25.9), (17.3, 20.0), (38.0, 20.0), (20.5, 10.2), (39.1, 11.4)]: plate(*p_)
def lime_panel(by, bz, w, h):
    for sgn in (-1, 1):
        yy = by if sgn == -1 else 2 * SY - by
        pm = (np.abs(Y - yy) <= w / 2) & (np.abs(Z - bz) <= h / 2) & (SGN == sgn) & (DX >= HS - 1.0) & (DX <= HS + .5) & (RR > 9.5) & (RR <= R)
        put(pm, LIME); paint(pm & (np.abs(Y - yy) <= w / 2 - .5) & (np.abs(Z - bz) <= h / 2 - .5) & (DX > HS - .4), LIME_P)
for p_ in [(34.1, 27.7, 2.6, 1.8), (39.4, 15.9, 1.4, 4.2), (28.6, 7.3, 5.0, 1.8), (17.7, 25.9, 1.8, 1.8)]: lime_panel(*p_)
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
        disc = ok & (ch != ".") & (SGN == sgn)
        occ[disc & (DX > HS - 1.6)] = False
        for c, col in (("D", TEAL_D), ("T", TEAL), ("c", TEAL_L), ("L", LIME)):
            put(disc & (ch == c) & (DX >= HS - 2.6) & (DX <= HS - 1.6), col)
        put(disc & (ch == "L") & (DX > HS - 1.6) & (DX <= HS - 1.0), LIME)
        # glowing centre of the spiral
        cen = disc & (ch == "L") & (np.hypot(Y - (SY - 0.0), Z - SZ) < 2.2) & (DX > HS - 1.6)
        paint(cen, LIME_P)
spiral()

# belt over the shell (rear, top, front strap) with lime strips and crossbars
def belt():
    ring = (DX <= 3.8) & (RR <= R + .6) & (RR >= R - 3.0) & (Z > 3)
    put(ring, GREY); paint(ring & (DX >= 2.2), GREY_D)
    rear = (Y > SY + 2)
    for z0, z1 in [(22.3, 28.6), (8.6, 16.4)]:
        lm = ring & rear & (Z >= z0) & (Z < z1) & (DX < 2.2) & (RR > R - 2.2)
        paint(lm, LIME); paint(lm & (DX < 0.8), LIME_P)
    for z0, z1, hw_ in [(28.2, 31.1, 4.7), (17.3, 21.8, 7.3), (5.5, 9.5, 4.5)]:
        pm = (DX <= hw_) & (Z >= z0) & (Z < z1) & (Y > SY) & (RR <= R + .9) & (RR >= R - 2.0)
        put(pm, GREY_L); paint(pm & ((Z < z0 + .6) | (DX > hw_ - .6)), GREY)
    for bx, bz in [(CX - 3.4, 19.5), (CX + 3.4, 19.5), (CX - 1.8, 7.5), (CX + 1.8, 7.5)]:
        bm = (np.hypot(X - bx, Z - bz) <= 1.0) & (Y > SY) & (RR <= R + 1.4) & (RR >= R - .4)
        put(bm, BOLT); paint(bm & (np.hypot(X - bx, Z - bz) <= .4) & (RR > R + .6), hx("#4a4650"))
belt()
def straps():
    for sgn in (-1, 1):
        pm = (SGN == sgn) & (DX >= 3.8) & (DX <= 12.5) & (Z >= 20.0) & (Z < 23.6) & (Y > SY - 14.6) & (Y < SY - 10.5) & (RR <= R + .6) & (RR >= R - 2.4)
        put(pm, GREY); paint(pm & (Z >= 22.8), GREY_L); paint(pm & (Z < 20.8), GREY_D)
straps()

# turret on top: three stepped rings with a teal band, stem and beacon
def cap():
    cy = 23.2
    r1 = np.abs((X - CX) / 5.7) ** 2.4 + np.abs((Y - cy) / 7.3) ** 2.4
    low = (r1 <= 1) & (Z >= 30.7) & (Z < 32.4)
    put(low, GREY); paint(low & (Z >= 31.9), GREY_L); paint(low & (r1 > .62) & (Z >= 31.0) & (Z < 31.9), TEAL)
    r2 = np.abs((X - CX) / 4.4) ** 2.3 + np.abs((Y - cy) / 5.4) ** 2.3
    mid = (r2 <= 1) & (Z >= 32.4) & (Z < 34.0)
    put(mid, GREY_L); paint(mid & (Z < 33.0), GREY)
    r3 = np.abs((X - CX) / 3.0) ** 2.2 + np.abs((Y - cy) / 3.2) ** 2.2
    up = (r3 <= 1) & (Z >= 34.0) & (Z < 35.6)
    put(up, GREY_D); paint(up & (Z >= 35.0), GREY)
    put((DX <= .75) & (np.abs(Y - cy) <= .75) & (Z >= 35.6) & (Z < 38.0), hx("#5fc84b"))
    bm = (DX <= 2.0) & (np.abs(Y - cy) <= 2.0) & (Z >= 38.0) & (Z < 41.8)
    put(bm, LIME)
    for sx_ in (-1, 1):
        paint(bm & (np.abs(Z - 39.9) <= .8) & (np.abs(Y - cy) <= .8) & (sx_ * (X - CX) >= 1.5), LIME_P)
        paint(bm & (np.abs(Z - 39.9) <= .8) & (DX <= .8) & (sx_ * (Y - cy) >= 1.5), LIME_P)
cap()

# ---------------------------------------------------------------- finish: shading noise, export
rng = np.random.RandomState(3)
for base, alts in ((MINT, [(MINT_D, .06), (hx("#90e19c"), .28)]), (MINT_L, [(hx("#a5ecab"), .30), (hx("#8ee59b"), .12)])):
    hit = occ & (rgb == base).all(-1); r_ = rng.rand(*occ.shape); lo = 0
    for col, pr in alts:
        rgb[hit & (r_ >= lo) & (r_ < lo + pr)] = col; lo += pr
hit = occ & ((rgb == CREAM).all(-1)); r_ = rng.rand(*occ.shape); rgb[hit & (r_ < .18)] = hx("#f0cf99")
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
