"""Cut clean multi-view generator inputs from an alien candidate board. No pixels are painted.
Single: python3 -I cut_gen_inputs.py BOARD OUTDIR --hero x0,y0,x1,y1 --front x0,y0,x1,y1 --right .. --back .. [--left ..]
        options: --tol N (panel colour tolerance, default 30), --minfrac F (keep parts >= F*largest, default 0.05),
        --erase x0,y0,x1,y1 (box-local, repeatable, hero), --cutrow Y (hero: drop rows below Y, box-local), --noshadow
Batch:  python3 -I cut_gen_inputs.py --config tools/voxel/gen/gen_inputs_rest.json [--only Folder ...]
        config entry: {"board": "<BoardName>", "hero": [box], "views": {"front": [box], ...}, optional keys:
        tol, minfrac, erase [[x0,y0,x1,y1]] and polys [[[x,y]..]] (hero box-local erase), cutrow, noshadow,
        shthr (shadow darkness below panel colour, default 0.06), shy (no shadow removal above this height fraction),
        feettrim (drop pale rows below the last solid row), ringopen k (opening removes thin pale ground rings),
        ndil (hero component merge radius), vndil, vtol, vminfrac, verase {view: [[box-local rects]]}, vcut {view: row}}
Method: flood from the crop border on the panel colour, trim 1 px fringe, drop low-saturation ground shadow near the feet,
drop small detached components, then premultiplied Lanczos resize (hero 2x, views 4x). Writes hero.png and gen_<view>.png
in <Folder>/board1/. gen_right = figure facing image-left, gen_left = facing image-right; a missing left is the mirrored right."""
import sys, os, json, argparse
from collections import deque
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

def flood(a, tol):
    h, w, _ = a.shape
    a32 = a.astype(np.int32)
    b = np.concatenate([a32[0], a32[-1], a32[:, 0], a32[:, -1]])
    bg = np.median(b, axis=0)
    near = np.abs(a32 - bg).max(axis=2) <= tol
    lab, n = ndi.label(near)
    ids = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    return np.isin(lab, list(ids)), bg

def cut(crop, tol=30, minfrac=0.05, erase=(), cutrow=None, shadow=True, ndil=7, shthr=0.06, shy=0.6, polys=(), feettrim=False, ringopen=0):
    a = np.array(crop.convert("RGB"))
    bgfill = np.median(np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]]), axis=0).astype(np.uint8)
    for x0, y0, x1, y1 in erase:
        a[max(0, y0):max(0, y1), max(0, x0):max(0, x1)] = bgfill
    if polys:
        from PIL import ImageDraw
        pm = Image.new("L", (a.shape[1], a.shape[0]), 0)
        for pl in polys:
            ImageDraw.Draw(pm).polygon([tuple(p) for p in pl], fill=255)
        a[np.array(pm) > 0] = bgfill
    if cutrow is not None:
        a[cutrow:] = bgfill
    bgm, bg = flood(a, tol)
    fg = ~bgm
    fg = ndi.binary_erosion(fg, iterations=1)
    if shadow:
        f = a.astype(np.float32) / 255
        mx, mn = f.max(2), f.min(2)
        sat = (mx - mn) / np.maximum(mx, 1e-3)
        bgv = bg.max() / 255
        sh = fg & (sat < 0.12) & (mx > 0.25) & (mx < bgv - shthr)
        rows = np.where(fg.any(1))[0]
        sh[:int(rows.min() + shy * (rows.max() - rows.min()))] = False  # shadow only near the feet
        lab, n = ndi.label(sh)
        touch = ndi.binary_dilation(~fg, iterations=2)
        ids = np.unique(lab[touch & sh]); ids = ids[ids > 0]
        rm = np.isin(lab, ids)
        fg &= ~rm
    if feettrim:  # pale ground ring: drop rows below the last row that still has solid (saturated or dark) pixels
        f = a.astype(np.float32) / 255
        solid = fg & (((f.max(2) - f.min(2)) > 0.25) | (f.max(2) < 0.6))
        rows = np.where(solid.sum(1) >= 6)[0]
        fg[rows.max() + 3:] = False
    if ringopen:  # thin pale ground ring near the feet: opening removes pale pixels that are only a few px wide
        f = a.astype(np.float32) / 255
        solid = (f.max(2) - f.min(2)) > 0.25
        solid |= f.max(2) < 0.6
        pale = fg & ~solid
        op = ndi.binary_opening(pale, structure=np.ones((2 * ringopen + 1,) * 2, bool))
        rws = np.where(fg.any(1))[0]
        low = np.zeros_like(fg); low[int(rws.min() + shy * (rws.max() - rws.min())):] = True
        fg &= ~(low & pale & ~op)
    # drop small detached components
    lab, n = ndi.label(ndi.binary_dilation(fg, iterations=ndil))
    if n > 1:
        sizes = ndi.sum(fg, lab, range(1, n + 1))
        keep = [i + 1 for i, s in enumerate(sizes) if s >= minfrac * sizes.max()]
        fg &= np.isin(lab, keep)
    ys, xs = np.where(fg)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    pad = 2
    rgba = np.dstack([a, fg.astype(np.uint8) * 255])[max(0, y0 - pad):y1 + pad, max(0, x0 - pad):x1 + pad]
    return Image.fromarray(rgba, "RGBA")

