"""Moop (Mossbop) authored by parts, second pass. python3 -I parts_moop.py [OUTDIR]
Grid g[x, y, z]: x = creature left-right as the front figure shows it (image x), y = depth with the face at small y, z = up. One unit = 1/28 of the body width.
The moss body is built from 2 x 2 x 2 unit blocks (14 x 14 x 10 blocks), each one flat colour, like the reference's chunky cubes; the eyes, nose, flowers, leaves and
feet are built at unit (half-block) detail, as the reference draws them. Saved as cubes.npz (occ[z_top_first, x, y], rgb) and mesh.npz (V, UV, tex) like board_voxel.py."""
import sys, os, numpy as np
OUT = sys.argv[1] if len(sys.argv) > 1 else "media/models-v2/Moop/parts2"; os.makedirs(OUT, exist_ok=True)
NX, NY, NZ = 28, 32, 35
occ = np.zeros((NX, NY, NZ), bool); col = np.zeros((NX, NY, NZ, 3), np.uint8)
H = lambda s: tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))
DARK, LOW, MAIN, FACE, LIGHT, BRIGHT = H("#3f6c1c"), H("#4f8a1a"), H("#68a812"), H("#5a9416"), H("#9fcb0c"), H("#c2dc12")
LEAF, LEAF2, LEAFD, STEM = H("#8fc40a"), H("#b2da1c"), H("#6aa608"), H("#6fa80a")
WHITE, CREAM, PUPIL, NOSE = H("#fbf6f2"), H("#f6e9dc"), H("#1b1650"), H("#a47149")
ORANGE, YELLOW, PINK, PINK2 = H("#f7a216"), H("#fbd51c"), H("#f5b6cf"), H("#f9d3e0")
def put(x, y, z, c):
    if 0 <= x < NX and 0 <= y < NY and 0 <= z < NZ: occ[x, y, z] = True; col[x, y, z] = c
rng = np.random.RandomState(11)
# ---- moss body: blocks (bx, by, bz); block (bx,by,bz) = units x 2bx.., y 2by+2.., z 3+2bz..
BW = {0: 8, 1: 11, 2: 13, 3: 14, 4: 14, 5: 14, 6: 14, 7: 14, 8: 13.4, 9: 11.6, 10: 9}     # full width in blocks of each block layer: widest lower-middle, domed top
blk = np.zeros((14, 14, 11), bool)
for bz, w in BW.items():
    for bx in range(14):
        for by in range(14):
            a, b = abs(bx - 6.5) / (w / 2), abs(by - 6.5) / (w / 2 * 0.97)
            if a ** 4 + b ** 4 <= 1: blk[bx, by, bz] = True
blk[6:8, 6:8, 10] = False                                          # the sprout hole in the top
def free(m, x, y, z): return not (0 <= x < 14 and 0 <= y < 14 and 0 <= z < 11) or not m[x, y, z]
# surface cubes step in and out by one block: drop some exposed corner blocks, add a few bumps (never on the flat face zone or the sprout rim)
orig = blk.copy()
for bz in range(3, 10):
    for bx in range(14):
        for by in range(14):
            face_zone = by <= 1 and 2 <= bx <= 11 and bz <= 6
            if orig[bx, by, bz] and not face_zone and rng.rand() < 0.16 and sum(free(orig, bx + d, by + e, bz) for d, e in ((1, 0), (-1, 0), (0, 1), (0, -1))) >= 2:
                blk[bx, by, bz] = False
for bz in range(3, 10):
    for bx in range(14):
        for by in range(1, 14):
            face_zone = by <= 1 and 2 <= bx <= 11
            if not orig[bx, by, bz] and not face_zone and rng.rand() < 0.22 and any(not free(orig, bx + d, by + e, bz) for d, e in ((1, 0), (-1, 0), (0, 1), (0, -1))) and bz < 10 and not free(orig, bx, by, bz - 1):
                blk[bx, by, bz] = True
def block_colour(bx, by, bz):
    r = rng.rand(); top = free(blk, bx, by, bz + 1); front = by == 0 and 2 <= bx <= 11 and 1 <= bz <= 6
    if bz <= 1: return DARK if r < 0.7 else LOW
    if bz == 2: return LOW if r < 0.7 else DARK
    if front: return FACE if r < 0.8 else MAIN
    if top: return BRIGHT if r < 0.45 else (LIGHT if r < 0.85 else MAIN)
    if bz <= 3: return LOW if r < 0.5 else MAIN
    if abs(bx - 6.5) > 5.4 and bz >= 4 and r < 0.5: return LIGHT                      # sunlit side bumps
    return MAIN if r < 0.5 else (LIGHT if r < 0.72 else (LOW if r < 0.9 else FACE))
