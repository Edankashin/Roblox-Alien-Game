"""Software cube renderer: painter's algorithm, per-face lighting + AO. render(cubes, pal_rgb, az, el, persp, size)"""
import numpy as np, math
from PIL import Image, ImageDraw
NORMALS = np.array([[1,0,0],[-1,0,0],[0,1,0],[0,-1,0],[0,0,1],[0,0,-1]])
# face quads (corner offsets) per normal, in world coords X=i, Y=-k, Z=j  (we convert cubes first)
def face_corners(n):
    ax = int(np.nonzero(n)[0][0]); s = n[ax]
    o = [a for a in range(3) if a != ax]
    pts = []
    for (u, v) in ((0,0),(1,0),(1,1),(0,1)):
        p = [0,0,0]; p[ax] = 1 if s > 0 else 0; p[o[0]] = u; p[o[1]] = v; pts.append(p)
    return np.array(pts, float)
CORN = [face_corners(n) for n in NORMALS]
def exterior_faces(cu):
    """cu: Nx3 world integer cells (X,Y,Z). returns list of (cellidx, normalidx) and occupancy set"""
    occ = set(map(tuple, cu.tolist()))
    f = []
    for ci, p in enumerate(cu.tolist()):
        for ni, n in enumerate(NORMALS.tolist()):
            if (p[0]+n[0], p[1]+n[1], p[2]+n[2]) not in occ: f.append((ci, ni))
    return f, occ
def to_world(cubes):
    # cubes cols: i, j(up), k(toward viewer), colour -> X=i, Y=-k, Z=j
    return np.stack([cubes[:,0], -cubes[:,2], cubes[:,1]], 1), cubes[:,3]
def ao_value(occ, p, n, rad=2):
    ax = int(np.nonzero(n)[0][0]); o = [a for a in range(3) if a != ax]
    cnt = 0; tot = 0
    base = [p[0]+n[0], p[1]+n[1], p[2]+n[2]]
    for a in range(-rad, rad+1):
        for b in range(-rad, rad+1):
            if a == 0 and b == 0: continue
            q = list(base); q[o[0]] += a; q[o[1]] += b
            w = 1.0/(abs(a)+abs(b))
            tot += w
            if tuple(q) in occ: cnt += w
    return cnt/tot
FACE_BRIGHT = {(1,0,0):0.80,(-1,0,0):0.95,(0,1,0):0.70,(0,-1,0):1.04,(0,0,1):1.12,(0,0,-1):0.6}
def shade(n, ao, aostr=0.10, **kw):
    return FACE_BRIGHT[tuple(int(v) for v in n)]*(1 - aostr*ao)
EDGE = 0.80
STRIP = 0.0
def render(cubes, pal, az=0, el=8, persp=0, size=1024, ss=2, frame=None, jitter=0.03, seed=1, bg=None, **lk):
    cu, col = to_world(cubes)
    faces, occ = exterior_faces(cu)
    A, E = math.radians(az), math.radians(el)
    ctr = (cu.min(0)+cu.max(0)+1)/2.0
    dvec = np.array([math.sin(A)*math.cos(E), -math.cos(A)*math.cos(E), math.sin(E)])
    fwd = -dvec; up = np.array([0,0,1.0]); right = np.cross(fwd, up); right /= np.linalg.norm(right); up2 = np.cross(right, fwd)
    rng = np.random.default_rng(seed); jit = 1 + rng.uniform(-jitter, jitter, len(cu))
    polys = []
    cam_d = float(np.linalg.norm(cu.max(0)-cu.min(0)))*(persp if persp else 1)*2.2
    camp = ctr + dvec*cam_d
    for ci, ni in faces:
        n = NORMALS[ni]
        corn = CORN[ni] + cu[ci]
        fc = corn.mean(0)
        if persp:
            if (camp-fc)@n <= 0: continue
        else:
            if dvec@n <= 1e-6: continue
        rel = corn-ctr
        if persp:
            vv = corn-camp; z = vv@fwd; sx = (vv@right)/z; sy = (vv@up2)/z; depth = z
            pts = np.stack([sx, sy], 1)*cam_d; depth = float(((fc-camp)@fwd))
        else:
            pts = np.stack([rel@right, rel@up2], 1); depth = float((fc-ctr)@dvec)  # larger = closer
            depth = -depth
        ao = ao_value(occ, cu[ci].tolist(), n)
        sh = shade(n, ao, **lk)*jit[ci]
        polys.append((depth, pts, ni, sh, int(col[ci])))
    allp = np.concatenate([p[1] for p in polys])
    if frame is None:
        mn, mx = allp.min(0), allp.max(0)
    else: mn, mx = frame
    sc = size*ss*0.92/max(mx[1]-mn[1], mx[0]-mn[0]); cen = (mn+mx)/2
    W = size*ss
    img = Image.new("RGBA", (W, W), (255,255,255,0) if bg is None else bg+(255,))
    d = ImageDraw.Draw(img)
    polys.sort(key=lambda p: -p[0])
    warm = np.array([1.0, 0.975, 0.93])
    for depth, pts, ni, sh, ci in polys:
        rgb = np.clip(pal[ci]*sh*warm, 0, 255)
        xy = [(W/2+(p[0]-cen[0])*sc, W/2-(p[1]-cen[1])*sc) for p in pts]
        d.polygon(xy, fill=tuple(int(v) for v in rgb)+(255,), outline=tuple(int(v*EDGE) for v in rgb)+(255,))
        if STRIP and ni == 3:  # front face: light upper strip, dark lower strip (reads as top-face highlight and contact shadow)
            (x0_, y0_), (x1_, y1_), (x2_, y2_), (x3_, y3_) = xy   # corners: (0,0)(1,0)(1,1)(0,1) in (X,Z) -> y goes up on screen
            lerp = lambda a, b, t: (a[0]+(b[0]-a[0])*t, a[1]+(b[1]-a[1])*t)
            top0, top1 = xy[3], xy[2]; bot0, bot1 = xy[0], xy[1]
            t = STRIP
            d.polygon([top0, top1, lerp(xy[2], xy[1], t), lerp(xy[3], xy[0], t)], fill=tuple(int(min(255, v*1.16)) for v in rgb)+(255,))
            d.polygon([bot0, bot1, lerp(xy[1], xy[2], t*0.8), lerp(xy[0], xy[3], t*0.8)], fill=tuple(int(v*0.84) for v in rgb)+(255,))
    img = img.resize((size, size), Image.LANCZOS)
    return img, (mn, mx)
