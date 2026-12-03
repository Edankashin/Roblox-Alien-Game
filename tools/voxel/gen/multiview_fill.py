"""Paint the texels the hero picture did not reach from the five turnaround figures of the concept sheet.
python3 -I multiview_fill.py ROUND_DIR SHEET.jpg STAGE      STAGE: cut | sil | fit | paint | compare
cut: five figures -> turn_<name>.png (RGBA, 4x) + turn_contact.jpg.  sil: look at mesh silhouettes by azimuth.
fit: orthographic camera per figure by silhouette overlap -> turn_fit.json + fit_<name>.jpg.
paint: unseen texels from the best-facing view -> th_mv.npz, th_mv_tex.png, th_mv_filled.png.  compare: turn_compare.jpg + hero check."""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project, cam_basis
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
rd, sheet, stage = sys.argv[1:4]
NAMES = ["front", "q3right", "side", "back", "q3left"]
BOX = {"front": (20, 980, 137, 1142), "q3right": (140, 980, 266, 1142), "side": (266, 980, 408, 1142), "back": (407, 980, 512, 1142), "q3left": (520, 980, 646, 1142)}
MESH = os.environ.get("MESH", "th_rebake.npz")   # th.npz in the round folder is stale (44915 triangles, not the mesh th_tex.png was baked on); th_rebake.npz is project_bake rerun with its npz save on (37442 triangles, same texture bit for bit)
D = np.load(f"{rd}/{MESH}"); V = D["V"].astype(np.float32); UV = D["UV"].astype(np.float64)
def samples(V):   # dense points on every triangle for silhouettes
    a, b, c = V[:, 0], V[:, 1], V[:, 2]
    return np.concatenate([a, b, c, (a + b + c) / 3, (a + b) / 2, (b + c) / 2, (a + c) / 2, (2 * a + b + c) / 4, (a + 2 * b + c) / 4, (a + b + 2 * c) / 4])
def sil(P, az, el, s, cx, cy, W, H):
    x, y, _ = project(P, az, el, None, 0.0); px = np.round(x * s + cx).astype(int); py = np.round(-y * s + cy).astype(int)
    m = np.zeros((H, W), bool); ok = (px >= 0) & (px < W) & (py >= 0) & (py < H); m[py[ok], px[ok]] = True
    return ndi.binary_fill_holes(ndi.binary_closing(m, iterations=2))
def load_fig(n):
    im = np.array(Image.open(f"{rd}/turn_{n}.png")); return im[..., :3], im[..., 3] > 127
