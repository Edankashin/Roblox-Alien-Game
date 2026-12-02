#!/usr/bin/env python3
"""Measuring tools for the three model checkers of the B63 rebuild (colour, silhouette, size). Plain Python with Pillow and numpy.

  python3 -I tools/voxel/checks.py palette IMG [--box x0,y0,x1,y1] [--mask MASK] [--k 10]
        dominant colours of a reference (or a render) as hex with their share; --mask keeps only the creature's pixels
  python3 -I tools/voxel/checks.py mask IMG OUT [--box ...] [--seeds x,y;x,y] [--tol 38] [--drop HEX,HEX] [--keep HEX,HEX --keeptol 60]
        a creature mask from a reference: flood fill the background from the seeds (default the box corners) within --tol (RGB distance),
        --drop also removes pixels near those colours (a grass base, a pedestal); white = creature
  python3 -I tools/voxel/checks.py hsvmask IMG OUT [--box ...] [--sat 0.32] [--keep-blobs 3]
        a creature mask on a soft pastel background by hue and saturation (the concept sheets), largest blobs kept, holes filled
  python3 -I tools/voxel/checks.py boxes REPORT_JSON REF_BOXES_JSON [VIEW]
        each part's box in a view against the same part marked on the reference, with the move and scale that would fix it
  python3 -I tools/voxel/checks.py iou MODEL_PNG REF_MASK [--out overlay.png] [--flip]
        silhouette overlap: the model render's alpha against the reference mask, both cropped to their bounds and scaled to the same
        height, centred on x; prints IoU and the share of each that the other misses; --out writes green = both, red = only the reference
        (missing on the model), blue = only the model (extra); --flip mirrors the model left to right
  python3 -I tools/voxel/checks.py colours REPORT_JSON REF_HEX,REF_HEX,...
        every colour the model uses against the reference palette: nearest reference colour and its distance (CIE76 delta E)
  python3 -I tools/voxel/checks.py parts REPORT_JSON
        each part's bounds as a fraction of the model's height (width, height, depth, and its centre), for comparing with the reference
  python3 -I tools/voxel/checks.py measure MASK
        the mask's bounding box and its width/height ratio, plus the widths of its rows at 10 heights (bottom to top)
"""
from __future__ import annotations

import json
import sys

import numpy as np
from PIL import Image


def hx(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=float)


def to_lab(rgb):
    c = np.asarray(rgb, dtype=float) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def opt(args, name, default=None):
    if name in args:
        i = args.index(name)
        return args[i + 1]
    return default


def crop(im, box):
    if box:
        x0, y0, x1, y1 = [int(v) for v in box.split(",")]
        return im.crop((x0, y0, x1, y1))
    return im


def cmd_palette(a):
    im = crop(Image.open(a[0]).convert("RGBA"), opt(a, "--box"))
    px = np.asarray(im, dtype=float)
    keep = px[..., 3] > 128
    if opt(a, "--mask"):
        mk = crop(Image.open(opt(a, "--mask")).convert("L"), opt(a, "--box"))
        keep &= np.asarray(mk) > 128
    rgb = px[keep][:, :3]
    if len(rgb) == 0:
        print("no pixels")
        return 1
    k = int(opt(a, "--k", 10))
    rng = np.random.default_rng(1)
    sample = rgb[rng.choice(len(rgb), min(len(rgb), 40000), replace=False)]
    cent = sample[rng.choice(len(sample), k, replace=False)]
    for _ in range(25):
        lab_s, lab_c = to_lab(sample), to_lab(cent)
        lab_d = ((lab_s[:, None, :] - lab_c[None, :, :]) ** 2).sum(-1)
        lab = lab_d.argmin(1)
        for j in range(k):
            if (lab == j).any():
                cent[j] = sample[lab == j].mean(0)
    share = np.bincount(lab, minlength=k) / len(lab)
    for j in np.argsort(-share):
        print("#%02X%02X%02X  %5.1f%%" % (*[int(round(v)) for v in cent[j]], 100 * share[j]))
    return 0


