"""Bake the reference picture onto the generated mesh: warp the mesh with the fitted screen-space warp, then repaint every texel the
fitted camera sees with the reference pixel behind it; texels it cannot see keep the generator's texture.
python3 -I project_bake.py ROUND_DIR REF.jpg REF_MASK.png OUT_PREFIX [texsize]
ROUND_DIR holds mesh.npz (V, UV, tex), clean.npz, warped2.npz (same order, same frame), pose_full.json. Writes OUT_PREFIX.npz (V, UV), OUT_PREFIX_tex.png,
OUT_PREFIX_front.jpg (numpy look at the fitted pose beside the reference)."""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project, splat
from PIL import Image
from scipy.spatial import cKDTree
from scipy import ndimage as ndi
rd, refp, maskp, out = sys.argv[1:5]; T = int(sys.argv[5]) if len(sys.argv) > 5 else 2048
m = np.load(f"{rd}/mesh.npz"); V, UV, tex0 = m["V"].astype(float), m["UV"].astype(float), m["tex"]
clean = np.load(f"{rd}/clean.npz")["P"].astype(float); warped = np.load(f"{rd}/warped2.npz")["P"].astype(float)
pose = json.load(open(f"{rd}/pose_full.json")); az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; box = (pose["cx"], pose["cy"], pose["s"])
ref = np.array(Image.open(refp).convert("RGB")); R = np.array(Image.open(maskp).convert("L")) > 127; S = ref.shape[0]
print("mesh bounds", V.reshape(-1, 3).min(0).round(3), V.reshape(-1, 3).max(0).round(3), "clean bounds", clean.min(0).round(3), clean.max(0).round(3))
tree = cKDTree(clean)
# drop the base: triangles whose centre is far from every kept point
cen = V.mean(1); dc, _ = tree.query(cen); keep = dc < 0.012
# drop.json in the round folder: leftovers of the picture's base by colour, low on the model: {"hue": [lo, hi], "sat": s, "below": fraction of height}
dj = os.path.join(rd, "drop.json")
if os.path.exists(dj):
    import colorsys
    dr = json.load(open(dj)); th = tex0.shape[0]; uc = UV.mean(1)
    col = tex0[np.clip(((1 - uc[:, 1]) * th).astype(int), 0, th - 1), np.clip((uc[:, 0] * th).astype(int), 0, th - 1)] / 255.0
    hsv = np.array([colorsys.rgb_to_hsv(*c) for c in col]); zlo, zhi = V[keep][..., 2].min(), V[keep][..., 2].max()
    base = (hsv[:, 0] * 360 >= dr["hue"][0]) & (hsv[:, 0] * 360 <= dr["hue"][1]) & (hsv[:, 1] >= dr["sat"]) & (cen[:, 2] < zlo + dr["below"] * (zhi - zlo))
    print("base leftovers dropped", int((keep & base).sum())); keep &= ~base
V, UV = V[keep], UV[keep]; print("triangles kept", keep.sum(), "of", len(keep))
# warp vertices with ONE smooth screen-space field (the cloud's own warp averaged per screen cell, blurred, filled outward), applied to
# every vertex by its screen position whatever its depth, so front and back move together and the mesh does not tear
from zap_splat import unproject
x0, y0, z0 = project(clean, az, el, dist, roll); x1, y1, _ = project(warped, az, el, dist, roll)
G = 256; gs = box[2] * G / S; gx0 = np.clip(((x0 * box[2] + box[0]) * G / S).astype(int), 0, G - 1); gy0 = np.clip(((-y0 * box[2] + box[1]) * G / S).astype(int), 0, G - 1)
zmin = np.full((G, G), 1e9); np.minimum.at(zmin, (gy0, gx0), z0); front = z0 <= zmin[gy0, gx0] + 0.03
acc = np.zeros((G, G, 2)); cnt = np.zeros((G, G)); np.add.at(acc, (gy0[front], gx0[front]), np.stack([x1 - x0, y1 - y0], 1)[front]); np.add.at(cnt, (gy0[front], gx0[front]), 1)
have = cnt > 0; fld = np.zeros((G, G, 2)); fld[have] = acc[have] / cnt[have][:, None]
idx = ndi.distance_transform_edt(~have, return_distances=False, return_indices=True); fld = fld[idx[0], idx[1]]
fld = np.stack([ndi.gaussian_filter(fld[..., k], 2.0) for k in range(2)], -1)
def warp_pts(Pf):
    vx, vy, vz = project(Pf, az, el, dist, roll)
    ix = np.clip((vx * box[2] + box[0]) * G / S, 0, G - 1.001); iy = np.clip((-vy * box[2] + box[1]) * G / S, 0, G - 1.001)
    dxy = np.stack([ndi.map_coordinates(fld[..., k], [iy, ix], order=1) for k in range(2)], 1)
    return unproject(vx + dxy[:, 0], vy + dxy[:, 1], vz, az, el, dist, roll)
