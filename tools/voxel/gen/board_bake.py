"""Repaint a generated mesh's texture from the concept board's own figures, from all sides.
[SRC=multi3] [DST=bake3] python3 -I board_bake.py ID [texsize]   (SRC: folder holding m.npz, default multi1; DST default bake1; FRONT=az overrides the detected facing)
Reads media/models-v2/ID/multi1/m.npz (V (n,3,3), UV (n,3,2), tex; Z up) and media/models-v2/ID/board1/gen_{front,right,back,left}.png + hero.png.
Writes media/models-v2/ID/bake1/: baked.npz (V, UV, tex after ground-disc removal), baked_tex.png, stats.json, ID_bake_views.jpg (figures on top, UNLIT baked model below,
columns front/right/back/left/hero) and ID_bake_debug.jpg (mesh silhouette in red, fitted figure in green, before and after the warp).
Steps: 1) facing.py gives the front azimuth, right = +90, back = +180, left = +270 (side figures tried both ways, better kept), hero fitted by search around front+35, el 10..30.
2) each figure is fitted to the model's silhouette (scale + offset by hill-climb on overlap), then warped smoothly (demons, FIGURE moves, mesh does not).
3) every texel gets its 3D position and normal, is tested for visibility in each view (triangle-id buffer), skipped when seen too edge-on (< ~25 deg of facing),
and takes the facing-weighted figure colour. 4) hero overrides where it sees a texel well and its overlap is good. 5) unpainted texels next to painted ones take the nearest
painted neighbour (seams); texels no view sees keep the generator colour."""
import sys, os, json, subprocess, numpy as np, cv2
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from zap_splat import project
from PIL import Image
from scipy import ndimage as ndi

ID = sys.argv[1]; ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
D = os.path.join(ROOT, "media", "models-v2", ID); SRC = os.environ.get("SRC", "multi1"); OUT = os.path.join(D, os.environ.get("DST", "bake1")); os.makedirs(OUT, exist_ok=True)
W = 1024            # canvas for fitting and painting
FIT = 256           # canvas for fitting search
MINFACE = np.sin(np.radians(25))   # n . (-view) below this = seen edge-on, skipped

# ---------------- mesh, disc removal
m = np.load(os.path.join(D, SRC, "m.npz")); V = m["V"].astype(float); UV = m["UV"].astype(float); tex0 = m["tex"][..., :3]
def remove_disc(V, UV, tex):
    z = V[..., 2]; zr = np.ptp(V[..., 2]); lo = z.min()
    TH, TW = tex.shape[:2]; c = tex[np.clip(((1 - UV[..., 1].mean(1)) * TH).astype(int), 0, TH - 1), np.clip((UV[..., 0].mean(1) * TW).astype(int), 0, TW - 1)].astype(float)
    sat = c.max(1) - c.min(1)
    n = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12
    cand = (z.max(1) < lo + 0.03 * zr) & (np.ptp(z, 1) < 0.01 * zr) & (np.abs(n[:, 2]) > 0.9) & (sat < 40)
    # a real ground plane (the generator sometimes adds a coloured square or ring under the feet): flat, at the very bottom, and a large share of all area
    ar = np.linalg.norm(np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]), axis=1) / 2
    plane = (z.mean(1) < lo + 0.03 * zr) & (np.abs(n[:, 2]) > 0.95)
    if ar[plane].sum() > 0.10 * ar.sum(): cand |= plane
    return ~cand
keep = remove_disc(V, UV, tex0); removed = int((~keep).sum()); V, UV = V[keep], UV[keep]
tex0 = tex0 if True else tex0
T = int(sys.argv[2]) if len(sys.argv) > 2 else tex0.shape[0]
tex0 = np.asarray(Image.fromarray(tex0).resize((T, T), Image.LANCZOS)) if tex0.shape[0] != T else tex0
nT = len(V); P = V.reshape(-1, 3)
ctr = (P.min(0) + P.max(0)) / 2; size = np.ptp(P, 0).max()
N = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12

