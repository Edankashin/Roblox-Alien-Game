"""Per-part comparison sheets and numbers for a rendered tag (run after render_cli.py).
python3 -I tools/voxel/hand/partsheet.py Pebblet r1
For every part it finds where the part shows in each of the four side views (from the model's own part ids), cuts the same
region (as a fraction of the figure, padded) out of the board figure and out of the render, and writes
media/models-v3/<Alien>/<tag>_part_<part>.jpg: one row per view, board on the left, model on the right. A part hidden in a
view has no row. It also writes <tag>_whole.jpg (all five board figures over the renders, with the outline difference) and
prints, and saves in <tag>_cmp.json, per view: the model's size in cubes, the board's width-to-height ratio against the
model's, the outline overlap (IoU, after stretching the board to the model's box), per part the mean colour distance
(0-255) between the board and the model inside the part's region, and whether the model is one connected piece."""
import sys, os, json, importlib
import numpy as np
from PIL import Image, ImageDraw

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
VIEWS = ("front", "right", "back", "left")


def project(g, view):
    """first cube hit from the view: (colour index, part id) images, row 0 = top, plus bbox-cropped"""
    v, p = g.v, g.part
    if view in ("front", "back"):
        a, b = (v, p) if view == "front" else (v[:, ::-1, :], p[:, ::-1, :])
        first = (a > 0).argmax(1)
        any_ = (a > 0).any(1)
        ci = np.take_along_axis(a, first[:, None, :], 1)[:, 0, :]
        pi = np.take_along_axis(b, first[:, None, :], 1)[:, 0, :]
        if view == "back":
            ci, pi, any_ = ci[::-1], pi[::-1], any_[::-1]
    else:
        a, b = (v[::-1], p[::-1]) if view == "right" else (v, p)
        first = (a > 0).argmax(0)
        any_ = (a > 0).any(0)
        ci = np.take_along_axis(a, first[None], 0)[0]
        pi = np.take_along_axis(b, first[None], 0)[0]
        if view == "left":
            ci, pi, any_ = ci[::-1], pi[::-1], any_[::-1]
    ci, pi = np.where(any_, ci, 0).T[::-1], np.where(any_, pi, 0).T[::-1]
    ys, xs = np.nonzero(ci)
    sl = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
    return ci[sl], pi[sl]


def figure(path):
    im = Image.open(path).convert("RGBA")
    im = im.crop(im.getchannel("A").point(lambda a: 255 if a > 128 else 0).getbbox())
    bg = Image.new("RGBA", im.size, (255, 255, 255, 255)); bg.alpha_composite(im)
    return bg.convert("RGB"), np.asarray(im)[..., 3] > 128


def components(g):
    f = g.v > 0
    seen = np.zeros_like(f)
    n = 0
    for start in zip(*np.nonzero(f)):
        if seen[start]:
            continue
        n += 1
        stack = [start]; seen[start] = True
        while stack:
            i, j, k = stack.pop()
            for d in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)):
                q = (i + d[0], j + d[1], k + d[2])
                if all(0 <= q[t] < f.shape[t] for t in range(3)) and f[q] and not seen[q]:
                    seen[q] = True; stack.append(q)
    return n


def crop_frac(im, box):
    w, h = im.size
    return im.crop((int(box[0] * w), int(box[1] * h), max(int(box[2] * w), int(box[0] * w) + 1), max(int(box[3] * h), int(box[1] * h) + 1)))


def fit(im, h, wmax=700):
    w = max(1, int(im.width * h / im.height))
    if w > wmax:
        h, w = max(1, int(h * wmax / w)), wmax
    return im.resize((w, h), Image.NEAREST if im.width < 200 else Image.LANCZOS)


