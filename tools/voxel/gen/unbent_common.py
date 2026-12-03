"""Shared helpers for the unbent Zapfinch paint (round 15): texel table, point-cloud renderer, colour classes, camera search.
Nothing here moves a vertex; only texture colours change."""
import os, sys, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_splat import project, cam_basis
from PIL import Image
from scipy import ndimage as ndi
ZF = "/Users/edankashin/Roblox-Alien-Game/media/models-v2/Zapfinch"
R14, R15 = ZF + "/round14", ZF + "/round15"
SCR = "/private/tmp/claude-501/-Users-edankashin-Roblox-Alien-Game/c5d11693-c6c8-4fc7-ba48-f15681d330af/scratchpad"
T = 2048
CLS = ["teal", "gold", "white", "green", "black"]
CLS_RGB = np.array([[40, 190, 225], [250, 200, 20], [240, 240, 240], [60, 190, 60], [20, 20, 20]], np.uint8)

def load_mesh():
    m = np.load(R14 + "/zf_unbent.npz"); return m["V"].astype(np.float64), m["UV"].astype(np.float64)

def classify(rgb):
    """colour class per pixel: 0 teal 1 gold 2 white(plates, grey) 3 green 4 black"""
    c = rgb.astype(np.float32) / 255.0; mx, mn = c.max(-1), c.min(-1); d = mx - mn + 1e-6; s = d / (mx + 1e-6); v = mx
    r, g, b = c[..., 0], c[..., 1], c[..., 2]
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    out = np.zeros(mx.shape, np.int8)
    out[(h >= 38) | (h < 20)] = 1; out[(h >= 70) & (h < 115)] = 1; out[(h >= 115) & (h < 160)] = 0; out[(h >= 70) & (h < 160) & (s > 0.4)] = 3
    out[(h >= 160)] = 0
    out[(s < 0.25) & (v >= 0.4)] = 2
    out[(s < 0.15) & (v >= 0.4)] = 2
    out[(h < 38) & (h >= 20)] = 1
    out[(v < 0.30) | ((v < 0.4) & (s < 0.35))] = 4
    return out

def texel_table():
    """valid texels: ty, tx, tid, P (3D), N (unit normal). cached."""
    f = SCR + "/texel_table.npz"
    if os.path.exists(f):
        z = np.load(f); return {k: z[k] for k in z}
    V, UV = load_mesh(); uvp = UV.copy(); uvp[..., 0] *= T; uvp[..., 1] = (1 - uvp[..., 1]) * T
    tid = np.full((T, T), -1, np.int32); B0 = np.zeros((T, T), np.float32); B1 = np.zeros((T, T), np.float32)
    for t in range(len(V)):
        a, b, c = uvp[t]; x0, x1 = int(np.floor(min(a[0], b[0], c[0]))), int(np.ceil(max(a[0], b[0], c[0]))); y0, y1 = int(np.floor(min(a[1], b[1], c[1]))), int(np.ceil(max(a[1], b[1], c[1])))
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, T - 1), min(y1, T - 1)
        if x1 < x0 or y1 < y0: continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-9: continue
        w0 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / den; w1 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / den; w2 = 1 - w0 - w1
        ins = (w0 >= -0.02) & (w1 >= -0.02) & (w2 >= -0.02)
        tid[y0:y1 + 1, x0:x1 + 1][ins] = t; B0[y0:y1 + 1, x0:x1 + 1][ins] = w0[ins]; B1[y0:y1 + 1, x0:x1 + 1][ins] = w1[ins]
    ty, tx = np.where(tid >= 0); tt = tid[ty, tx]; w0, w1 = B0[ty, tx][:, None], B1[ty, tx][:, None]
    P = (w0 * V[tt, 0] + w1 * V[tt, 1] + (1 - w0 - w1) * V[tt, 2])
    N = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
    d = dict(ty=ty.astype(np.int16), tx=tx.astype(np.int16), tid=tt.astype(np.int32), P=P.astype(np.float32), N=N[tt].astype(np.float32))
    np.savez(f, **d); return d

def view_dir(az, el):
    return cam_basis(az, el)[2]   # forward (camera looks along f)

def facing(N, az, el):
    """how squarely the (two-sided) triangle faces the camera"""
    return np.abs(N @ view_dir(az, el))