def cam(az, el, w, fit=None):
    """pixel coords (n,3,2) and depth (n,3) of all triangles on a w x w canvas. fit = (s_mult, tx, ty) extra similarity."""
    X, Y, Z = project(P - ctr, az, el); s = w * 0.9 / size
    return (X * s + w / 2).reshape(-1, 3), (-Y * s + w / 2).reshape(-1, 3), Z.reshape(-1, 3)
def idbuf(az, el, w):
    X, Y, Z = cam(az, el, w); ids = np.zeros((w, w), np.int32); zc = Z.mean(1)
    for t in np.argsort(-zc):
        pts = (np.stack([X[t], Y[t]], 1) * 16).astype(np.int32)
        cv2.fillConvexPoly(ids, pts, int(t) + 1, lineType=cv2.LINE_8, shift=4)
    return ids - 1, (X, Y, Z)
def silhouette(az, el, w):
    X, Y, Z = cam(az, el, w); im = np.zeros((w, w), np.uint8)
    for t in range(nT): cv2.fillConvexPoly(im, (np.stack([X[t], Y[t]], 1) * 16).astype(np.int32), 255, shift=4)
    return im > 0

# ---------------- figure handling
def load_fig(f):
    a = np.asarray(Image.open(f).convert("RGBA")); return a
def fit_affine(fig_alpha, sil, iters=300):
    """uniform scale + offset taking figure canvas coords -> mesh canvas; fig_alpha, sil bool (FIT x FIT); figure is first placed at its own centred size."""
    ys, xs = np.where(sil); ys2, xs2 = np.where(fig_alpha)
    s0 = np.sqrt(sil.sum() / max(fig_alpha.sum(), 1)); cm = np.array([xs.mean(), ys.mean()]); cf = np.array([xs2.mean(), ys2.mean()])
    prm = np.array([s0, cm[0] - s0 * cf[0], cm[1] - s0 * cf[1]]); fa = fig_alpha.astype(np.float32)
    def iou(p):
        M = np.array([[p[0], 0, p[1]], [0, p[0], p[2]]], np.float32); w = cv2.warpAffine(fa, M, (FIT, FIT)) > 0.5
        return (w & sil).sum() / max((w | sil).sum(), 1)
    best = iou(prm); step = np.array([0.05, 6.0, 6.0])
    for i in range(iters):
        imp = False
        for k in range(3):
            for sg in (1, -1):
                q = prm.copy(); q[k] += sg * step[k]; v = iou(q)
                if v > best + 1e-5: best, prm, imp = v, q, True
        if not imp:
            step *= 0.5
            if step[1] < 0.05: break
    return prm, best
def demons(mov, fix, iters=200, sig=5.0, cap=0.06):
    """flow (2,H,W) in FIT px such that mov sampled at x+flow matches fix. smooth."""
    f = cv2.GaussianBlur(fix.astype(np.float32), (0, 0), 2); m0 = cv2.GaussianBlur(mov.astype(np.float32), (0, 0), 2)
    h, w = f.shape; gy, gx = np.mgrid[0:h, 0:w].astype(np.float32); u = np.zeros((2, h, w), np.float32)
    for i in range(iters):
        mw = cv2.remap(m0, gx + u[0], gy + u[1], cv2.INTER_LINEAR, borderValue=0)
        d = f - mw; gyy, gxx = np.gradient(mw); den = gxx ** 2 + gyy ** 2 + d ** 2 + 1e-4
        du = np.stack([d * gxx / den, d * gyy / den]); u = u + du
        u = np.stack([cv2.GaussianBlur(u[0], (0, 0), sig), cv2.GaussianBlur(u[1], (0, 0), sig)])
        np.clip(u, -cap * w, cap * w, out=u)
    return u
def setup_fig(fig):
    a = fig[..., 3] > 127; ys, xs = np.where(a); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    pad = int(0.05 * max(y1 - y0, x1 - x0)); fig = fig[max(y0 - pad, 0):y1 + pad, max(x0 - pad, 0):x1 + pad]
    h, w = fig.shape[:2]; side = max(h, w) * 1.2; sc = FIT / side; ox, oy = (side - w) / 2 * sc, (side - h) / 2 * sc
    base = np.array([[sc, 0, ox], [0, sc, oy]], np.float32)   # figure px -> fit canvas
    return fig, base, cv2.warpAffine((fig[..., 3] > 127).astype(np.float32), base, (FIT, FIT)) > 0.5