Vw = warp_pts(V.reshape(-1, 3)).reshape(-1, 3, 3)
# strays: a triangle whose centre lands outside the picture's outline (grown 6 px) is not part of the creature as seen: drop it
cxs, cys, _ = project(Vw.mean(1), az, el, dist, roll); qx_ = np.clip(np.round(cxs * box[2] + box[0]).astype(int), 0, S - 1); qy_ = np.clip(np.round(-cys * box[2] + box[1]).astype(int), 0, S - 1)
inside = ndi.binary_dilation(R, iterations=6)[qy_, qx_]; print("strays dropped", int((~inside).sum()))
V, UV, Vw = V[inside], UV[inside], Vw[inside]
MIRROR = np.array([-1.0, 1.0, 1.0])   # the creature's left-right plane is x = 0 in the generator's frame
n0 = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); n0 /= np.linalg.norm(n0, axis=1, keepdims=True) + 1e-12
# depth and triangle-id buffers of the warped MESH at the reference resolution times SS (triangle rasteriser, nearest wins)
SS = 2; W = S * SS
def raster(Vt):
    X, Y, Z = project(Vt.reshape(-1, 3), az, el, dist, roll); X = (X * box[2] + box[0]) * SS; Y = (-Y * box[2] + box[1]) * SS
    X, Y, Z = X.reshape(-1, 3), Y.reshape(-1, 3), Z.reshape(-1, 3)
    zbuf = np.full((W, W), 1e9); idb = np.full((W, W), -1, np.int32)
    for t in range(len(Vt)):
        x0, x1 = int(max(np.floor(X[t].min()), 0)), int(min(np.ceil(X[t].max()), W - 1)); y0, y1 = int(max(np.floor(Y[t].min()), 0)), int(min(np.ceil(Y[t].max()), W - 1))
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        den = (Y[t, 1] - Y[t, 2]) * (X[t, 0] - X[t, 2]) + (X[t, 2] - X[t, 1]) * (Y[t, 0] - Y[t, 2])
        if abs(den) < 1e-12: continue
        w0 = ((Y[t, 1] - Y[t, 2]) * (gx - X[t, 2]) + (X[t, 2] - X[t, 1]) * (gy - Y[t, 2])) / den; w1 = ((Y[t, 2] - Y[t, 0]) * (gx - X[t, 2]) + (X[t, 0] - X[t, 2]) * (gy - Y[t, 2])) / den; w2 = 1 - w0 - w1
        ins = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        if not ins.any(): continue
        zz = w0 * Z[t, 0] + w1 * Z[t, 1] + w2 * Z[t, 2]; sub = zbuf[y0:y1 + 1, x0:x1 + 1]; idv = idb[y0:y1 + 1, x0:x1 + 1]; win = ins & (zz < sub)
        sub[win] = zz[win]; idv[win] = t
    return zbuf, idb, (X, Y, Z)
