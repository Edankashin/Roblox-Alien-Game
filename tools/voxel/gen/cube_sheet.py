"""Shared comparison sheet for cube models: the board's figures on top, the same merged-quad geometry below from front, right, back, left, 3/4 and top,
equal framing, neutral light (top 1.0, sides 0.90 and 0.80, underside 0.7), no effects. sheet(V, Q, qc, palette, views_stats, board_dir, out_path)."""
import os, numpy as np
from zap_splat import project
from PIL import Image
def sheet(Vq, Q, qc, pal, v, board, out, W=520):
    quad = Vq[Q]; nq = np.cross(quad[:, 1] - quad[:, 0], quad[:, 3] - quad[:, 0]); nq /= np.linalg.norm(nq, axis=1, keepdims=True) + 1e-12
    if (nq * (quad.mean(1) - Vq.mean(0))).sum() < 0: nq = -nq
    shade = np.where(np.abs(nq[:, 2]) > 0.5, np.where(nq[:, 2] > 0, 1.0, 0.7), np.where(np.abs(nq[:, 0]) > 0.5, 0.98, 0.92))   # the figures already carry their own shading, so side light is nearly flat
    qcol = np.clip(np.asarray(pal, float)[qc] * shade[:, None], 0, 255).astype(np.uint8); ctr = (Vq.min(0) + Vq.max(0)) / 2; ext = np.ptp(Vq, 0).max()
    def render(az, el):
        X, Y, Z = project(Vq - ctr, az, el); s = W * 0.9 / ext; X = X * s + W / 2; Y = -Y * s + W / 2
        img = np.full((W, W, 3), 255, np.uint8); zb = np.full((W, W), 1e9)
        for q in range(len(Q)):
            i = Q[q]; x, y, z = X[i], Y[i], Z[i]; x0, x1 = int(max(np.floor(x.min()), 0)), int(min(np.ceil(x.max()), W - 1)); y0, y1 = int(max(np.floor(y.min()), 0)), int(min(np.ceil(y.max()), W - 1))
            if x1 < x0 or y1 < y0: continue
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            for a, b, c in ((0, 1, 2), (0, 2, 3)):
                den = (y[b] - y[c]) * (x[a] - x[c]) + (x[c] - x[b]) * (y[a] - y[c])
                if abs(den) < 1e-12: continue
                w0 = ((y[b] - y[c]) * (gx - x[c]) + (x[c] - x[b]) * (gy - y[c])) / den; w1 = ((y[c] - y[a]) * (gx - x[c]) + (x[a] - x[c]) * (gy - y[c])) / den; w2 = 1 - w0 - w1
                ins = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
                if not ins.any(): continue
                zz = w0 * z[a] + w1 * z[b] + w2 * z[c]; sub = zb[y0:y1 + 1, x0:x1 + 1]; win = ins & (zz < sub); sub[win] = zz[win]; img[y0:y1 + 1, x0:x1 + 1][win] = qcol[q]
        return Image.fromarray(img)
    cols = [("front", v["front"]["az"], 0, "gen_front.png"), ("right", v["right"]["az"], 0, "gen_right.png"), ("back", v["back"]["az"], 0, "gen_back.png"), ("left", v["left"]["az"], 0, "gen_left.png"),
            ("hero", v["hero"]["az"], v["hero"]["el"], "hero.png"), ("top", v["front"]["az"], 89, None)]
    im = Image.new("RGB", (W * len(cols), W * 2), (255, 255, 255))
    for i, (name, az, el, fig) in enumerate(cols):
        if fig:
            f = Image.open(os.path.join(board, fig)).convert("RGBA"); f = f.crop(f.getbbox())
            if name == "hero": f.thumbnail((W - 20, W - 20))
            else:      # same scale as the model below it: figure height = model height on the sheet
                hp = W * 0.9 * np.ptp(Vq[:, 2]) / ext; k = min(hp / f.height, (W - 4) / f.width); f = f.resize((max(1, int(f.width * k)), max(1, int(f.height * k))), Image.LANCZOS)
            im.paste(f, (W * i + (W - f.width) // 2, (W - f.height) // 2), f)
        im.paste(render(az, el), (W * i, W))
    im.save(out, quality=90)
