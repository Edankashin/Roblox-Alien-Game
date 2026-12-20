"""Silhouette IoU of a rendered model against the Tundra board's views, plus calibration numbers.
python3 -I tools/voxel/method/iou.py <renders_dir> <prefix> [...]   (masks from ref_masks.py are in the r8method scratch folder)
Two scores per view. norm: the model's silhouette is scaled uniformly so its extent along the view's key axis equals the reference's
(height for front/right/back/left, width for top, length for bottom) and centred on the bounding box: it measures the shape.
fit: the bounding box is stretched to the reference's box in both axes: it measures the outline once proportions are forgiven.
Also prints the bounding-box aspect (w/h) of each so the proportion error is visible."""
import sys, json, os
import numpy as np
from PIL import Image
S = os.environ.get("R8", "/private/tmp/claude-501/s/681227793266/scratchpad/r8method")
KEY = {"front": "h", "right": "h", "back": "h", "left": "h", "top": "w", "bottom": "w", "q_front": "h", "q_back": "h"}


def bbox(m):
    ys, xs = np.where(m)
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def load_cand(path, thr=128):
    a = np.array(Image.open(path).convert("RGBA"))[:, :, 3]
    return a > thr


def place(c, r, mode, key):
    """returns candidate mask resampled into the reference's frame (shape of r)"""
    cx0, cy0, cx1, cy1 = bbox(c); rx0, ry0, rx1, ry1 = bbox(r)
    cw, ch, rw, rh = cx1 - cx0, cy1 - cy0, rx1 - rx0, ry1 - ry0
    crop = Image.fromarray((c[cy0:cy1, cx0:cx1] * 255).astype(np.uint8))
    if mode == "fit":
        nw, nh = rw, rh
    else:
        sc = (rh / ch) if key == "h" else (rw / cw)
        nw, nh = max(1, round(cw * sc)), max(1, round(ch * sc))
    crop = np.array(crop.resize((nw, nh), Image.BILINEAR)) > 127
    out = np.zeros_like(r)
    ox = (rx0 + rx1) // 2 - nw // 2
    oy = ry1 - nh if key == "h" else (ry0 + ry1) // 2 - nh // 2   # feet on the same line
    ys0, xs0 = max(oy, 0), max(ox, 0)
    ys1, xs1 = min(oy + nh, r.shape[0]), min(ox + nw, r.shape[1])
    out[ys0:ys1, xs0:xs1] = crop[ys0 - oy:ys1 - oy, xs0 - ox:xs1 - ox]
    return out


def score(cmask, rmask, view, mode):
    p = place(cmask, rmask, mode, KEY[view])
    i = (p & rmask).sum(); u = (p | rmask).sum()
    return i / u, p


def evaluate(rd, prefix, views=("front", "right", "back", "left", "top", "bottom"), keep=False):
    res = {}
    for v in views:
        r = np.load(os.path.join(S, f"refmask_{v}.npy"))
        c = load_cand(os.path.join(rd, f"{prefix}_{v}.png"))
        # candidate renders are 800px with the model at 153.8 px/stud; the reference is in board pixels
        a, pa = score(c, r, v, "norm"); b, pb = score(c, r, v, "fit")
        cx0, cy0, cx1, cy1 = bbox(c); rx0, ry0, rx1, ry1 = bbox(r)
        res[v] = {"iou_norm": round(float(a), 3), "iou_fit": round(float(b), 3),
                  "aspect_cand": round((cx1 - cx0) / (cy1 - cy0), 3), "aspect_ref": round((rx1 - rx0) / (ry1 - ry0), 3)}
        if keep:
            res[v]["_mask"] = pa
    return res


if __name__ == "__main__":
    rd = sys.argv[1]
    for p in sys.argv[2:]:
        r = evaluate(rd, p)
        print(p, json.dumps(r))
        print("  mean norm", round(np.mean([x["iou_norm"] for x in r.values()]), 3), "mean fit", round(np.mean([x["iou_fit"] for x in r.values()]), 3))