zbS, idS, scr = raster(Vw)
zb = ndi.minimum_filter(zbS, 3)[SS // 2::SS, SS // 2::SS]
# texture: start from the generator's, resized
tex = np.array(Image.fromarray(tex0).resize((T, T), Image.LANCZOS)).astype(np.uint8); painted = np.zeros((T, T), bool); mirrored = np.zeros((T, T), bool); through = np.zeros((T, T), bool)
n = np.cross(Vw[:, 1] - Vw[:, 0], Vw[:, 2] - Vw[:, 0]); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12
from zap_splat import cam_basis
_, _, f = cam_basis(az, el); facing = -(n @ f)
uvp = UV.copy(); uvp[..., 0] *= T; uvp[..., 1] = (1 - uvp[..., 1]) * T
flip_tested = False
for t in range(len(Vw)):
    a, b, c = uvp[t]; x0, x1 = int(np.floor(min(a[0], b[0], c[0]))), int(np.ceil(max(a[0], b[0], c[0]))); y0, y1 = int(np.floor(min(a[1], b[1], c[1]))), int(np.ceil(max(a[1], b[1], c[1])))
    x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, T - 1), min(y1, T - 1)
    if x1 < x0 or y1 < y0: continue
    gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
    den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
    if abs(den) < 1e-9: continue
    w0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den; w1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den; w2 = 1 - w0 - w1
    ins = (w0 >= -0.05) & (w1 >= -0.05) & (w2 >= -0.05)
    if not ins.any(): continue
    P3 = w0[ins][:, None] * Vw[t, 0] + w1[ins][:, None] * Vw[t, 1] + w2[ins][:, None] * Vw[t, 2]
    sx, sy, sz = project(P3, az, el, dist, roll); qx = np.round(sx * box[2] + box[0]).astype(int); qy = np.round(-sy * box[2] + box[1]).astype(int)
    ok = (qx >= 0) & (qx < S) & (qy >= 0) & (qy < S)
    vis = np.zeros(len(qx), bool); vis[ok] = (sz[ok] <= zb[qy[ok], qx[ok]] + 0.006) & R[qy[ok], qx[ok]]
    if facing[t] < 0.08: vis[:] = False
    ty, tx = (gy[ins] - 0.5).astype(int), (gx[ins] - 0.5).astype(int)
    tex[ty[vis], tx[vis]] = ref[qy[vis], qx[vis]]; painted[ty[vis], tx[vis]] = True
    rest = ~vis
    if rest.any():
        # second choice: the mirror twin of this texel, if the camera sees the twin (far side gets the near side's design)
        if -((n0[t] * MIRROR) @ f) > 0.3:
            P0 = w0[ins][:, None] * V[t, 0] + w1[ins][:, None] * V[t, 1] + w2[ins][:, None] * V[t, 2]
            mx_, my_, mz_ = project(warp_pts(P0[rest] * MIRROR), az, el, dist, roll)
            ax_ = np.round(mx_ * box[2] + box[0]).astype(int); ay_ = np.round(-my_ * box[2] + box[1]).astype(int)
            okm = (ax_ >= 0) & (ax_ < S) & (ay_ >= 0) & (ay_ < S); vm = np.zeros(len(ax_), bool)
            vm[okm] = (mz_[okm] <= zb[ay_[okm], ax_[okm]] + 0.012) & R[ay_[okm], ax_[okm]]
            ri = np.where(rest)[0][vm]; tex[ty[ri], tx[ri]] = ref[ay_[vm], ax_[vm]]; mirrored[ty[ri], tx[ri]] = True
        # third choice, faces turned away from the camera (the back of the fan): the picture straight through
        elif facing[t] < -0.3:
            okt = rest & ok; okt[okt] = R[qy[okt], qx[okt]] & (sz[okt] <= zb[qy[okt], qx[okt]] + 0.07)   # only the back of thin pieces
            tex[ty[okt], tx[okt]] = ref[qy[okt], qx[okt]]; through[ty[okt], tx[okt]] = True
print("texels repainted", int(painted.sum()), "mirror", int(mirrored.sum()), "through", int(through.sum()))
# seams: a texel just outside a painted patch takes its nearest painted neighbour (within 3 texels), so no line of old colour shows
done = painted | mirrored | through
idx = ndi.distance_transform_edt(~done, return_distances=True, return_indices=True); nearp = (idx[0] <= 3) & ~done
tex[nearp] = tex[idx[1][0][nearp], idx[1][1][nearp]]; painted |= nearp
# texels nothing reached keep the generator's colour, pulled most of the way to the nearest colour of the picture's palette
pj = os.path.join(rd, "palette.json")
if os.path.exists(pj):
    pal = np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in json.load(open(pj))], float)
    left = ~(painted | mirrored | through); c = tex[left].astype(float)
    near = pal[np.argmin(((c[:, None] - pal[None]) ** 2).sum(-1), 1)]; tex[left] = (0.25 * c + 0.75 * near).astype(np.uint8)
Image.fromarray(tex).save(out + "_tex.png"); Image.fromarray((painted * 255).astype(np.uint8)).save(out + "_seen.png")   # texels the hero picture itself painted; np.savez_compressed(out + ".npz", V=Vw, UV=UV)
# look at the fitted pose: per pixel, the nearest triangle's texel
X, Y, Z = scr; ys, xs = np.where(idS >= 0); t = idS[ys, xs]; gx, gy = xs + 0.5, ys + 0.5
den = (Y[t, 1] - Y[t, 2]) * (X[t, 0] - X[t, 2]) + (X[t, 2] - X[t, 1]) * (Y[t, 0] - Y[t, 2])
w0 = ((Y[t, 1] - Y[t, 2]) * (gx - X[t, 2]) + (X[t, 2] - X[t, 1]) * (gy - Y[t, 2])) / den; w1 = ((Y[t, 2] - Y[t, 0]) * (gx - X[t, 2]) + (X[t, 0] - X[t, 2]) * (gy - Y[t, 2])) / den; w2 = 1 - w0 - w1
uu = w0[:, None] * uvp[t, 0] + w1[:, None] * uvp[t, 1] + w2[:, None] * uvp[t, 2]
big = np.full((W, W, 3), 255, np.uint8); big[ys, xs] = tex[np.clip(uu[:, 1].astype(int), 0, T - 1), np.clip(uu[:, 0].astype(int), 0, T - 1)]
img = np.array(Image.fromarray(big).resize((S, S), Image.LANCZOS)); mk = np.array(Image.fromarray(((idS >= 0) * 255).astype(np.uint8)).resize((S, S))) > 127
refw = ref.copy(); refw[~R] = 255
print("overlap %.3f" % ((mk & R).sum() / (mk | R).sum()))
Image.fromarray(np.concatenate([refw, img], 1)).save(out + "_front.jpg", quality=90)