def prep_figure(fig, az, el, dbg):
    """warped RGB + alpha of the figure on the W canvas (figure moved onto the mesh silhouette), and stats."""
    fig, base, a_small = setup_fig(fig); sil_f = silhouette(az, el, FIT)
    prm, iou_aff = fit_affine(a_small, sil_f)
    A2 = np.array([[prm[0], 0, prm[1]], [0, prm[0], prm[2]]], np.float32)
    a_fit = cv2.warpAffine(a_small.astype(np.float32), A2, (FIT, FIT)) > 0.5
    u = demons(a_fit, sil_f); gy, gx = np.mgrid[0:FIT, 0:FIT].astype(np.float32)
    a_w = cv2.remap(a_fit.astype(np.float32), gx + u[0], gy + u[1], cv2.INTER_LINEAR) > 0.5
    iou1 = (a_w & sil_f).sum() / max((a_w | sil_f).sum(), 1)
    k = W / FIT; Mfull = (np.vstack([A2, [0, 0, 1]]) @ np.vstack([base, [0, 0, 1]]))[:2] * k; Mfull = Mfull.astype(np.float32)
    rgb = fig[..., :3].astype(np.float32); al = fig[..., 3].astype(np.float32) / 255
    _, (iy, ix) = ndi.distance_transform_edt(al < 0.5, return_indices=True); rgb = rgb[iy, ix]   # colour bleed past the edge
    rgbW = cv2.warpAffine(rgb, Mfull, (W, W), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    alW = cv2.warpAffine(al, Mfull, (W, W), flags=cv2.INTER_LINEAR)
    gyW, gxW = np.mgrid[0:W, 0:W].astype(np.float32); uW = [cv2.resize(u[i], (W, W), interpolation=cv2.INTER_CUBIC) * k for i in range(2)]
    rgbW = cv2.remap(rgbW, gxW + uW[0], gyW + uW[1], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    alW = cv2.remap(alW, gxW + uW[0], gyW + uW[1], cv2.INTER_LINEAR)
    st = dict(az=az, el=el, fit_scale=float(prm[0]), fit_offset_px_at_256=[float(prm[1]), float(prm[2])], overlap_before_warp=float(iou_aff), overlap_after_warp=float(iou1),
              max_warp_px_at_1024=float(np.hypot(uW[0], uW[1]).max()))
    ov = np.zeros((FIT, FIT, 3), np.uint8); ov[sil_f, 0] = 255; ov2 = ov.copy(); ov[a_fit, 1] = 255; ov2[a_w, 1] = 255; dbg.append(np.hstack([ov, ov2]))
    return rgbW, alW, st
def fit_iou(fig, az, el):
    fig, base, a_small = setup_fig(fig); return fit_affine(a_small, silhouette(az, el, FIT), iters=80)[1]

# ---------------- texel geometry
TH = TW = T
Uc = UV[..., 0] * TW; Vc = (1 - UV[..., 1]) * TH
tid = np.zeros((TH, TW), np.int32)
for t in range(nT):
    cv2.fillConvexPoly(tid, (np.stack([Uc[t], Vc[t]], 1) * 16 - 8).astype(np.int32), t + 1, lineType=cv2.LINE_8, shift=4)   # pixel centres at +0.5
tid -= 1; cov = tid >= 0
ty, tx = np.where(cov); tt = tid[ty, tx]; qx = tx + 0.5; qy = ty + 0.5
a_, b_, c_ = Uc[tt, 0], Vc[tt, 0], 0
x0_, y0_, x1_, y1_, x2_, y2_ = Uc[tt, 0], Vc[tt, 0], Uc[tt, 1], Vc[tt, 1], Uc[tt, 2], Vc[tt, 2]
den = (y1_ - y2_) * (x0_ - x2_) + (x2_ - x1_) * (y0_ - y2_); den = np.where(np.abs(den) < 1e-9, 1e-9, den)
w0 = ((y1_ - y2_) * (qx - x2_) + (x2_ - x1_) * (qy - y2_)) / den; w1 = ((y2_ - y0_) * (qx - x2_) + (x0_ - x2_) * (qy - y2_)) / den; w2 = 1 - w0 - w1
Bw = np.clip(np.stack([w0, w1, w2], 1), 0, 1); Bw /= Bw.sum(1, keepdims=True) + 1e-12
pos = np.einsum("nk,nkc->nc", Bw, V[tt]); nrm = N[tt]
print("texels", len(tt), "triangles", nT, "disc removed", removed, flush=True)

def bilin(img, x, y):
    """bilinear sample of img (h,w,3) at pixel-space coords (pixel centres at +0.5), edge-clamped."""
    return np.stack([ndi.map_coordinates(img[..., c].astype(np.float32), [y - 0.5, x - 0.5], order=1, mode="nearest") for c in range(3)], 1)
def paint_view(rgbW, alW, az, el, ids_cache=None):
    """per-texel (rgb, weight) for one fitted figure view."""
    ids, (X, Y, Z) = idbuf(az, el, W) if ids_cache is None else ids_cache
    Xs, Ys, Zs = project(pos - ctr, az, el); s = W * 0.9 / size; px = Xs * s + W / 2; py = -Ys * s + W / 2
    ix = np.clip(px.astype(int), 0, W - 1); iy = np.clip(py.astype(int), 0, W - 1)
    # depth of the nearest surface at each pixel (plane of the id-buffer triangle), compared with the texel's own depth in a 3x3 neighbourhood
    yy, xx = np.where(ids >= 0); t = ids[yy, xx]; qx, qy = xx + 0.5, yy + 0.5
    x0, y0, x1, y1, x2, y2 = X[t, 0], Y[t, 0], X[t, 1], Y[t, 1], X[t, 2], Y[t, 2]
    dn = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2); dn = np.where(np.abs(dn) < 1e-9, 1e-9, dn)
    a = ((y1 - y2) * (qx - x2) + (x2 - x1) * (qy - y2)) / dn; b = ((y2 - y0) * (qx - x2) + (x0 - x2) * (qy - y2)) / dn
    zb = np.full((W, W), 1e9, np.float32); zb[yy, xx] = a * Z[t, 0] + b * Z[t, 1] + (1 - a - b) * Z[t, 2]
    vis = np.zeros(len(tt), bool); tol = 0.012 * size
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            vis |= np.abs(zb[np.clip(iy + dy, 0, W - 1), np.clip(ix + dx, 0, W - 1)] - Zs) < tol
    from zap_splat import cam_basis
    f = cam_basis(az, el)[2]; face = -(nrm @ f)
    ok = vis & (face > MINFACE) & (cv2.erode((alW > 0.9).astype(np.uint8), np.ones((5, 5), np.uint8))[iy, ix] > 0)
    col = bilin(rgbW, px, py)
    wt = np.where(ok, ((face - MINFACE) / (1 - MINFACE)) ** 2, 0.0)
    return col, wt, face, ok, vis

# ---------------- main
front = int(os.environ["FRONT"]) if os.environ.get("FRONT") else int(subprocess.check_output([sys.executable, "-I", os.path.join(HERE, "facing.py"), os.path.join(D, SRC, "m.npz"), os.path.join(D, "board1", "gen_front.png")], stderr=subprocess.DEVNULL).decode().strip())   # FRONT=az overrides facing.py
figs = {k: load_fig(os.path.join(D, "board1", "gen_%s.png" % k)) for k in ("front", "right", "back", "left")}; hero = load_fig(os.path.join(D, "board1", "hero.png"))
az_of = {"front": front, "back": (front + 180) % 360}
sc_a = fit_iou(figs["right"], (front + 90) % 360, 5) + fit_iou(figs["left"], (front + 270) % 360, 5)
sc_b = fit_iou(figs["right"], (front + 270) % 360, 5) + fit_iou(figs["left"], (front + 90) % 360, 5)
mirrored = sc_b > sc_a + 0.02
az_of["right"] = (front + (270 if mirrored else 90)) % 360; az_of["left"] = (front + (90 if mirrored else 270)) % 360
print("front az", front, "side swap", mirrored, "scores", round(sc_a, 3), round(sc_b, 3), flush=True)
dbg = []; stats = dict(front_az=front, sides_swapped=bool(mirrored), disc_triangles_removed=removed, views={}); wf = {}
for k in ("front", "right", "back", "left"):
    el = max((0, 5, 10), key=lambda e: fit_iou(figs[k], az_of[k], e))
    rgbW, alW, st = prep_figure(figs[k], az_of[k], el, dbg); wf[k] = (rgbW, alW, st); stats["views"][k] = st; print(k, st, flush=True)
# hero camera search
best = max(((fit_iou(hero, (front + da) % 360, e), (front + da) % 360, e) for da in range(15, 56, 5) for e in range(10, 31, 5)))
_, haz, hel = best
for da in (-3, -2, -1, 1, 2, 3):
    for de in (-2, 0, 2):
        v = fit_iou(hero, (haz + da) % 360, hel + de)
        if v > best[0]: best = (v, (haz + da) % 360, hel + de)
_, haz, hel = best; rgbH, alH, stH = prep_figure(hero, haz, hel, dbg); stats["views"]["hero"] = stH; print("hero", stH, flush=True)
ids_cache = {}
# One view per triangle (BLEND=1 restores the old facing-weighted mix of views). Mixing two figures that do not agree to the pixel gives ghost edges and
# muddy colour, so every texel of a triangle takes the single view that sees that triangle best; a texel that view cannot use falls back to its own best view.
cols = []; wts = []
for k in ("front", "right", "back", "left"):
    rgbW, alW, st = wf[k]; col, wt, face, ok, vis = paint_view(rgbW, alW, az_of[k], st["el"], idbuf(az_of[k], st["el"], W))
    cols.append(col); wts.append(wt); st["texels_painted_share"] = float(ok.mean())
cols = np.stack(cols); wts = np.stack(wts); wsum = wts.sum(0)
if os.environ.get("BLEND") == "1":
    ortho = (cols * wts[..., None]).sum(0) / np.maximum(wsum, 1e-9)[:, None]
else:
    triw = np.stack([np.bincount(tt, weights=w, minlength=nT) for w in wts]); tbest = triw.argmax(0)[tt]; ar = np.arange(len(tt))
    pick = np.where(wts[tbest, ar] > 0, tbest, wts.argmax(0)); ortho = cols[pick, ar]
colH, wtH, faceH, okH, visH = paint_view(rgbH, alH, haz, hel, idbuf(haz, hel, W)); stH["texels_painted_share"] = float(okH.mean())
good = stH["overlap_after_warp"] > 0.85
aH = np.clip((faceH - 0.55) / 0.25, 0, 1) * okH * (1.0 if good else 0.0)
final = aH[:, None] * colH + (1 - aH[:, None]) * ortho
paintedT = (wsum > 0) | (aH > 0)
# texels only the hero sees (no ortho view) but with usable facing
only_h = ~(wsum > 0) & okH & good; final[only_h] = colH[only_h]; paintedT |= only_h
# texels no view could paint (cracks between quills, undersides): take the colour of the nearest painted texel in 3D when one lies within 5% of the model's
# size; farther ones keep the generator colour pulled to the nearest colour the board itself uses, so no washed or off-palette patches remain.
from scipy.spatial import cKDTree
un = ~paintedT; gen = tex0[ty, tx].astype(np.float32)
if un.any() and paintedT.any():
    sub = np.where(paintedT)[0][:: max(1, int(paintedT.sum() // 400000))]; dd, ii = cKDTree(pos[sub]).query(pos[un], k=1)
    near = dd < 0.05 * size; idx = np.where(un)[0]
    final[idx[near]] = final[sub[ii[near]]]
    far = idx[~near]
    if len(far):
        pal = cv2.kmeans(final[paintedT][:: max(1, int(paintedT.sum() // 60000))].astype(np.float32), 16, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 20, 1.0), 2, cv2.KMEANS_PP_CENTERS)[2]
        g = gen[far]; final[far] = 0.3 * g + 0.7 * pal[((g[:, None] - pal[None]) ** 2).sum(-1).argmin(1)]
    stats["texels_filled_near_share"] = float(near.sum() / len(tt)); stats["texels_palette_share"] = float(len(far) / len(tt))
allT = np.ones(len(tt), bool)
tex = tex0.copy().astype(np.float32); pm = np.zeros((TH, TW), bool); tex[ty[allT], tx[allT]] = final[allT]; pm[ty[allT], tx[allT]] = True
# seam closing: unpainted texel (inside a triangle or in the gutter) within R texels of a painted one takes the nearest painted colour
R = max(2, T // 256)
dist, (iy, ix) = ndi.distance_transform_edt(~pm, return_indices=True)
fill = (~pm) & (dist <= R) & (cov | True)
# only fill texels that belong to a triangle or are adjacent gutter, never other-island interiors unseen: restrict to cov or gutter within R
tex[fill] = tex[iy[fill], ix[fill]]
tex = np.clip(tex, 0, 255).astype(np.uint8)
stats["texels_painted_share_total"] = float(paintedT.sum() / len(tt)); stats["hero_used"] = bool(good)
Image.fromarray(tex).save(os.path.join(OUT, "baked_tex.png"))
np.savez_compressed(os.path.join(OUT, "baked.npz"), V=V.astype(np.float32), UV=UV.astype(np.float32), tex=tex)
json.dump(stats, open(os.path.join(OUT, "stats.json"), "w"), indent=1)
Image.fromarray(np.vstack(dbg[:1] + dbg[1:2]) if False else np.vstack([np.hstack([d for d in dbg[:3]]), np.hstack(dbg[3:] + [np.zeros_like(dbg[0])] * (3 - len(dbg[3:])))])).save(os.path.join(OUT, ID + "_bake_debug.jpg"), quality=85)

# ---------------- unlit sheet
def render(az, el, w=520):
    ids, (X, Y, Z) = idbuf(az, el, w); img = np.full((w, w, 3), 255, np.uint8); ys, xs = np.where(ids >= 0)
    t = ids[ys, xs]; qx, qy = xs + 0.5, ys + 0.5
    x0, y0, x1, y1, x2, y2 = X[t, 0], Y[t, 0], X[t, 1], Y[t, 1], X[t, 2], Y[t, 2]
    d = (y1 - y2) * (x0 - x2) + (x2 - x1) * (y0 - y2); d = np.where(np.abs(d) < 1e-9, 1e-9, d)
    a = ((y1 - y2) * (qx - x2) + (x2 - x1) * (qy - y2)) / d; b = ((y2 - y0) * (qx - x2) + (x0 - x2) * (qy - y2)) / d; c = 1 - a - b
    B = np.clip(np.stack([a, b, c], 1), 0, 1); B /= B.sum(1, keepdims=True) + 1e-12
    u = (B * UV[t, :, 0]).sum(1) * TW; v = (1 - (B * UV[t, :, 1]).sum(1)) * TH
    img[ys, xs] = bilin(tex, u, v)
    return Image.fromarray(img)
Wc = 520; names = ["front", "right", "back", "left", "hero"]; srcs = [os.path.join(D, "board1", "gen_%s.png" % k) for k in names[:4]] + [os.path.join(D, "board1", "hero.png")]
sheet = Image.new("RGB", (Wc * 5, Wc * 2), (255, 255, 255))
for i, (k, fp) in enumerate(zip(names, srcs)):
    f = Image.open(fp).convert("RGBA"); f.thumbnail((Wc - 20, Wc - 20)); sheet.paste(f, (Wc * i + (Wc - f.width) // 2, (Wc - f.height) // 2), f)
    az, el = (haz, hel) if k == "hero" else (az_of[k], stats["views"][k]["el"]); sheet.paste(render(az, el), (Wc * i, Wc))
sheet.save(os.path.join(OUT, ID + "_bake_views.jpg"), quality=90); print("done", OUT)
