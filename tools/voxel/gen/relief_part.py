"""Replace a thin part of a baked model (legs, antennae) with a relief cut straight from the reference: the part's pixels inside BOX become
a slab of DEPTH model units at the depth the old part had, textured with the picture on both faces and its edge colour on the sides.
python3 -I relief_part.py ROUND_DIR REF.jpg REF_MASK.png BAKE_PREFIX x0,y0,x1,y1 [depth=0.035] [cell=3]
Reads BAKE_PREFIX.npz / _tex.png (from project_bake.py), rewrites them (the texture grows a strip at the bottom) and writes BAKE_PREFIX_front.jpg."""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project, unproject
from PIL import Image
from scipy import ndimage as ndi
rd, refp, maskp, pre, boxs = sys.argv[1:6]; depth = float(sys.argv[6]) if len(sys.argv) > 6 else 0.035; cell = int(sys.argv[7]) if len(sys.argv) > 7 else 3
bx0, by0, bx1, by1 = [int(v) for v in boxs.split(",")]
pose = json.load(open(f"{rd}/pose_full.json")); az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; cx, cy, sc = pose["cx"], pose["cy"], pose["s"]
ref = np.array(Image.open(refp).convert("RGB")); R = np.array(Image.open(maskp).convert("L")) > 127
d = np.load(pre + ".npz"); V, UV = d["V"], d["UV"]; tex = np.array(Image.open(pre + "_tex.png").convert("RGB")); T = tex.shape[1]
# old triangles of the part: the centre projects inside the box
x, y, z = project(V.reshape(-1, 3), az, el, dist, roll); px = (x * sc + cx).reshape(-1, 3); py = (-y * sc + cy).reshape(-1, 3); zz = z.reshape(-1, 3)
inbox = (px.mean(1) >= bx0) & (px.mean(1) <= bx1) & (py.mean(1) >= by0) & (py.mean(1) <= by1)   # by centre, so shards that poke out go too
print("old triangles removed", int(inbox.sum()))
part = np.zeros_like(R); part[by0:by1, bx0:bx1] = R[by0:by1, bx0:bx1]
lab, n = ndi.label(part); newV, newUV = [], []
strip_h = int(np.ceil((by1 - by0) * 2.0)) + 8; strip = np.zeros((strip_h, T, 3), np.uint8); S2 = 2.0   # the box at 2x in the strip
crop = np.array(Image.fromarray(ref[by0:by1, bx0:bx1]).resize((int((bx1 - bx0) * S2), int((by1 - by0) * S2)), Image.NEAREST)); strip[4:4 + crop.shape[0], 4:4 + crop.shape[1]] = crop
Hn = tex.shape[0] + strip_h
def uv_of(sx, sy): return [(4 + (sx - bx0) * S2) / T, 1 - (tex.shape[0] + 4 + (sy - by0) * S2) / Hn]
# depth per blob: the median depth of the old triangles under it; a blob with none borrows the depth of the nearest blob that has some
blobs = []
for k in range(1, n + 1):
    m = lab == k
    if m.sum() < 60: continue
    ys, xs = np.where(m); sel = inbox & (px.mean(1) >= xs.min()) & (px.mean(1) <= xs.max()) & (py.mean(1) >= ys.min()) & (py.mean(1) <= ys.max())
    blobs.append([m, ys, xs, float(np.median(zz[sel])) if sel.sum() > 20 else None, (xs.mean(), ys.mean())])
known = [bl for bl in blobs if bl[3] is not None]
for bl in blobs:
    if bl[3] is None:
        bl[3] = min(known, key=lambda o: (o[4][0] - bl[4][0]) ** 2 + (o[4][1] - bl[4][1]) ** 2)[3] if known else float(np.median(zz[inbox])) if inbox.any() else 0.0
for m, ys, xs, z0, _ in blobs:
    print("blob", int(m.sum()), "px at depth %.3f" % z0)
    for gy in range(ys.min(), ys.max() + 1, cell):
        for gx in range(xs.min(), xs.max() + 1, cell):
            if not m[min(gy + cell // 2, R.shape[0] - 1), min(gx + cell // 2, R.shape[1] - 1)]: continue
            c = [(gx, gy), (gx + cell, gy), (gx + cell, gy + cell), (gx, gy + cell)]
            def P(sx, sy, zq): return unproject(np.array([(sx - cx) / sc]), np.array([-(sy - cy) / sc]), np.array([zq]), az, el, dist, roll)[0]
            f = [P(a, b, z0 - depth / 2) for a, b in c]; bk = [P(a, b, z0 + depth / 2) for a, b in c]; uv = [uv_of(a, b) for a, b in c]
            quads = [(f, uv), (bk[::-1], uv[::-1])]
            for e in range(4):   # side walls where the neighbour cell is empty
                a, b = c[e], c[(e + 1) % 4]; nx, ny = gx + cell // 2 + (b[1] - a[1] and (1 if e == 1 else -1) * cell), gy + cell // 2 + (b[0] - a[0] and (1 if e == 2 else -1) * cell)
                if 0 <= ny < R.shape[0] and 0 <= nx < R.shape[1] and m[ny, nx]: continue
                quads.append(([f[(e + 1) % 4], f[e], bk[e], bk[(e + 1) % 4]], [uv[(e + 1) % 4], uv[e], uv[e], uv[(e + 1) % 4]]))
            for q, u in quads:
                newV += [[q[0], q[1], q[2]], [q[0], q[2], q[3]]]; newUV += [[u[0], u[1], u[2]], [u[0], u[2], u[3]]]
UVk = UV[~inbox].copy(); UVk[..., 1] = 1 - (1 - UVk[..., 1]) * tex.shape[0] / Hn
V2 = np.concatenate([V[~inbox], np.array(newV)]); UV2 = np.concatenate([UVk, np.array(newUV)])
Image.fromarray(np.concatenate([tex, strip], 0)).save(pre + "_tex.png"); np.savez_compressed(pre + ".npz", V=V2, UV=UV2)
print("relief triangles added", len(newV), "total", len(V2))