for bz in range(11):
    for bx in range(14):
        for by in range(14):
            if blk[bx, by, bz]:
                c = block_colour(bx, by, bz)
                for dx in range(2):
                    for dy in range(2):
                        for dz in range(2): put(2 * bx + dx, 2 * by + 2 + dy, 3 + 2 * bz + dz, c)
# ---- feet: four short dark blocks under the body corners
for fx in (6, 17):
    for fy in (8, 20):
        for dx in range(5):
            for dy in range(4):
                for z in range(3): put(fx + dx, fy + dy, z, DARK if z < 2 else LOW)
# ---- sprout: one thin stem in the hole, a big leaf up to creature-left and a small one to creature-right, both thin
for x in (13, 14):
    for y in (15, 16):
        for z in range(21, 28): put(x, y, z, STEM)
def slab(p0, d, w, thick, wdir, steps, prof, c1, c2, rib=None):
    d = np.array(d, float); wd = np.array(wdir, float); wd /= np.linalg.norm(wd)
    for t in np.linspace(0, 1, steps):
        ctr = np.array(p0) + d * t; hw = w * prof(t)
        for s in np.linspace(-hw, hw, int(hw * 9) + 1):
            for th in np.linspace(0, thick, 4):
                p = ctr + wd * s + np.array([0, 0, th]); x, y, z = [int(np.floor(v)) for v in p]
                c = c1 if (s > hw * 0.15) else c2
                if abs(s) < 0.6 and rib: c = rib
                put(x, y, z, c)
bigprof = lambda t: min(0.3 + 1.6 * t, 1) if t < 0.85 else 0.5
slab((14, 16.5, 27), (10.5, 4.5, 7.0), 3.4, 1.0, (-0.5, 0.6, 0.6), 300, bigprof, LEAF2, LEAF, LEAFD)
slab((13, 15.5, 26.5), (-7.5, -2.0, 3.0), 3.0, 2.0, (0.3, 1.0, 0.0), 220, lambda t: min(0.4 + 1.5 * t, 1) if t < 0.85 else 0.55, LEAF2, LEAF)
# ---- face: solid raised frames, pupils, highlight, nose
def front_y(x, z):
    ys = np.nonzero(occ[x, :, z])[0]; return int(ys.min()) if len(ys) else 0
def eye(x0, z0):   # cream frame 6 x 6 one unit proud of the face, navy pupil 4 x 4 flush with it, highlight 1 unit top-left
    yf = min(front_y(x, z) for z in range(z0, z0 + 6) for x in range(x0, x0 + 6)) - 1
    for x in range(x0, x0 + 6):
        for z in range(z0, z0 + 6):
            for y in range(yf, front_y(x, z)): put(x, y, z, CREAM)
    for x in range(x0 + 1, x0 + 5):
        for z in range(z0 + 1, z0 + 5): put(x, yf, z, PUPIL)
    put(x0 + 1, yf, z0 + 4, WHITE)
eye(6, 9); eye(16, 9)
yn = front_y(13, 8) - 1
for x in (13, 14):
    for y in range(yn, front_y(x, 8)): put(x, y, 8, NOSE)
# ---- flowers: plus of 2x2 petals (2 thick) around a 2x2 centre standing proud, each cell following the surface it faces
def flower(cx, cy, cz, face, petal, centre):
    cells = [(0, 0, centre)] + [(dx, dz, petal) for dx, dz in ((-2, 0), (2, 0), (0, -2), (0, 2))]
    pts = []
    for ox, oz, c in cells:
        for a in range(2):
            for b in range(2):
                u, v = ox + a - 1, oz + b - 1
                pts.append((cx + u, cy + v, c, ox == 0 and oz == 0) if face == "up" else ((cx + u, cz + v, c, ox == 0 and oz == 0) if face in ("front", "back") else (cy + u, cz + v, c, ox == 0 and oz == 0)))
    def surf(p, q):
        if face == "up": return int(np.nonzero(occ[p, q, :25])[0].max()) + 1 if 0 <= p < NX and 0 <= q < NY and occ[p, q, :25].any() else 0
        if face == "front": return int(np.nonzero(occ[p, :, q])[0].min()) - 1 if occ[p, :, q].any() else 0
        if face == "back": return int(np.nonzero(occ[p, :, q])[0].max()) + 1 if occ[p, :, q].any() else 0
        if face == "left": return int(np.nonzero(occ[:, p, q])[0].min()) - 1 if occ[:, p, q].any() else 0
        return int(np.nonzero(occ[:, p, q])[0].max()) + 1 if occ[:, p, q].any() else 0
    out = {"up": (0, 0, 1), "front": (0, -1, 0), "back": (0, 1, 0), "left": (-1, 0, 0), "right": (1, 0, 0)}[face]
    for p, q, c, ctr in pts:
        d = surf(p, q)
        base = {"up": (p, q, d), "front": (p, d, q), "back": (p, d, q), "left": (d, p, q), "right": (d, p, q)}[face]
        for k in range(2 if ctr else 1, -8, -1):
            x, y, z = base[0] + out[0] * k, base[1] + out[1] * k, base[2] + out[2] * k
            if 0 <= x < NX and 0 <= y < NY and 0 <= z < NZ and occ[x, y, z]: break
            put(x, y, z, c)
