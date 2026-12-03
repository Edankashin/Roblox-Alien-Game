"""Cut the five Turnaround figures (Front, 3/4 Right, Side, Back, 3/4 Left) from a 1254 px concept sheet of the standard layout, drop the
panel background and the ground shadow, upscale 4x. python3 -I cut_turnaround.py SHEET.jpg OUTDIR [auto | x0,x1,x2,x3,x4,x5]  -> OUTDIR/turn_<name>.png, turn_contact.jpg"""
import sys, os, numpy as np
from PIL import Image
from scipy import ndimage as ndi
sheet, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
A = np.array(Image.open(sheet).convert("RGB")).astype(int)
boxes = {"front": (12, 975, 152, 1152), "q3right": (160, 975, 300, 1152), "side": (288, 975, 408, 1152), "back": (402, 975, 522, 1152), "q3left": (516, 975, 650, 1152)}
# figure boxes from the sheet itself: columns of the row strip with no figure pixels are gaps; the four widest gaps split the five figures
strip = A[975:1152, 5:655]; sbg = np.median(np.concatenate([strip[0], strip[-1]]), 0); sfg = np.sqrt(((strip - sbg) ** 2).sum(-1)) > 40
cols = ndi.binary_opening(sfg, iterations=1)[:150].sum(0) > 1   # upper part only, so ground shadows do not bridge the gaps
gaps = []; x = 0
while x < len(cols):
    if not cols[x]:
        e = x
        while e < len(cols) and not cols[e]: e += 1
        if x > 20 and e < len(cols) - 20: gaps.append((e - x, (x + e) // 2))
        x = e
    else: x += 1
if len(gaps) >= 4 and len(sys.argv) > 3 and sys.argv[3] == 'auto':   # opt-in: the fixed boxes suit most sheets
    cuts = sorted(c for _, c in sorted(gaps, reverse=True)[:4]); edges = [0] + cuts + [len(cols)]
    boxes = {n: (5 + edges[i], 975, 5 + edges[i + 1], 1152) for i, n in enumerate(boxes)}
if len(sys.argv) > 3 and ',' in sys.argv[3]:   # six x edges read off the sheet by hand, for sheets whose figures crowd each other
    e = [int(v) for v in sys.argv[3].split(',')]; boxes = {n: (e[i], 975, e[i + 1], 1152) for i, n in enumerate(boxes)}
ims = []
for n, (x0, y0, x1, y1) in boxes.items():
    c = A[y0:y1, x0:x1]; bg = np.median(np.concatenate([c[0], c[-1], c[:, 0], c[:, -1]]), 0)
    cand = np.sqrt(((c - bg) ** 2).sum(-1)) < 34; lab, k = ndi.label(cand)
    edge = set(lab[0]) | set(lab[-1]) | set(lab[:, 0]) | set(lab[:, -1]); fg = ~np.isin(lab, [e for e in edge if e]); fg = ndi.binary_opening(fg, iterations=1)
    l2, k2 = ndi.label(fg)
    if k2: fg = l2 == (1 + int(np.argmax(ndi.sum(fg, l2, range(1, k2 + 1)))))
    fg = ndi.binary_fill_holes(fg); a = np.dstack([c.astype(np.uint8), (fg * 255).astype(np.uint8)])
    i = Image.fromarray(a, "RGBA"); i = i.crop(i.getbbox()); i = i.resize((i.width * 4, i.height * 4), Image.LANCZOS); a = np.array(i); h = a.shape[0]
    rgb = a[..., :3].astype(float) / 255; mx, mn = rgb.max(-1), rgb.min(-1); sat = (mx - mn) / (mx + 1e-6); r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    pink = (r > g) & (g >= b - 0.02) & (sat > 0.08) & (sat < 0.45) & (mx > 0.6) & (r - b > 0.06) & (g < 0.86)   # the dusty pink ground shadow
    a[pink & (np.arange(h)[:, None] > h * 0.86), 3] = 0
    m = a[..., 3] > 127; l, k = ndi.label(m)
    if k > 1: s = ndi.sum(m, l, range(1, k + 1)); a[~np.isin(l, [j + 1 for j, v in enumerate(s) if v > 200]), 3] = 0
    i = Image.fromarray(a, "RGBA"); i = i.crop(i.getbbox()); i.save(f"{out}/turn_{n}.png"); ims.append(i)
W = sum(i.width for i in ims) + 60; H = max(i.height for i in ims) + 20; s = Image.new("RGB", (W, H), (60, 200, 60)); x = 10
for i in ims: s.paste(i, (x, 10), i); x += i.width + 10
s.resize((W // 2, H // 2)).save(f"{out}/turn_contact.jpg", quality=85)