def splat(P, C, cam, W, H, f=1.0):
    """z-buffered point splat. cam: az el roll dist s cx cy in picture px; f scales to the render size. returns img, z, idx"""
    x, y, z = project(P, cam["az"], cam["el"], cam.get("dist"), cam.get("roll", 0.0))
    px = np.round(x * cam["s"] * f + cam["cx"] * f).astype(np.int32); py = np.round(-y * cam["s"] * f + cam["cy"] * f).astype(np.int32)
    ok = np.where((px >= 0) & (px < W) & (py >= 0) & (py < H))[0]
    o = ok[np.argsort(-z[ok], kind="stable")]
    idx = np.full((H, W), -1, np.int64); idx[py[o], px[o]] = o
    zb = np.full((H, W), 1e9, np.float32); m = idx >= 0; zb[m] = z[idx[m]]
    img = np.full((H, W, 3), 255, np.uint8); img[m] = C[idx[m]]
    return img, zb, idx

def fill_holes(img, idx):
    """paint pixel gaps inside the silhouette with their nearest hit"""
    m = idx >= 0; mm = ndi.binary_fill_holes(ndi.binary_closing(m, iterations=1)); gap = mm & ~m
    if gap.any():
        _, (iy, ix) = ndi.distance_transform_edt(~m, return_indices=True); img = img.copy(); img[gap] = img[iy[gap], ix[gap]]
    return img, mm

def load_hero():
    im = np.array(Image.open(ZF + "/benchmark_cut.png")); return im

def dominant_palette(tex):
    """teal x4, gold x3, white x2, green, black from the texture's own colours (class, then k-means inside the class)"""
    rng = np.random.default_rng(1); px = tex.reshape(-1, 3); px = px[rng.choice(len(px), 400000, replace=False)]; cl = classify(px); pal = []
    for c, k in ((0, 4), (1, 3), (2, 2), (3, 1), (4, 1)):
        q = px[cl == c].astype(np.float32)
        if len(q) < 50: pal += [CLS_RGB[c].astype(np.float32)] * k; continue
        cen = q[rng.choice(len(q), k, replace=False)]
        for _ in range(12):
            a = np.argmin(((q[:, None] - cen[None]) ** 2).sum(-1), 1)
            for j in range(k):
                if (a == j).any(): cen[j] = q[a == j].mean(0)
        pal += list(cen)
    return np.array(pal), np.array([0] * 4 + [1] * 3 + [2] * 2 + [3] + [4])

def raster(V, cam, W, H, f=1.0):
    """exact z-buffered triangle raster. returns z (H,W), tri id, w0, w1"""
    x, y, z = project(V.reshape(-1, 3), cam["az"], cam["el"], cam.get("dist"), cam.get("roll", 0.0))
    X = (x * cam["s"] * f + cam["cx"] * f).reshape(-1, 3); Y = (-y * cam["s"] * f + cam["cy"] * f).reshape(-1, 3); Z = z.reshape(-1, 3)
    zb = np.full((H, W), 1e9); tid = np.full((H, W), -1, np.int32); B0 = np.zeros((H, W), np.float32); B1 = np.zeros((H, W), np.float32)
    for t in range(len(V)):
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

def shade(tid, B0, B1, UV, tex, bg=255, light=None, N=None):
    TH, TW = tex.shape[:2]; img = np.full(tid.shape + (3,), bg, np.uint8); ys, xs = np.where(tid >= 0); t = tid[ys, xs]; w0, w1 = B0[ys, xs], B1[ys, xs]; w2 = 1 - w0 - w1
    u = (w0 * UV[t, 0, 0] + w1 * UV[t, 1, 0] + w2 * UV[t, 2, 0]) * TW; v = (1 - (w0 * UV[t, 0, 1] + w1 * UV[t, 1, 1] + w2 * UV[t, 2, 1])) * TH
    c = tex[np.clip(v.astype(int), 0, TH - 1), np.clip(u.astype(int), 0, TW - 1)].astype(np.float32)
    if light is not None: c = c * (0.72 + 0.28 * np.clip(np.abs(N[t] @ light), 0, 1))[:, None]
    img[ys, xs] = np.clip(c, 0, 255).astype(np.uint8); return img