def diag_flower(cx, cy, cz, sgn, petal, centre):
    """flower tilted 45 degrees on a shoulder: normal (sgn, 0, 1); tangent axes y and (1, 0, -sgn); each cell ray-cast in to the body, 2 thick, centre 3"""
    cells = [(0, 0, centre)] + [(dx, dz, petal) for dx, dz in ((-2, 0), (2, 0), (0, -2), (0, 2))]
    for ox, oz, c in cells:
        for a in range(2):
            for b in range(2):
                u, v = ox + a - 1, oz + b - 1; x0, y0, z0 = cx + sgn * v * 0 + v, cy + u, cz - sgn * v
                hit = None
                for k in range(14, -3, -1):
                    x, z = x0 + sgn * k, z0 + k
                    if 0 <= x < NX and 0 <= z < NZ and occ[x, y0, z]: hit = k; break
                if hit is None: continue
                for k in range(hit + 1, hit + (4 if ox == 0 and oz == 0 else 3)):
                    for ex in (0, sgn):
                        put(x0 + sgn * k + ex, y0, z0 + k, c)
flower(14, 0, 19, "front", WHITE, ORANGE)       # top-front, centre-left of the brow
flower(23, 0, 19, "front", PINK, ORANGE)           # creature-left shoulder
flower(4, 0, 19, "front", PINK, ORANGE)           # creature-right shoulder, with a white one below and in front
flower(0, 9, 14, "left", WHITE, YELLOW)
flower(8, 17, 0, "up", PINK2, ORANGE)           # back-left pale cluster
flower(14, 0, 17, "back", YELLOW, ORANGE)       # back
flower(0, 23, 17, "left", WHITE, YELLOW)
# ---- export
N = NZ
O = np.transpose(occ, (2, 0, 1))[::-1].copy(); R = np.transpose(col, (2, 0, 1, 3))[::-1].copy()   # [z_top_first, x, y]
np.savez_compressed(f"{OUT}/cubes.npz", occ=O, rgb=R)
wx, wy = NX, NY; rgb = R; occ2 = O
cols, inv = np.unique(rgb[occ2].astype(np.uint8), axis=0, return_inverse=True); tw = 64; th = (len(cols) + tw - 1) // tw; tex = np.zeros((th, tw, 3), np.uint8); tex.reshape(-1, 3)[:len(cols)] = cols
cid = np.full(occ2.shape, -1); cid[occ2] = inv; P = np.pad(occ2, 1); tris, uvs = [], []
D = [((0, 0, 1), [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)]), ((0, 0, -1), [(0, 0, 0), (0, 1, 0), (1, 1, 0), (1, 0, 0)]), ((1, 0, 0), [(1, 0, 0), (1, 1, 0), (1, 1, 1), (1, 0, 1)]),
     ((-1, 0, 0), [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)]), ((0, 1, 0), [(0, 1, 0), (0, 1, 1), (1, 1, 1), (1, 1, 0)]), ((0, -1, 0), [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)])]
s = 1.0 / N
for z, x, y in np.argwhere(occ2):
    for (dx, dy, dz), q in D:
        if P[z - dz + 1, x + dx + 1, y + dy + 1]: continue
        w = [((x + a) * s - wx * s / 2, (y + b) * s - wy * s / 2, (N - 1 - z + c) * s) for a, b, c in q]; c = cid[z, x, y]; uv = ((c % tw + 0.5) / tw, 1 - (c // tw + 0.5) / th)
        tris += [[w[0], w[1], w[2]], [w[0], w[2], w[3]]]; uvs += [[uv] * 3, [uv] * 3]
np.savez_compressed(f"{OUT}/mesh.npz", V=np.array(tris), UV=np.array(uvs), tex=tex)
print("cubes", int(occ.sum()), "colours", len(cols), "tris", len(tris))