def cmd_mask(a):
    im = crop(Image.open(a[0]).convert("RGB"), opt(a, "--box"))
    px = np.asarray(im, dtype=float)
    h, w, _ = px.shape
    tol = float(opt(a, "--tol", 38))
    seeds = [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]
    if opt(a, "--seeds"):
        seeds = [tuple(int(v) for v in s.split(",")) for s in opt(a, "--seeds").split(";")]
    # the background's colours: k-means of the frame's border pixels (and the seeds); a pixel is background when it is within --tol of
    # one of them and connected to the border through such pixels (a fixed palette, so a gradient cannot drift into the creature)
    border = np.concatenate([px[0], px[-1], px[:, 0], px[:, -1]] + [px[sy:sy + 1, sx] for sx, sy in seeds])
    k = min(int(opt(a, "--bgk", 12)), len(border))
    rng = np.random.default_rng(2)
    cent = border[rng.choice(len(border), k, replace=False)].copy()
    for _ in range(20):
        lab = ((border[:, None] - cent[None]) ** 2).sum(-1).argmin(1)
        for j in range(k):
            if (lab == j).any():
                cent[j] = border[lab == j].mean(0)
    near = np.sqrt(((px[:, :, None, :] - cent[None, None]) ** 2).sum(-1)).min(-1) <= tol
    bg = np.zeros((h, w), bool)
    stack = [(x, 0) for x in range(w)] + [(x, h - 1) for x in range(w)] + [(0, y) for y in range(h)] + [(w - 1, y) for y in range(h)]
    stack += list(seeds)
    while stack:
        x, y = stack.pop()
        if x < 0 or y < 0 or x >= w or y >= h or bg[y, x] or not near[y, x]:
            continue
        bg[y, x] = True
        stack.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    fg = ~bg
    if opt(a, "--keep"):
        # the creature's own colours instead: a pixel within --keeptol of one of them, then the holes filled (the reference's
        # outline and shading gaps inside the body), for references painted over a busy background
        kt = float(opt(a, "--keeptol", 60))
        keep = np.zeros((h, w), bool)
        for c in opt(a, "--keep").split(","):
            keep |= np.sqrt(((px - hx(c)) ** 2).sum(-1)) <= kt
        outside = np.zeros((h, w), bool)
        stack = [(x, 0) for x in range(w)] + [(x, h - 1) for x in range(w)] + [(0, y) for y in range(h)] + [(w - 1, y) for y in range(h)]
        while stack:
            x, y = stack.pop()
            if x < 0 or y < 0 or x >= w or y >= h or outside[y, x] or keep[y, x]:
                continue
            outside[y, x] = True
            stack.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
        fg = ~outside
    for d in (opt(a, "--drop") or "").split(","):
        if d:
            fg &= np.sqrt(((px - hx(d)) ** 2).sum(-1)) > tol
    Image.fromarray((fg * 255).astype(np.uint8)).save(a[1])
    print("mask %s: %d of %d pixels are creature" % (a[1], fg.sum(), fg.size))
    return 0


def cmd_hsvmask(a):
    """A mask for a creature on a soft pastel background: saturated colours (not the background's peach-pink hues), clean whites and
    near-blacks are creature; then the largest connected blobs are kept (--keep-blobs N, default 3) and their holes filled."""
    im = crop(Image.open(a[0]).convert("RGB"), opt(a, "--box"))
    hsv = np.asarray(im.convert("HSV"), dtype=float) / 255.0
    rgb = np.asarray(im, dtype=float)
    h, s_, v = hsv[..., 0] * 360, hsv[..., 1], hsv[..., 2]
    peach = ((h < 45) | (h > 320)) & (s_ < 0.45)
    fg = ((s_ > float(opt(a, "--sat", 0.32))) & ~peach) | ((s_ < 0.06) & (v > 0.9)) | (v < 0.3)
    H, W = fg.shape
    lab = np.zeros((H, W), np.int32)
    sizes = []
    for y0 in range(H):
        for x0 in range(W):
            if fg[y0, x0] and not lab[y0, x0]:
                n = len(sizes) + 1
                stack, count = [(x0, y0)], 0
                lab[y0, x0] = n
                while stack:
                    x, y = stack.pop()
                    count += 1
                    for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                        if 0 <= nx < W and 0 <= ny < H and fg[ny, nx] and not lab[ny, nx]:
                            lab[ny, nx] = n
                            stack.append((nx, ny))
                sizes.append(count)
    keep = set(int(i) + 1 for i in np.argsort(sizes)[::-1][: int(opt(a, "--keep-blobs", 3))])
    m = np.isin(lab, list(keep))
    outside = np.zeros_like(m)
    stack = [(x, 0) for x in range(W)] + [(x, H - 1) for x in range(W)] + [(0, y) for y in range(H)] + [(W - 1, y) for y in range(H)]
    while stack:
        x, y = stack.pop()
        if x < 0 or y < 0 or x >= W or y >= H or outside[y, x] or m[y, x]:
            continue
        outside[y, x] = True
        stack.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    m = ~outside
    Image.fromarray((m * 255).astype(np.uint8)).save(a[1])
    print("hsvmask %s: %d creature pixels of %d" % (a[1], m.sum(), m.size))
    return 0


def cmd_boxes(a):
    """Compare each part's box in a view (report.json "projected", from assemble.py) with the same part's box marked on the reference
    (a JSON of {part: [x0, y0, x1, y1]} in reference pixels, plus "_whole" for the creature's whole box). Both are normalised to the whole
    creature's height, left/top at 0, so the numbers say where each part sits and how big it is in the reference's own frame."""
    rep = json.loads(open(a[0]).read())
    view = a[2] if len(a) > 2 else "bench"
    model = rep["projected"][view]
    ref = json.loads(open(a[1]).read())
    W0, H0, W1, H1 = ref["_whole"]
    hh = H1 - H0
    print("%-8s %-28s %-28s %s" % ("part", "reference x0 y0 x1 y1", "model x0 y0 x1 y1", "fix (fractions of height: move centre, scale)"))
    for name, b in ref.items():
        if name.startswith("_") or name not in model:
            continue
        r = [(b[0] - W0) / hh, (b[1] - H0) / hh, (b[2] - W0) / hh, (b[3] - H0) / hh]
        m = model[name]
        dcx, dcy = (r[0] + r[2] - m[0] - m[2]) / 2, (r[1] + r[3] - m[1] - m[3]) / 2
        sw, sh = (r[2] - r[0]) / max(1e-6, m[2] - m[0]), (r[3] - r[1]) / max(1e-6, m[3] - m[1])
        print("%-8s %-28s %-28s move x %+.3f y %+.3f  size w x%.2f h x%.2f" % (name, " ".join("%.2f" % v for v in r),
              " ".join("%.2f" % v for v in m), dcx, dcy, sw, sh))
    print("whole: reference w/h %.3f, model w/h %.3f" % ((W1 - W0) / hh, model["_whole"][2]))
    return 0


