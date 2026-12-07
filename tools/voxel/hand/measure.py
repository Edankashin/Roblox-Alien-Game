"""Measure a board in blocks, so nobody builds by eye.
python3 -I tools/voxel/hand/measure.py Pebblet 31        (31 = how many blocks tall the front figure is)
For front, right, back and left it cuts the board figure into square cells of height/N pixels and prints, per view: the
figure's size in blocks, each row's first and last filled column and width (top row first), and a character map of the
cell colours with a legend of hex colours (quantised over all four views). It also writes
media/models-v3/<Alien>/board_<view>_<N>.png: the cells drawn large with row and column numbers, to look at.
Try two or three N until the cells sit on the board's own blocks (stepped outlines land on cell edges)."""
import sys, os
import numpy as np
from PIL import Image, ImageDraw

VIEWS = ("front", "right", "back", "left")
CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"


def cells(alien, view, n):
    im = Image.open(f"media/models-v2/{alien}/board1/gen_{view}.png").convert("RGBA")
    a = np.asarray(im).astype(float)
    op = a[..., 3] > 128
    ys, xs = np.nonzero(op)
    a, op = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1], op[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    h, w = op.shape
    pitch = h / n
    cols = max(1, int(round(w / pitch)))
    occ = np.zeros((n, cols), bool)
    rgb = np.zeros((n, cols, 3))
    for r in range(n):
        for c in range(cols):
            y0, y1 = int(round(r * pitch)), max(int(round((r + 1) * pitch)), int(round(r * pitch)) + 1)
            x0, x1 = int(round(c * w / cols)), max(int(round((c + 1) * w / cols)), int(round(c * w / cols)) + 1)
            m = op[y0:y1, x0:x1]
            if m.mean() >= 0.5:
                occ[r, c] = True
                px = a[y0:y1, x0:x1, :3][m]
                rgb[r, c] = np.median(px, axis=0)
    return occ, rgb


def quantise(samples, k=18, seed=3):
    rng = np.random.default_rng(seed)
    cen = samples[rng.choice(len(samples), min(k, len(samples)), replace=False)].copy()
    for _ in range(25):
        d = ((samples[:, None, :] - cen[None]) ** 2).sum(-1)
        lab = d.argmin(1)
        for i in range(len(cen)):
            if (lab == i).any():
                cen[i] = samples[lab == i].mean(0)
    order = np.argsort(-np.bincount(lab, minlength=len(cen)))
    return cen[order]


def main(alien, n, k=18):
    data = {v: cells(alien, v, n) for v in VIEWS}
    samples = np.concatenate([rgb[occ] for occ, rgb in data.values()])
    cen = quantise(samples, k)
    out = f"media/models-v3/{alien}"
    os.makedirs(out, exist_ok=True)
    print(f"{alien}: {n} blocks tall. Legend (most common first):")
    for i, c in enumerate(cen):
        print(f"  {CHARS[i]}  #%02X%02X%02X" % tuple(int(round(x)) for x in c))
    for v in VIEWS:
        occ, rgb = data[v]
        rows, cols = occ.shape
        print(f"\n== {v}: {cols} wide x {rows} tall (blocks). Row: first..last column, width; then the colour map ==")
        print("      " + "".join(str(c % 10) for c in range(cols)))
        for r in range(rows):
            f = np.nonzero(occ[r])[0]
            line = "".join(CHARS[int(((cen - rgb[r, c]) ** 2).sum(1).argmin())] if occ[r, c] else "." for c in range(cols))
            span = f"{f[0]:2d}..{f[-1]:2d} w{f[-1] - f[0] + 1:2d}" if len(f) else "   empty  "
            print(f"r{r:02d}   {line}   {span}")
        s = 22
        im = Image.new("RGB", ((cols + 2) * s, (rows + 2) * s), (255, 255, 255))
        d = ImageDraw.Draw(im)
        for r in range(rows):
            d.text((2, (r + 1) * s + 5), str(r), fill=(0, 0, 0))
            for c in range(cols):
                if occ[r, c]:
                    d.rectangle([(c + 1) * s, (r + 1) * s, (c + 2) * s - 1, (r + 2) * s - 1], fill=tuple(int(x) for x in rgb[r, c]), outline=(60, 60, 60))
        for c in range(cols):
            d.text(((c + 1) * s + 3, 4), str(c % 100), fill=(0, 0, 0))
        im.save(f"{out}/board_{v}_{n}.png")
    print(f"\nwrote {out}/board_<view>_{n}.png")


main(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]) if len(sys.argv) > 3 else 18)