if stage == "cut":
    sh = np.array(Image.open(sheet).convert("RGB")); tiles = []
    for n in NAMES:
        x0, y0, x1, y1 = BOX[n]; c = sh[y0:y1, x0:x1].astype(float); r, g, b = c[..., 0], c[..., 1], c[..., 2]
        mx, mn = c.max(-1), c.min(-1); sat = (mx - mn) / (mx + 1e-9)
        creature = (b > r + 8) | (sat > 0.5) | ((sat < 0.2) & (mx > 120) & (b > r - 4))   # blue, saturated yellow, pale grey plates; pink ground has r > b and low saturation
        creature &= ~((r > b + 25) & (sat < 0.45))
        creature = ndi.binary_opening(creature, iterations=1); lab, k = ndi.label(ndi.binary_closing(creature, iterations=2))
        if k > 1: creature = lab == (1 + np.argmax(ndi.sum(creature, lab, range(1, k + 1))))
        else: creature = lab > 0
        creature = ndi.binary_fill_holes(ndi.binary_closing(creature, iterations=2))
        rgba = np.dstack([c.astype(np.uint8), (creature * 255).astype(np.uint8)])
        up = Image.fromarray(rgba, "RGBA").resize(((x1 - x0) * 4, (y1 - y0) * 4), Image.LANCZOS)
        a = np.array(up); a[..., 3] = np.where(a[..., 3] > 127, 255, 0); Image.fromarray(a).save(f"{rd}/turn_{n}.png"); tiles.append(a)
    H = max(t.shape[0] for t in tiles); Wt = sum(t.shape[1] for t in tiles); sheetc = np.full((H, Wt, 3), (60, 200, 60), np.uint8); x = 0
    for t in tiles:
        al = t[..., 3:] / 255.0; sheetc[:t.shape[0], x:x + t.shape[1]] = (t[..., :3] * al + sheetc[:t.shape[0], x:x + t.shape[1]] * (1 - al)).astype(np.uint8); x += t.shape[1]
    Image.fromarray(sheetc).resize((Wt // 2, H // 2), Image.LANCZOS).save(f"{rd}/turn_contact.jpg", quality=90)
    sys.exit()
if stage == "sil":
    P = samples(V); outs = []
    for az in range(0, 360, 30):
        m = sil(P, az, 5, 250, 150, 170, 300, 300); im = Image.fromarray((~m * 255).astype(np.uint8)).convert("RGB"); ImageDraw.Draw(im).text((5, 5), str(az), fill=(255, 0, 0)); outs.append(np.array(im))
    Image.fromarray(np.concatenate([np.concatenate(outs[:6], 1), np.concatenate(outs[6:], 1)], 0)).save(f"{rd}/sil_az.jpg"); sys.exit()
NOM = {"front": 0, "q3right": 315, "side": 90, "back": 180, "q3left": 45}
def fit_view(n, P, mask2, rng_az=25):
    from scipy.signal import fftconvolve
    H2, W2 = mask2.shape; pad = 60; CH, CW = H2 + 2 * pad, W2 + 2 * pad
    F = np.zeros((CH, CW), bool); F[pad:pad + H2, pad:pad + W2] = mask2; Ff = F.astype(np.float32); fa = F.sum()
    ys, xs = np.where(mask2); fh = ys.max() - ys.min() + 1; fw = xs.max() - xs.min() + 1
    best = (-1,)
    for az in np.arange(NOM[n] - rng_az, NOM[n] + rng_az + 1, 5):
        for el in (-5, 0, 5, 10, 15, 20):
            x, y, _ = project(P, az % 360, el, None, 0.0); mw, mh = x.max() - x.min(), y.max() - y.min()
            s0 = 0.5 * (fh / mh + fw / mw) if n not in ("front", "back") else fh / mh
            for k in (0.85, 0.9, 0.95, 1.0, 1.05, 1.1, 1.15):
                s = s0 * k; px = np.round((x - x.mean()) * s + CW / 2).astype(int); py = np.round(-(y - y.mean()) * s + CH / 2).astype(int)
                ok = (px >= 0) & (px < CW) & (py >= 0) & (py < CH)
                if ok.mean() < 0.999: continue
                M = np.zeros((CH, CW), bool); M[py, px] = True; M = ndi.binary_fill_holes(ndi.binary_closing(M, iterations=1)); ma = M.sum()
                cc = fftconvolve(Ff, M[::-1, ::-1].astype(np.float32), mode="same")   # cc at centre = overlap when M centred; shift = argmax offset
                iy, ix = np.unravel_index(np.argmax(cc), cc.shape); inter = cc[iy, ix]; iou = inter / (fa + ma - inter + 1e-9)
                score = iou - 0.002 * abs(((az - NOM[n] + 180) % 360) - 180)   # prior: stay near the nominal direction (silhouettes of a near-symmetric beast are ambiguous)
                if score > best[0]:
                    sy, sx = iy - (CH // 2), ix - (CW // 2)   # mesh needs shifting by this
                    best = (score, az % 360, el, s, (x.mean(), y.mean()), CW / 2 + sx - pad, CH / 2 + sy - pad)
    _, az, el, s, (mx, my), cx, cy = best
    # pose maps unit coords to 2x figure px: px = x*s + ox, py = -y*s + oy
    return dict(az=float(az), el=float(el), s=float(s) * 2, ox=float(cx - mx * s) * 2, oy=float(cy + my * s) * 2, iou=0.0)
if stage == "fit":
    P = samples(V)[:len(V) * 7]; res = {}; tiles = []
    for n in NAMES:
        fig, m = load_fig(n); m2 = np.array(Image.fromarray((m * 255).astype(np.uint8)).resize((m.shape[1] // 2, m.shape[0] // 2), Image.LANCZOS)) > 127
        r = fit_view(n, P, m2); res[n] = r; print(n, {k: round(v, 3) for k, v in r.items()})
        H4, W4 = m.shape; mm = sil(P, r["az"], r["el"], r["s"], r["ox"], r["oy"], W4, H4)
        ov = fig.copy().astype(float); ov[mm & ~m] = ov[mm & ~m] * 0.3 + np.array([255, 0, 0]) * 0.7; ov[m & ~mm] = ov[m & ~mm] * 0.3 + np.array([0, 0, 255]) * 0.7
        inter = (mm & m).sum(); print("   iou4x %.3f" % (inter / (mm | m).sum())); res[n]["iou"] = float(inter / (mm | m).sum())
        tiles.append(np.array(Image.fromarray(ov.astype(np.uint8)).resize((W4 // 2, H4 // 2))))
    json.dump(res, open(f"{rd}/turn_fit.json", "w"), indent=1)
    Hh = max(t.shape[0] for t in tiles); Image.fromarray(np.concatenate([np.pad(t, ((0, Hh - t.shape[0]), (0, 0), (0, 0)), constant_values=255) for t in tiles], 1)).save(f"{rd}/fit_overlay.jpg", quality=90)
    sys.exit()
def raster(Vt, cam, W, H):
    """z-buffered triangle raster; cam = dict(az, el, s, ox, oy [, dist, roll]); returns z, triangle id, barycentric w0, w1 per pixel"""
    x, y, z = project(Vt.reshape(-1, 3).astype(float), cam["az"], cam["el"], cam.get("dist"), cam.get("roll", 0.0))
    X = (x * cam["s"] + cam["ox"]).reshape(-1, 3); Y = (-y * cam["s"] + cam["oy"]).reshape(-1, 3); Z = z.reshape(-1, 3)
    zb = np.full((H, W), 1e9); tid = np.full((H, W), -1, np.int32); B0 = np.zeros((H, W), np.float32); B1 = np.zeros((H, W), np.float32)
    for t in range(len(Vt)):
        x0, x1 = int(max(np.floor(X[t].min()), 0)), int(min(np.ceil(X[t].max()), W - 1)); y0, y1 = int(max(np.floor(Y[t].min()), 0)), int(min(np.ceil(Y[t].max()), H - 1))
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        den = (Y[t, 1] - Y[t, 2]) * (X[t, 0] - X[t, 2]) + (X[t, 2] - X[t, 1]) * (Y[t, 0] - Y[t, 2])
        if abs(den) < 1e-12: continue
        w0 = ((Y[t, 1] - Y[t, 2]) * (gx - X[t, 2]) + (X[t, 2] - X[t, 1]) * (gy - Y[t, 2])) / den; w1 = ((Y[t, 2] - Y[t, 0]) * (gx - X[t, 2]) + (X[t, 0] - X[t, 2]) * (gy - Y[t, 2])) / den; w2 = 1 - w0 - w1
        ins = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        if not ins.any(): continue
        zz = w0 * Z[t, 0] + w1 * Z[t, 1] + w2 * Z[t, 2]; sub = zb[y0:y1 + 1, x0:x1 + 1]; win = ins & (zz < sub)
        if not win.any(): continue
        sub[win] = zz[win]; tid[y0:y1 + 1, x0:x1 + 1][win] = t; B0[y0:y1 + 1, x0:x1 + 1][win] = w0[win]; B1[y0:y1 + 1, x0:x1 + 1][win] = w1[win]
    return zb, tid, B0, B1
def shade(tid, B0, B1, UV, tex, bg=255):
    TH, TW = tex.shape[:2]; img = np.full(tid.shape + (3,), bg, np.uint8); ys, xs = np.where(tid >= 0); t = tid[ys, xs]; w0, w1 = B0[ys, xs], B1[ys, xs]; w2 = 1 - w0 - w1
    u = (w0 * UV[t, 0, 0] + w1 * UV[t, 1, 0] + w2 * UV[t, 2, 0]) * TW; v = (1 - (w0 * UV[t, 0, 1] + w1 * UV[t, 1, 1] + w2 * UV[t, 2, 1])) * TH
    img[ys, xs] = tex[np.clip(v.astype(int), 0, TH - 1), np.clip(u.astype(int), 0, TW - 1)]; return img
def tri_normals(V):
    n = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]).astype(float); return n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-12)
def cam4(r, k=1.0): return dict(az=r["az"], el=r["el"], s=r["s"] * k, ox=r["ox"] * k, oy=r["oy"] * k)
if stage == "paint":
    T = 2048; fit = json.load(open(f"{rd}/turn_fit.json")); tex = np.array(Image.open(f"{rd}/th_tex.png").convert("RGB")); seen = np.array(Image.open(f"{rd}/th_seen.png").convert("L")) > 127
    tid = np.full((T, T), -1, np.int32); TB0 = np.zeros((T, T), np.float32); TB1 = np.zeros((T, T), np.float32)
    uvp = UV.copy(); uvp[..., 0] *= T; uvp[..., 1] = (1 - uvp[..., 1]) * T
    for t in range(len(V)):
        a, b, c = uvp[t]; x0, x1 = int(np.floor(min(a[0], b[0], c[0]))), int(np.ceil(max(a[0], b[0], c[0]))); y0, y1 = int(np.floor(min(a[1], b[1], c[1]))), int(np.ceil(max(a[1], b[1], c[1])))
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, T - 1), min(y1, T - 1)
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-9: continue
        w0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den; w1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den; w2 = 1 - w0 - w1
        ins = (w0 >= -0.05) & (w1 >= -0.05) & (w2 >= -0.05)
        tid[y0:y1 + 1, x0:x1 + 1][ins] = t; TB0[y0:y1 + 1, x0:x1 + 1][ins] = w0[ins]; TB1[y0:y1 + 1, x0:x1 + 1][ins] = w1[ins]
    # texels the hero camera can see (any facing, inside the picture's outline) are the hero view: never touched, even where project_bake left them to the generator/palette pull
    hp = json.load(open(f"{rd}/pose_full.json")); R = np.array(Image.open(f"{rd}/ref_mask.png").convert("L")) > 127; S = R.shape[0]; SS = 2
    hcam = dict(az=hp["az"], el=hp["el"], dist=hp["dist"], roll=hp["roll"], s=hp["s"] * SS, ox=hp["cx"] * SS, oy=hp["cy"] * SS); hz, _, _, _ = raster(V, hcam, S * SS, S * SS); hz = ndi.minimum_filter(hz, 3)[SS // 2::SS, SS // 2::SS]
    ay, ax = np.where((tid >= 0) & ~seen); at = tid[ay, ax]; a0, a1 = TB0[ay, ax][:, None], TB1[ay, ax][:, None]; PP = (a0 * V[at, 0] + a1 * V[at, 1] + (1 - a0 - a1) * V[at, 2]).astype(float)
    hx, hy, hzz = project(PP, hp["az"], hp["el"], hp["dist"], hp["roll"]); hx = np.round(hx * hp["s"] + hp["cx"]).astype(int); hy = np.round(-hy * hp["s"] + hp["cy"]).astype(int)
    hok = (hx >= 0) & (hx < S) & (hy >= 0) & (hy < S); hv = np.zeros(len(ay), bool); hv[hok] = (hzz[hok] <= hz[hy[hok], hx[hok]] + 0.02) & R[hy[hok], hx[hok]]
    hero_vis = np.zeros((T, T), bool); hero_vis[ay[hv], ax[hv]] = True; print("hero-visible texels outside th_seen, protected", int(hero_vis.sum())); seen = seen | hero_vis
    todo = (tid >= 0) & ~seen; ty, tx = np.where(todo); tt = tid[ty, tx]; w0, w1 = TB0[ty, tx][:, None], TB1[ty, tx][:, None]
    P3 = (w0 * V[tt, 0] + w1 * V[tt, 1] + (1 - w0 - w1) * V[tt, 2]).astype(float); N = tri_normals(V)[tt]
    print("texels on the mesh", int((tid >= 0).sum()), "unseen to fill", len(tt)); col = np.zeros((len(tt), 5, 3), np.uint8); DOT = np.zeros((len(tt), 5)); VAL0 = np.zeros((len(tt), 5), bool); VAL = np.zeros((len(tt), 5), bool)
    for i, n in enumerate(NAMES):
        fig, m = load_fig(n); H4, W4 = m.shape; cam = cam4(fit[n]); zb, _, _, _ = raster(V, cam, W4, H4); zb = ndi.minimum_filter(zb, 3)
        mk = ndi.binary_erosion(m, iterations=3); f = cam_basis(fit[n]["az"], fit[n]["el"])[2]; dot = np.abs(N @ f)   # winding is not consistent after the warp: a triangle that passes the depth test faces the camera
        sx, sy, sz = project(P3, cam["az"], cam["el"]); qx = np.floor(sx * cam["s"] + cam["ox"]).astype(int); qy = np.floor(-sy * cam["s"] + cam["oy"]).astype(int)
        ok = (qx >= 0) & (qx < W4) & (qy >= 0) & (qy < H4); vis = np.zeros(len(tt), bool); vis[ok] = (sz[ok] <= zb[qy[ok], qx[ok]] + 0.02) & mk[qy[ok], qx[ok]]; VAL0[:, i] = vis
        need = 0.5 if fit[n]["iou"] < 0.65 else 0.25; vis &= dot >= need; VAL[:, i] = vis; DOT[:, i] = dot; col[vis, i] = fig[qy[vis], qx[vis]]
    if os.environ.get('ONLY'): VAL &= np.array([n == os.environ['ONLY'] for n in NAMES])[None]   # diagnostic: paint from one view only
    # one view per patch: score = facing, averaged over the 40 nearest triangles (so neighbours agree on the view and no patchwork appears)
    from scipy.spatial import cKDTree
    nt = len(V); cnt = np.bincount(tt, minlength=nt).astype(float); SC = np.zeros((nt, 5))
    for i in range(5): SC[:, i] = np.bincount(tt, weights=DOT[:, i] * VAL[:, i], minlength=nt) / np.maximum(cnt, 1)
    _, nb = cKDTree(V.mean(1)).query(V.mean(1), k=40); SCs = SC[nb].mean(1)
    sc = np.where(VAL, SCs[tt] + 0.3 * DOT, -1.0); pick = np.argmax(sc, 1); pick[sc.max(1) < 0] = -1; col = col[np.arange(len(tt)), np.maximum(pick, 0)]
    # second pass: a texel no view faces at 0.25 but some view still sees (steps of the voxel shell seen edge-on) takes that view's pixel at its best facing >= 0.03, so every visible texel agrees with some figure
    left = pick < 0; sc2 = np.where(VAL0, DOT, -1.0); p2 = np.argmax(sc2, 1); ok2 = left & (sc2.max(1) >= 0.03); pick[ok2] = p2[ok2]
    for i in range(5):
        sel = ok2 & (p2 == i)
        if sel.any():
            fig, m = load_fig(NAMES[i]); cam = cam4(fit[NAMES[i]]); sx, sy, _ = project(P3[sel], cam["az"], cam["el"]); qx = np.clip(np.floor(sx * cam["s"] + cam["ox"]).astype(int), 0, m.shape[1] - 1); qy = np.clip(np.floor(-sy * cam["s"] + cam["oy"]).astype(int), 0, m.shape[0] - 1); col[sel] = fig[qy, qx]
    print("second pass (grazing, 0.03 to 0.25)", int(ok2.sum()))
    for i, n in enumerate(NAMES): print(n, "wins", int((pick == i).sum()))
    got = pick >= 0; out = tex.copy(); out[ty[got], tx[got]] = col[got]; done = seen.copy(); filled = np.zeros((T, T), np.uint8); done[ty[got], tx[got]] = True; filled[ty[got], tx[got]] = 255
    print("filled", int(got.sum()), "of", len(tt), "views never saw", int((~got).sum()))
    d, idx = ndi.distance_transform_edt(~done, return_indices=True); near = (d <= 3) & ~done; out[near] = out[idx[0][near], idx[1][near]]; filled[near] = 128
    out[seen] = tex[seen]; Image.fromarray(out).save(f"{rd}/th_mv_tex.png"); Image.fromarray(filled).save(f"{rd}/th_mv_filled.png"); np.savez_compressed(f"{rd}/th_mv.npz", V=D["V"], UV=D["UV"]); sys.exit()
if stage == "compare":
    fit = json.load(open(f"{rd}/turn_fit.json")); tex = np.array(Image.open(f"{rd}/th_mv_tex.png").convert("RGB")); top = []; bot = []
    for n in NAMES:
        fig, m = load_fig(n); H4, W4 = m.shape; H, W = H4 // 2, W4 // 2; cam = cam4(fit[n], 0.5); _, tid, B0, B1 = raster(V, cam, W, H)
        bot.append(shade(tid, B0, B1, UV, tex)); f2 = fig.astype(float); f2[~m] = 255; top.append(np.array(Image.fromarray(f2.astype(np.uint8)).resize((W, H), Image.LANCZOS)))
    Hh = max(t.shape[0] for t in top); pad = lambda t: np.pad(t, ((0, Hh - t.shape[0]), (0, 0), (0, 0)), constant_values=255)
    Image.fromarray(np.concatenate([np.concatenate([pad(t) for t in top], 1), np.concatenate([pad(t) for t in bot], 1)], 0)).save(f"{rd}/turn_compare.jpg", quality=92)