def main(alien, tag):
    mod = importlib.import_module(alien.lower())
    g = mod.build()
    out = f"media/models-v3/{alien}"
    rgb = np.array([[255, 255, 255]] + [[int(c * 255) for c in t] for t in g.rgb], float)
    report = {"components": components(g), "views": {}, "parts": {}}
    rows = {name: [] for name in g.parts[1:]}
    whole_top, whole_bot = [], []
    for view in VIEWS:
        ci, pi = project(g, view)
        mh, mw = ci.shape
        board, bmask = figure(f"media/models-v2/{alien}/board1/gen_{view}.png")
        rend, _ = figure(f"{out}/{tag}_{view}.png")
        bsmall = np.asarray(Image.fromarray((bmask * 255).astype(np.uint8)).resize((mw, mh), Image.BOX)) > 127
        bcol = np.asarray(board.resize((mw, mh), Image.BOX)).astype(float)
        occ = ci > 0
        iou = float((occ & bsmall).sum() / max(1, (occ | bsmall).sum()))
        dist = np.sqrt(((bcol - rgb[ci]) ** 2).sum(-1))
        report["views"][view] = {"model_cubes_w_h": [int(mw), int(mh)], "model_w_over_h": round(mw / mh, 3),
                                 "board_w_over_h": round(board.width / board.height, 3), "outline_iou": round(iou, 3),
                                 "board_only_cells": int((bsmall & ~occ).sum()), "model_only_cells": int((occ & ~bsmall).sum())}
        diff = np.full((mh, mw, 3), 255, np.uint8)
        diff[occ & bsmall] = (200, 200, 200); diff[bsmall & ~occ] = (230, 40, 40); diff[occ & ~bsmall] = (40, 90, 230)
        whole_top.append(fit(board, 380)); whole_bot.append((fit(rend, 380), fit(Image.fromarray(diff), 380)))
        for idx, name in enumerate(g.parts):
            if idx == 0:
                continue
            ys, xs = np.nonzero(pi == idx)
            if len(ys) < 2:
                continue
            pad_x, pad_y = max(3, (xs.max() - xs.min() + 1) * 0.5), max(3, (ys.max() - ys.min() + 1) * 0.5)
            box = (max(0, (xs.min() - pad_x) / mw), max(0, (ys.min() - pad_y) / mh), min(1, (xs.max() + 1 + pad_x) / mw), min(1, (ys.max() + 1 + pad_y) / mh))
            sel = (pi == idx) & bsmall
            report["parts"].setdefault(name, {})[view] = {"cells_seen": int(len(ys)), "colour_distance": round(float(dist[sel].mean()), 1) if sel.any() else None}
            rows[name].append((view, fit(crop_frac(board, box), 340), fit(crop_frac(rend, box), 340)))
    for name, rs in rows.items():
        if not rs:
            report["parts"].setdefault(name, {})["hidden"] = True
            continue
        w = max(a.width + b.width for _, a, b in rs) + 30
        sheet = Image.new("RGB", (w, sum(max(a.height, b.height) + 26 for _, a, b in rs)), (255, 255, 255))
        d = ImageDraw.Draw(sheet); y = 0
        for view, a, b in rs:
            d.text((4, y + 6), f"{name} / {view}: board (left), model (right)", fill=(0, 0, 0))
            sheet.paste(a, (0, y + 26)); sheet.paste(b, (a.width + 30, y + 26)); y += max(a.height, b.height) + 26
        sheet.save(f"{out}/{tag}_part_{name}.jpg", quality=90)
    hb, _ = figure(f"media/models-v2/{alien}/board1/hero.png"); hr, _ = figure(f"{out}/{tag}_hero.png")
    cols = [(fit(hb, 380), fit(hr, 380), None)] + [(t, b[0], b[1]) for t, b in zip(whole_top, whole_bot)]
    ws = [max(c[0].width, c[1].width, c[2].width if c[2] else 0) + 12 for c in cols]
    sheet = Image.new("RGB", (sum(ws), 380 * 3 + 20), (255, 255, 255))
    d = ImageDraw.Draw(sheet); x = 0
    for (t, b, df), w, nm in zip(cols, ws, ("hero",) + VIEWS):
        d.text((x + 4, 4), nm, fill=(0, 0, 0))
        sheet.paste(t, (x, 20)); sheet.paste(b, (x, 400))
        if df:
            sheet.paste(df, (x, 780))
        x += w
    sheet.save(f"{out}/{tag}_whole.jpg", quality=90)
    json.dump(report, open(f"{out}/{tag}_cmp.json", "w"), indent=1)
    print(json.dumps(report, indent=1))
    print(f"wrote {out}/{tag}_whole.jpg (rows: board, model, outline difference: red = board only, blue = model only) and {tag}_part_<part>.jpg")


main(sys.argv[1], sys.argv[2])