def resize(im, k):
    a = np.array(im).astype(np.float32)
    al = a[..., 3:] / 255
    pm = np.dstack([a[..., :3] * al, a[..., 3:]])
    W, H = im.size[0] * k, im.size[1] * k
    ch = [Image.fromarray(pm[..., i]).resize((W, H), Image.LANCZOS) for i in range(4)]
    o = np.dstack([np.array(c) for c in ch]).astype(np.float32)
    al = np.clip(o[..., 3:] / 255, 0, 1)
    rgb = np.where(al > 0.003, o[..., :3] / np.maximum(al, 1e-3), 0)
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), np.clip(o[..., 3:], 0, 255)]).astype(np.uint8), "RGBA")

def run(board, out, hero=None, views=None, tol=30, minfrac=0.05, erase=(), cutrow=None, shadow=True,
        vtol=None, vminfrac=0.05, verase=None, vcut=None, hero_ndil=7, shthr=0.06, shy=0.6, polys=(), feettrim=False, ringopen=0, vndil=5):
    im = Image.open(board).convert("RGB")
    os.makedirs(out, exist_ok=True)
    if hero:
        h = cut(im.crop(tuple(hero)), tol, minfrac, [tuple(e) for e in erase], cutrow, shadow, hero_ndil, shthr, shy, polys, feettrim, ringopen)
        resize(h, 2).save(os.path.join(out, "hero.png"))
    views = dict(views or {})
    res = {}
    for name in ("front", "right", "back", "left"):
        if name not in views:
            continue
        ve = [tuple(e) for e in (verase or {}).get(name, [])]
        v = cut(im.crop(tuple(views[name])), vtol if vtol is not None else tol, vminfrac, ve,
                (vcut or {}).get(name), shadow, vndil, shthr, shy, (), feettrim, ringopen)
        res[name] = v
    if "left" not in res and "right" in res:
        res["left"] = res["right"].transpose(Image.FLIP_LEFT_RIGHT)
    for name, v in res.items():
        resize(v, 4).save(os.path.join(out, f"gen_{name}.png"))
    return res

def box(s): return [int(x) for x in s.split(",")]

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("board", nargs="?"); ap.add_argument("out", nargs="?")
    ap.add_argument("--config"); ap.add_argument("--only", nargs="*")
    ap.add_argument("--hero", type=box)
    for v in ("front", "right", "back", "left"): ap.add_argument("--" + v, type=box)
    ap.add_argument("--tol", type=int, default=30); ap.add_argument("--vtol", type=int)
    ap.add_argument("--minfrac", type=float, default=0.05); ap.add_argument("--vminfrac", type=float, default=0.05)
    ap.add_argument("--erase", type=box, action="append", default=[])
    ap.add_argument("--cutrow", type=int); ap.add_argument("--noshadow", action="store_true")
    a = ap.parse_args()
    if a.config:
        root = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
        cfg = json.load(open(a.config))
        for folder, c in cfg.items():
            if a.only and folder not in a.only: continue
            board = os.path.join(root, "media/alien-production-v4/aliens", c["board"], "candidate_board.png")
            out = os.path.join(root, "media/models-v2", folder, "board1")
            run(board, out, c.get("hero"), c.get("views"), c.get("tol", 30), c.get("minfrac", 0.05),
                c.get("erase", []), c.get("cutrow"), not c.get("noshadow", False), c.get("vtol"),
                c.get("vminfrac", 0.05), c.get("verase"), c.get("vcut"), c.get("ndil", 7),
                c.get("shthr", 0.06), c.get("shy", 0.6), c.get("polys", []), c.get("feettrim", False), c.get("ringopen", 0), c.get("vndil", 5))
            print("done", folder)
    else:
        views = {v: getattr(a, v) for v in ("front", "right", "back", "left") if getattr(a, v)}
        run(a.board, a.out, a.hero, views, a.tol, a.minfrac, a.erase, a.cutrow, not a.noshadow, a.vtol, a.vminfrac)

if __name__ == "__main__":
    main()