def bbox(m):
    ys, xs = np.nonzero(m)
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def norm(m, H=400):
    x0, y0, x1, y1 = bbox(m)
    c = Image.fromarray((m[y0:y1, x0:x1] * 255).astype(np.uint8))
    w = max(1, round(c.width * H / c.height))
    return np.asarray(c.resize((w, H), Image.NEAREST)) > 127


def cmd_iou(a):
    model = np.asarray(Image.open(a[0]).convert("RGBA"))[..., 3] > 128
    if "--flip" in a:
        model = model[:, ::-1]
    ref = np.asarray(Image.open(a[1]).convert("L")) > 128
    m, r = norm(model), norm(ref)
    W = max(m.shape[1], r.shape[1])
    def pad(x):
        out = np.zeros((x.shape[0], W), bool)
        off = (W - x.shape[1]) // 2
        out[:, off:off + x.shape[1]] = x
        return out
    m, r = pad(m), pad(r)
    inter, union = (m & r).sum(), (m | r).sum()
    print("IoU %.3f   missing (in reference, not in model) %.1f%%   extra (in model, not in reference) %.1f%%   width/height model %.3f ref %.3f"
          % (inter / union, 100 * (r & ~m).sum() / r.sum(), 100 * (m & ~r).sum() / m.sum(),
             (lambda b: (b[2] - b[0]) / (b[3] - b[1]))(bbox(model)), (lambda b: (b[2] - b[0]) / (b[3] - b[1]))(bbox(ref))))
    if opt(a, "--out"):
        img = np.zeros(m.shape + (3,), np.uint8) + 255
        img[m & r] = (90, 200, 90)
        img[r & ~m] = (230, 60, 60)
        img[m & ~r] = (60, 110, 240)
        Image.fromarray(img).save(opt(a, "--out"))
    return 0


def cmd_colours(a):
    rep = json.loads(open(a[0]).read())
    refs = [h.strip() for h in a[1].split(",") if h.strip()]
    rl = to_lab(np.array([hx(h) for h in refs]))
    total = sum(rep["colours"].values())
    for c, n in sorted(rep["colours"].items(), key=lambda kv: -kv[1]):
        d = np.sqrt(((rl - to_lab(hx(c))) ** 2).sum(-1))
        j = d.argmin()
        print("#%s  %5.1f%% of cells  nearest #%s  dE %.1f%s" % (c, 100 * n / total, refs[j].lstrip("#").upper(), d[j],
                                                              "" if d[j] < 6 else "   <- off palette"))
    return 0


def cmd_parts(a):
    rep = json.loads(open(a[0]).read())
    H = rep["height"]
    print("height %.3f studs, size %s, %d cells, %d triangles" % (H, rep["size"], rep["cells"], rep["triangles"]))
    for name, p in rep["parts"].items():
        lo, hi = p["bounds"]
        print("%-22s w %.3f h %.3f d %.3f  centre x %.3f y %.3f z %.3f  (fractions of height)" % (
            name, (hi[0] - lo[0]) / H, (hi[1] - lo[1]) / H, (hi[2] - lo[2]) / H,
            (lo[0] + hi[0]) / 2 / H, (lo[1] + hi[1]) / 2 / H, (lo[2] + hi[2]) / 2 / H))
    return 0


def cmd_measure(a):
    m = np.asarray(Image.open(a[0]).convert("L")) > 128
    x0, y0, x1, y1 = bbox(m)
    print("bounds x %d..%d y %d..%d  w %d h %d  w/h %.3f" % (x0, x1, y0, y1, x1 - x0, y1 - y0, (x1 - x0) / (y1 - y0)))
    for k in range(10):
        y = y1 - 1 - int((y1 - y0 - 1) * k / 9)
        row = np.nonzero(m[y])[0]
        print("  at %3d%% of height: width %.3f of height" % (k * 100 // 9, (row.max() - row.min() + 1) / (y1 - y0) if len(row) else 0))
    return 0


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    return {"palette": cmd_palette, "mask": cmd_mask, "iou": cmd_iou, "colours": cmd_colours, "parts": cmd_parts,
            "measure": cmd_measure, "hsvmask": cmd_hsvmask, "boxes": cmd_boxes}[sys.argv[1]](sys.argv[2:])


if __name__ == "__main__":
    sys.exit(main())
