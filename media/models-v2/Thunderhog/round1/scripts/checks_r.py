"""checks_r.py N: COLOUR / SHAPE / SIZE checks of model_r<N>.png against benchmark_clean.png -> checks_r<N>.json, aligned_r<N>.png, overlay_r<N>.png"""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from common import *
N = sys.argv[1]
ref = Image.open(R1+"benchmark_clean.png").convert("RGBA"); mod = Image.open(R1+f"model_r{N}.png").convert("RGBA")
def bbox(im):
    a = np.array(im)[...,3] > 40; ys, xs = np.where(a); return xs.min(), ys.min(), xs.max()+1, ys.max()+1
rb = bbox(ref); mb = bbox(mod)
Rm0 = np.array(ref)[...,3] > 128
def iou_(a, b): return (a & b).sum()/max(1, (a | b).sum())
bestc = (-1, 1, 0, 0)
mod_c = mod.crop(mb); base_s = (rb[3]-rb[1])/(mb[3]-mb[1])
for sf in np.linspace(0.93, 1.07, 15):
    s_ = base_s*sf; sm = mod_c.resize((max(1, int(mod_c.width*s_/2)), max(1, int(mod_c.height*s_/2))), Image.BILINEAR)
    cx0 = (rb[0]+rb[2])/4 - sm.width/2; cy0 = (rb[1]+rb[3])/4 - sm.height/2
    ra = np.array(Image.fromarray((Rm0*255).astype(np.uint8)).resize((ref.width//2, ref.height//2), Image.BILINEAR)) > 100
    for dx in range(-8, 9):
        for dy in range(-8, 9):
            can = Image.new("L", (ref.width//2, ref.height//2), 0); can.paste(sm.split()[3], (int(cx0+dx), int(cy0+dy)))
            v = iou_(ra, np.array(can) > 100)
            if v > bestc[0]: bestc = (v, sf, dx, dy)
_, sf, dx, dy = bestc; s_ = base_s*sf
mc = mod_c.resize((int(mod_c.width*s_), int(mod_c.height*s_)), Image.LANCZOS)
al = Image.new("RGBA", ref.size, (0,0,0,0)); al.paste(mc, (int((rb[0]+rb[2])/2-mc.width/2+2*dx), int((rb[1]+rb[3])/2-mc.height/2+2*dy)), mc); al.save(R1+f"aligned_r{N}.png")
print("align scale", round(sf, 3), "shift px", 2*dx, 2*dy)
# compare sheet: reference left, model right, same scale, white
ub = (min(rb[0], bbox(al)[0]), min(rb[1], bbox(al)[1]), max(rb[2], bbox(al)[2]), max(rb[3], bbox(al)[3]))
k = 800/(ub[3]-ub[1])
def paste_on(im):
    w = Image.new("RGB", ref.size, (255,255,255)); w.paste(im, (0,0), im); w = w.crop(ub); return w.resize((int(w.width*k), 800), Image.LANCZOS)
a_, b_ = paste_on(ref), paste_on(al)
cv = Image.new("RGB", (a_.width+b_.width+10, 800), (255,255,255)); cv.paste(a_, (0,0)); cv.paste(b_, (a_.width+10, 0)); cv.save(R1+f"compare_r{N}.jpg", quality=92)
R = np.array(ref); M = np.array(al)
rm = R[...,3] > 128; mm = M[...,3] > 128
iou = lambda a, b: float((a & b).sum()/max(1, (a | b).sum()))
res = {"whole": {"iou": iou(rm, mm), "scale_nonuniform": [(mb[2]-mb[0])/(mb[3]-mb[1])/((rb[2]-rb[0])/(rb[3]-rb[1]))]}}
ov = np.zeros(rm.shape+(3,), np.uint8); ov[rm & mm] = (60,200,60); ov[rm & ~mm] = (230,40,40); ov[~rm & mm] = (40,80,240)
Image.fromarray(ov).save(R1+f"overlay_r{N}.png")
Wr, Hr = rb[2]-rb[0], rb[3]-rb[1]
ri, _ = snap(R[...,:3].astype(float)); mi, _ = snap(M[...,:3].astype(float))
# lighting-equivalent shades are one colour for the share test: the two navies
GRP = {PALETTE_HEX.index("131C3B"): PALETTE_HEX.index("132A6D")}
gmap = np.arange(len(PAL)); 
for k_, v_ in GRP.items(): gmap[k_] = v_
ri = gmap[ri]; mi = gmap[mi]
def top(idx, m, box, n=4):
    x0, y0, x1, y1 = box; sub = idx[y0:y1, x0:x1][m[y0:y1, x0:x1]]
    if sub.size == 0: return []
    cnt = np.bincount(sub, minlength=len(PAL)); o = np.argsort(-cnt)[:n]
    return [(int(i), cnt[i]/sub.size) for i in o if cnt[i] > 0]
def de(a, b): return float(np.linalg.norm(PAL_LAB[a]-PAL_LAB[b]))
def stats(m, box):
    x0, y0, x1, y1 = box; s = m[y0:y1, x0:x1]; ys, xs = np.where(s)
    if len(xs) == 0: return None
    return [(xs.max()-xs.min()+1)/Wr, (ys.max()-ys.min()+1)/Hr, (x0+xs.mean()-rb[0])/Wr, (y0+ys.mean()-rb[1])/Hr]
cfg = load_boxes(); allok = True
res["parts"] = {}
for p in cfg["parts"]:
    b = [max(0, p["box"][0]), max(0, p["box"][1]), min(570, p["box"][2]), min(550, p["box"][3])]
    rt = top(ri, rm, b); mt = top(mi, mm, b, 6)
    cols = []
    for (ci, sh) in rt:
        best = min(mt, key=lambda t: de(ci, t[0])) if mt else None
        d = de(ci, best[0]) if best else 99
        # shares: model share of that exact colour
        msh = dict(mt).get(ci, 0.0)
        ok_ = bool(best and d <= 8 and abs(msh-sh) <= 0.10)
        cols.append({"ok": ok_, "ref": PALETTE_HEX[ci], "ref_share": round(sh, 3), "model": PALETTE_HEX[best[0]] if best else None, "model_share_of_same": round(msh, 3), "dE": round(d, 1)})
    sub_r = rm[b[1]:b[3], b[0]:b[2]]; sub_m = mm[b[1]:b[3], b[0]:b[2]]
    # colour-map agreement: fraction of overlapping pixels with same palette index
    ov_ = sub_r & sub_m; agree = float((ri[b[1]:b[3], b[0]:b[2]][ov_] == mi[b[1]:b[3], b[0]:b[2]][ov_]).mean()) if ov_.any() else 0
    sr, sm = stats(rm, b), stats(mm, b)
    size_err = [abs(a-c) for a, c in zip(sr, sm)] if sr and sm else None
    res["parts"][p["name"]] = {"colours": cols, "colour_ok": all(c["ok"] for c in cols), "colour_agree": round(agree, 3),
        "iou": round(iou(sub_r, sub_m), 3), "size_err_w_h_cx_cy": [round(v, 3) for v in size_err] if size_err else None,
        "size_ok": bool(size_err and max(size_err) <= 0.04)}
res["summary"] = {"whole_iou": round(res["whole"]["iou"], 3),
  "parts_iou_ge_0.85": sum(v["iou"] >= 0.85 for v in res["parts"].values()), "parts_colour_ok": sum(v["colour_ok"] for v in res["parts"].values()),
  "parts_size_ok": sum(v["size_ok"] for v in res["parts"].values()), "n_parts": len(res["parts"]),
  "mean_colour_agree": round(float(np.mean([v["colour_agree"] for v in res["parts"].values()])), 3)}
json.dump(res, open(R1+f"checks_r{N}.json", "w"), indent=1)
print(json.dumps(res["summary"]))
for k, v in res["parts"].items(): print(f'{k:14s} iou {v["iou"]:.2f} agree {v["colour_agree"]:.2f} colOK {v["colour_ok"]} size {v["size_err_w_h_cx_cy"]}')
