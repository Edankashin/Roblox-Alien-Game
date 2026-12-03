"""round 15 step 2-4: paint the UNBENT mesh's texture (no vertex moves).
 1 hero picture, texel by texel, only where picture and model agree on colour class (piecewise sampling shift per 32 px tile, 5 px class search)
 2 explicit features (eye, bolts, chest plate) pasted from the picture scaled to the model's own blobs, mirrored to the far side
 3 back view texels from the Back figure (palette snap + 3x3 mode filter), 4 mirror twin for the rest of the far flank.
python3 -I unbent_paint.py OUT_PREFIX    writes OUT_PREFIX_tex.png, _mask.png, _hero_mask.png, _stats.json"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, time
from scipy.spatial import cKDTree
from unbent_common import *
out = sys.argv[1]; OPT = dict(a.split("=") for a in sys.argv[2:])
TILE, MAXS = 32, 6; t0 = time.time()
V, UV = load_mesh(); tb = texel_table(); tex0 = np.array(Image.open(SCR + "/tex2048.png")); ty, tx, P, N = tb["ty"].astype(int), tb["tx"].astype(int), tb["P"].astype(np.float64), tb["N"].astype(np.float64); n = len(ty)
col0 = tex0[ty, tx]; tcl = classify(col0); newc = col0.copy(); src = np.zeros(n, np.int8)
pj = json.load(open(R15 + "/hero_pose.json")); pic = load_hero(); H, W = pic.shape[:2]; rgb = pic[..., :3]; alpha = pic[..., 3] > 127; ale = ndi.binary_erosion(alpha, iterations=2)
pcl = classify(rgb).astype(np.int8); pcl[~alpha] = -1
zb, tid, B0, B1 = raster(V, pj, W, H); m = tid >= 0; mimg = shade(tid, B0, B1, UV, tex0); mcl = classify(mimg).astype(np.int8); mcl[~m] = -1
zbf = ndi.minimum_filter(zb, 3)
x, y, z = project(P, pj["az"], pj["el"], pj["dist"], pj["roll"]); px = np.round(x * pj["s"] + pj["cx"]).astype(int); py = np.round(-y * pj["s"] + pj["cy"]).astype(int)
inb = (px >= 0) & (px < W) & (py >= 0) & (py < H); pxc, pyc = np.clip(px, 0, W - 1), np.clip(py, 0, H - 1)
fac = facing(N, pj["az"], pj["el"]); vis = inb & (z <= zbf[pyc, pxc] + 0.01) & (fac > 0.35)
print("texels", n, "hero visible", int(vis.sum()), round(time.time() - t0), flush=True)
# ---- 1 hero picture with piecewise sampling shift
ph, pw = -(-H // TILE) * TILE, -(-W // TILE) * TILE; pp = np.full((ph + 2 * MAXS, pw + 2 * MAXS), -1, np.int8); pp[MAXS:MAXS + H, MAXS:MAXS + W] = pcl
mp = np.full((ph, pw), -1, np.int8); mp[:H, :W] = mcl; wg = (1 + 2 * (mp != 0)) * (mp >= 0); gh, gw = ph // TILE, pw // TILE
def tsum(a): return a.reshape(gh, TILE, gw, TILE).sum((1, 3))
base = None; best = np.full((gh, gw), -1.0); bs = np.zeros((gh, gw, 2)); sc0 = None
for dy in range(-MAXS, MAXS + 1):
    for dx in range(-MAXS, MAXS + 1):
        sh = pp[MAXS + dy:MAXS + dy + ph, MAXS + dx:MAXS + dx + pw]; a = tsum(((sh == mp) & (mp >= 0)) * wg)
        if dx == 0 and dy == 0: sc0 = a
        up = a > best; best[up] = a[up]; bs[up] = (dx, dy)
tw = tsum(wg.astype(float)); good = tw > 0.15 * TILE * TILE; gain = (best - sc0) > 0.03 * np.maximum(tw, 1); bs[~(good & gain)] = 0
sf = np.zeros((gh, gw, 2))
for k in range(2): sf[..., k] = ndi.median_filter(bs[..., k], 3, mode="nearest")
print("tiles with a shift", int(((bs != 0).any(-1)).sum()), "of", int(good.sum()), "median |shift|", float(np.median(np.abs(bs[good])) if good.any() else 0))
cyy, cxx = (np.arange(H) + 0.5) / TILE - 0.5, (np.arange(W) + 0.5) / TILE - 0.5; gy_, gx_ = np.meshgrid(cyy, cxx, indexing="ij")
shx = ndi.map_coordinates(sf[..., 0], [gy_, gx_], order=1, mode="nearest"); shy = ndi.map_coordinates(sf[..., 1], [gy_, gx_], order=1, mode="nearest")
sx = np.round(px + shx[pyc, pxc]).astype(int); sy = np.round(py + shy[pyc, pxc]).astype(int)
offs = sorted([(dx, dy) for dx in range(-2, 3) for dy in range(-2, 3)], key=lambda o: o[0] ** 2 + o[1] ** 2)
found = np.zeros(n, bool); qx_, qy_ = np.zeros(n, int), np.zeros(n, int)
pint = pcl.copy(); pint[(ndi.maximum_filter(pcl, 3) != ndi.minimum_filter(pcl, 3))] = -2   # interior pixels only: no antialiased fringe colours
for cl_ in (pint, pcl):
    for dx, dy in offs:
        qx, qy = sx + dx, sy + dy; ok = vis & ~found & (qx >= 0) & (qx < W) & (qy >= 0) & (qy < H); ok[ok] = ale[qy[ok], qx[ok]] & (cl_[qy[ok], qx[ok]] == tcl[ok]); qx_[ok], qy_[ok] = qx[ok], qy[ok]; found |= ok
newc[found] = rgb[qy_[found], qx_[found]]; src[found] = 1; st = dict(hero_visible=int(vis.sum()), hero_painted=int(found.sum()), hero_share=float(found.sum() / max(vis.sum(), 1)))
print("1 hero picture: painted", st["hero_painted"], "of", st["hero_visible"], "= %.3f" % st["hero_share"], round(time.time() - t0), flush=True)
# ---- 2 explicit features
def comps(cm, cls, amin):
    lab, k = ndi.label(cm == cls); res = []
    for i in range(1, k + 1):
        msk = lab == i; a = int(msk.sum())
        if a < amin: continue
        ys, xs = np.where(msk); res.append(dict(msk=msk, area=a, cx=xs.mean(), cy=ys.mean(), x0=xs.min(), x1=xs.max() + 1, y0=ys.min(), y1=ys.max() + 1))
    return res
def holes(msk): return int(ndi.binary_fill_holes(msk).sum() - msk.sum())
def isbolt(c): w, h = c["x1"] - c["x0"], c["y1"] - c["y0"]; return 250 < c["area"] < 4000 and 0.65 < w / h < 1.5 and c["area"] > 0.45 * w * h and holes(c["msk"]) > 8
pairs = []   # (name, model comp, picture comp, expand, allowed classes or None)
def opened(cm, cls): return np.where(ndi.binary_opening(cm == cls, iterations=1), cls, -1)
pe = sorted(comps(opened(pcl, 3), 3, 60), key=lambda c: -c["area"]); me = comps(opened(mcl, 3), 3, 20)
print("green blobs picture", [(int(c["cx"]), int(c["cy"]), c["area"]) for c in pe[:4]], "model", [(int(c["cx"]), int(c["cy"]), c["area"]) for c in me[:6]])
if pe and me: pairs.append(("eye", min(me, key=lambda c: (c["cx"] - pe[0]["cx"]) ** 2 + (c["cy"] - pe[0]["cy"]) ** 2), pe[0], 2.3, None))
pb = [c for c in comps(pcl, 2, 250) if isbolt(c)]; mb = [c for c in comps(mcl, 2, 250) if isbolt(c)]
for c in mb:
    d = [(c["cx"] - q["cx"]) ** 2 + (c["cy"] - q["cy"]) ** 2 for q in pb]
    if pb and min(d) < 80 ** 2: pairs.append(("bolt", c, pb[int(np.argmin(d))], 1.35, None))
pw_ = [c for c in comps(pcl, 2, 3000) if not isbolt(c)]; mw_ = [c for c in comps(mcl, 2, 1500) if not isbolt(c)]
if pw_ and mw_:
    pc_ = max(pw_, key=lambda c: c["area"]); mc_ = max(mw_, key=lambda c: c["area"]); pairs.append(("plate", mc_, pc_, 1.0, (0, 2, 4)))
print("feature pairs:", [(a, int(b["cx"]), int(b["cy"]), int(c["cx"]), int(c["cy"]), int(b["area"]), int(c["area"])) for a, b, c, _, _ in pairs])
fpaint = np.zeros(n, bool)
for name, mc, pc, ex, allow in pairs:
    mw, mh = (mc["x1"] - mc["x0"]), (mc["y1"] - mc["y0"]); pw2, ph2 = (pc["x1"] - pc["x0"]), (pc["y1"] - pc["y0"])
    if name == "plate": reg = ndi.binary_dilation(mc["msk"], iterations=3)
    else:
        reg = np.zeros((H, W), bool); reg[int(mc["cy"] - mh * ex / 2):int(mc["cy"] + mh * ex / 2) + 1, int(mc["cx"] - mw * ex / 2):int(mc["cx"] + mw * ex / 2) + 1] = True
    sel = vis & reg[pyc, pxc] & ~fpaint
    qx = np.round(pc["cx"] + (px - mc["cx"]) * pw2 / mw).astype(int); qy = np.round(pc["cy"] + (py - mc["cy"]) * ph2 / mh).astype(int)
    ok = sel & (qx >= 0) & (qx < W) & (qy >= 0) & (qy < H); ok[ok] = ale[qy[ok], qx[ok]]
    if allow is not None: ok[ok] = np.isin(pcl[qy[ok], qx[ok]], allow)
    newc[ok] = rgb[qy[ok], qx[ok]]; src[ok] = 2; fpaint |= ok; print("  ", name, "texels", int(ok.sum()))
# mirror of the features to the far side: x -> -x, twin within 0.012 and similar normal
MIR = np.array([-1.0, 1.0, 1.0])
def mirror_from(source_mask, target_mask, code, thr=0.012):
    if not source_mask.any() or not target_mask.any(): return 0
    tree = cKDTree(P[source_mask]); ti = np.where(target_mask)[0]; d, j = tree.query(P[ti] * MIR); si = np.where(source_mask)[0][j]
    ok = (d < thr) & (np.einsum("ij,ij->i", N[ti], N[si] * MIR) > 0.5); newc[ti[ok]] = newc[si[ok]]; src[ti[ok]] = code; return int(ok.sum())
k = mirror_from(src == 2, (src == 0) & ~vis, 5); print("2 features mirrored to the far side", k, round(time.time() - t0), flush=True)
# ---- 4 back figure
fit = json.load(open(R15 + "/turn_fit.json")); pal = np.load(SCR + "/pal.npy"); palc = np.load(SCR + "/palc.npy")
def snap_figure(name):
    im = np.array(Image.open(f"{R14}/turn_{name}.png")); fig, msk = im[..., :3], im[..., 3] > 127; h, w = msk.shape
    dd = ((fig.reshape(-1, 1, 3).astype(np.float32) - pal[None]) ** 2).sum(-1); dd[:, palc == 4] = 1e9   # the back figure has no black: dark outline pixels stay teal
    idx = np.argmin(dd, 1).reshape(h, w)
    cnt = np.stack([ndi.uniform_filter((idx == i).astype(np.float32), 3) for i in range(len(pal))]); idx = np.argmax(cnt, 0)
    return pal[idx].astype(np.uint8), ndi.binary_erosion(msk, iterations=3)
def paint_from(name, dotmin, region, code):
    r = fit[name]; fig, msk = snap_figure(name); h, w = msk.shape; cam = dict(az=r["az"], el=r["el"], s=r["s"], cx=r["ox"], cy=r["oy"])
    zb2, _, _, _ = raster(V, cam, w, h); zb2 = ndi.minimum_filter(zb2, 3); xx, yy, zz = project(P, r["az"], r["el"]); qx = np.floor(xx * r["s"] + r["ox"]).astype(int); qy = np.floor(-yy * r["s"] + r["oy"]).astype(int)
    ok = region & (facing(N, r["az"], r["el"]) > dotmin) & (qx >= 0) & (qx < w) & (qy >= 0) & (qy < h); ok[ok] = (zz[ok] <= zb2[qy[ok], qx[ok]] + 0.012) & msk[qy[ok], qx[ok]]
    newc[ok] = fig[qy[ok], qx[ok]]; src[ok] = code; return int(ok.sum()), r["iou"]
cnt_b, iou_b = paint_from("back", 0.4, (src == 0) & ~vis, 3); print("4 back figure: texels", cnt_b, "silhouette overlap %.3f" % iou_b, round(time.time() - t0), flush=True)
# ---- mirror twin for the rest of the far flank
k2 = mirror_from(np.isin(src, [1, 2]), (src == 0) & ~vis, 4, 0.015); print("mirror twin for the far flank", k2, flush=True)
# the sheet's plates are clean white; the hero picture shades them grey: lift white-class pictures colours toward white, keep a third of the shading
wl = np.isin(src, [1, 2]) & (classify(newc) == 2); newc[wl] = (0.4 * newc[wl] + 0.6 * np.array([238, 242, 245])).astype(np.uint8)
# ---- write texture: fill the gutters (texels no triangle owns) from the nearest owned texel within 4 px
tex = tex0.copy(); tex[ty, tx] = newc; cov = np.zeros((T, T), bool); cov[ty, tx] = True
d, ind = ndi.distance_transform_edt(~cov, return_indices=True); g = (~cov) & (d <= 4); tex[g] = tex[ind[0][g], ind[1][g]]
Image.fromarray(tex).save(out + "_tex.png")
code_rgb = np.array([[90, 90, 90], [60, 200, 90], [230, 60, 60], [60, 110, 255], [250, 210, 40], [230, 60, 200]], np.uint8); mk = np.full((T, T, 3), 30, np.uint8); mk[ty, tx] = code_rgb[src]; Image.fromarray(mk).save(out + "_mask.png")
hm = np.full((H, W, 3), 255, np.uint8); hm[pyc[vis], pxc[vis]] = code_rgb[src[vis]]; Image.fromarray(hm).save(out + "_hero_mask.png")
st.update(feature_texels=int((src == 2).sum()), feature_mirror=k, back_texels=cnt_b, back_iou=iou_b, mirror_flank=k2, unpainted=int((src == 0).sum()), total=n, by_src={str(i): int((src == i).sum()) for i in range(6)})
json.dump(st, open(out + "_stats.json", "w"), indent=1); print(st, round(time.time() - t0))
