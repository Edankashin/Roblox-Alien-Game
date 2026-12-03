"""Three checks of a render against the reference, in the same 1024 frame.
python3 -I zap_checks.py REF.jpg REF_MASK.png RENDER_RGBA.png BOXES.json OUT.json
COLOUR: per part, top-4 dominant colours of the reference (Lab k-means on masked pixels) -> delta E to nearest model dominant (k=8).
SHAPE: whole-figure IoU (frame-exact, and bbox-normalised like checks.py iou) and per-part box IoU.
SIZE: per part content bbox (mask pixels in the part box) width/height/centre as fractions of the whole figure, reference vs model."""
import sys, json, numpy as np, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from zap_palette import to_lab
from PIL import Image
from scipy.cluster.vq import kmeans2
ref = np.array(Image.open(sys.argv[1]).convert("RGB")); rm = np.array(Image.open(sys.argv[2]).convert("L")) > 127
rr = np.array(Image.open(sys.argv[3]).convert("RGBA")); mm = rr[..., 3] > 127; mod = rr[..., :3]
boxes = json.load(open(sys.argv[4]))
from scipy import ndimage as ndi
def pure(img, m):
    # flat-colour pixels only (edge blends of anti-aliasing and the picture's own softness are not palette colours)
    lab = to_lab(img.astype(float)); ok = m.copy()
    for ch in range(3):
        ok &= (ndi.maximum_filter(lab[..., ch], 3) - ndi.minimum_filter(lab[..., ch], 3)) < 7
    return ok
def hx(c): return "%02X%02X%02X" % tuple(int(v) for v in c)
def dom(img, m, k, seed=0):
    px = img[m].astype(float)
    if len(px) < 40: return [], np.zeros((0, 3))
    if len(px) > 20000: px = px[np.random.default_rng(seed).choice(len(px), 20000, replace=False)]
    lab = to_lab(px); np.random.seed(seed)
    cen, lbl = kmeans2(lab, k, minit="++", seed=seed)
    sh = np.bincount(lbl, minlength=k) / len(lbl); o = np.argsort(-sh)
    rgbs = np.array([px[lbl == i].mean(0) for i in o if (lbl == i).any()]); shs = [sh[i] for i in o if (lbl == i).any()]
    return list(zip(shs, rgbs)), to_lab(rgbs)
def bb(m):
    ys, xs = np.where(m)
    return (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1) if len(xs) else (0, 0, 1, 1)
def colour_feature(img, part):
    r, g, b = [img[..., i].astype(int) for i in range(3)]
    if part == "eyes": return (g > r + 40) & (g > b + 40)
    if part in ("beak", "trim"): return (r > 200) & (g > 170) & (b < 120)
    return None
out = {"parts": {}}
W, wb = bb(rm), bb(mm)
whole_ref = (W[2] - W[0], W[3] - W[1]); whole_mod = (wb[2] - wb[0], wb[3] - wb[1])
# whole IoU frame-exact and normalised
iou_f = (rm & mm).sum() / max(1, (rm | mm).sum())
def norm(m, b, H=400):
    c = m[b[1]:b[3], b[0]:b[2]]; im = Image.fromarray((c * 255).astype(np.uint8)); s = H / c.shape[0]
    im = im.resize((max(1, int(c.shape[1] * s)), H)); a = np.array(im) > 127
    cv = np.zeros((H, 900), bool); x0 = 450 - a.shape[1] // 2; cv[:, max(0, x0):x0 + a.shape[1]] = a[:, :900 - max(0, x0)]; return cv
a, b2 = norm(rm, W), norm(mm, wb)
iou_n = (a & b2).sum() / (a | b2).sum()
out["shape_whole_frame_iou"] = round(float(iou_f), 4); out["shape_whole_normalised_iou"] = round(float(iou_n), 4)
out["whole_bbox_ref"] = W; out["whole_bbox_model"] = wb
worst_c = 0; worst_s = 0
for name, bx in boxes.items():
    if name == "_whole": continue
    x0, y0, x1, y1 = bx
    box = np.zeros(rm.shape, bool); box[y0:y1, x0:x1] = True
    rp, mp = rm & box, mm & box
    rpp, mpp = pure(ref, rm) & box, pure(mod, mm) & box
    iou = (rp & mp).sum() / max(1, (rp | mp).sum())
    # colour
    dr, lr = dom(ref, rpp, 6); dm, lm = dom(mod, mpp, 8)
    cols = []
    for sh, rgb in dr[:4]:
        l = to_lab(rgb); de = float(np.sqrt(((lm - l) ** 2).sum(1)).min()) if len(lm) else 99.0
        cols.append({"ref": hx(rgb), "share": round(float(sh), 3), "de": round(de, 1)})
    # size
    cf = colour_feature(ref, name); cm = colour_feature(mod, name)
    if cf is not None and (cf & box & rm).sum() > 20 and (cm & box & mm).sum() > 5: rb, mb = bb(cf & box & rm), bb(cm & box & mm)
    else: rb, mb = bb(rp), bb(mp)
    def fr(b): return {"w": (b[2] - b[0]) / whole_ref[0], "h": (b[3] - b[1]) / whole_ref[1], "cx": ((b[0] + b[2]) / 2 - W[0]) / whole_ref[0], "cy": ((b[1] + b[3]) / 2 - W[1]) / whole_ref[1]}
    fr_r = fr(rb); fm = fr(mb); fm_n = {"w": (mb[2] - mb[0]) / whole_mod[0], "h": (mb[3] - mb[1]) / whole_mod[1], "cx": ((mb[0] + mb[2]) / 2 - wb[0]) / whole_mod[0], "cy": ((mb[1] + mb[3]) / 2 - wb[1]) / whole_mod[1]}
    diffs = {k: round(abs(fr_r[k] - fm_n[k]) * 100, 1) for k in fr_r}   # percentage points of the whole figure
    out["parts"][name] = {"box_iou": round(float(iou), 3), "colours": cols, "colour_max_de": max(c["de"] for c in cols) if cols else None,
                          "size_ref": {k: round(v, 3) for k, v in fr_r.items()}, "size_model": {k: round(v, 3) for k, v in fm_n.items()}, "size_diff_pct": diffs}
    worst_c = max(worst_c, out["parts"][name]["colour_max_de"] or 0); worst_s = max(worst_s, max(diffs.values()))
out["colour_worst_de"] = round(worst_c, 1); out["size_worst_pct"] = round(worst_s, 1)
out["pass"] = {"colour": worst_c <= 8, "shape_whole": iou_n >= 0.92, "shape_parts": all(p["box_iou"] >= 0.85 for p in out["parts"].values()), "size": worst_s <= 4}
json.dump(out, open(sys.argv[5], "w"), indent=1, default=lambda o: o.item() if hasattr(o, "item") else list(o))
print(json.dumps({k: v for k, v in out.items() if k != "parts"}, default=lambda o: o.item() if hasattr(o, "item") else list(o)))
for n, p in out["parts"].items(): print(n, "iou", p["box_iou"], "deMax", p["colour_max_de"], "size_diff", p["size_diff_pct"])
