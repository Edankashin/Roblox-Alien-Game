"""Crop the hero figure from each alien concept sheet, flood the background to white,
pad to a square and save 1024x1024 PNGs plus labelled contact sheets.
Run: python3 -I tools/voxel/gen/crop_heroes.py [Species ...]
Boxes, per-entry 'tol' (background colour tolerance), 'step' and 'erase' rects
(original-sheet pixel coords, painted with the background colour first) live in
tools/voxel/gen/hero_crops.json."""
import json, sys, os
from collections import deque
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = os.path.join(ROOT, "media/models-v2/hero-crops")
SIZE, PAD = 1024, 0.08

def border_pixels(a):
    return np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]]).astype(np.int32)

def flood_bg(a, tol, step):
    h, w, _ = a.shape
    bg = np.median(border_pixels(a), axis=0)
    a32 = a.astype(np.int32)
    near = np.abs(a32 - bg).max(axis=2) <= tol
    seen = np.zeros((h, w), bool)
    dq = deque()
    for x in range(w):
        for y in (0, h - 1):
            if near[y, x] and not seen[y, x]:
                seen[y, x] = True; dq.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if near[y, x] and not seen[y, x]:
                seen[y, x] = True; dq.append((y, x))
    while dq:
        y, x = dq.popleft()
        p = a32[y, x]
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and not seen[ny, nx] and near[ny, nx] \
               and np.abs(a32[ny, nx] - p).max() <= step:
                seen[ny, nx] = True; dq.append((ny, nx))
    return seen, bg

def process(name, e):
    im = Image.open(os.path.join(ROOT, e["file"])).convert("RGB")
    W, H = im.size
    x0, y0, x1, y1 = e["box"]
    m = e.get("margin", max(1, int(0.015 * max(x1 - x0, y1 - y0))))
    x0, y0, x1, y1 = max(0, x0 - m), max(0, y0 - m), min(W, x1 + m), min(H, y1 + m)
    crop = np.array(im.crop((x0, y0, x1, y1)))
    bg = np.median(border_pixels(crop), axis=0).astype(np.uint8)
    for ex0, ey0, ex1, ey1 in e.get("erase", []):
        crop[max(0, ey0 - y0):max(0, ey1 - y0), max(0, ex0 - x0):max(0, ex1 - x0)] = bg
    seen, _ = flood_bg(crop, e.get("tol", 28), e.get("step", 14))
    fg = (~seen).astype(np.uint8) * 255
    h, w = fg.shape
    side = int(max(w, h) / (1 - 2 * PAD))
    scale = side / SIZE
    k = (SIZE * (1 - 2 * PAD)) / max(w, h)
    nw, nh = max(1, round(w * k)), max(1, round(h * k))
    img = Image.fromarray(crop).resize((nw, nh), Image.LANCZOS)
    msk = Image.fromarray(fg).resize((nw, nh), Image.BICUBIC)
    canvas = Image.new("RGB", (SIZE, SIZE), "white")
    canvas.paste(img, ((SIZE - nw) // 2, (SIZE - nh) // 2), msk)
    canvas.save(os.path.join(OUT, name + ".png"))
    return canvas

def contact(names):
    per = 12
    for n, i in enumerate(range(0, len(names), per), 1):
        grp = names[i:i + per]
        T = 300
        sheet = Image.new("RGB", (4 * T, 3 * (T + 18)), "white")
        d = ImageDraw.Draw(sheet)
        for j, nm in enumerate(grp):
            t = Image.open(os.path.join(OUT, nm + ".png")).resize((T, T), Image.LANCZOS)
            cx, cy = (j % 4) * T, (j // 4) * (T + 18)
            sheet.paste(t, (cx, cy + 18))
            d.rectangle([cx, cy + 18, cx + T - 1, cy + 18 + T - 1], outline=(200, 200, 200))
            d.text((cx + 4, cy + 3), nm, fill=(0, 0, 0))
        sheet.save(os.path.join(OUT, f"_contact_{n}.jpg"), quality=88)

def main():
    cfg = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "hero_crops.json")))
    os.makedirs(OUT, exist_ok=True)
    only = sys.argv[1:] or list(cfg)
    for nm in only:
        process(nm, cfg[nm])
    contact(list(cfg))
    print("crops:", len(only))

main()
