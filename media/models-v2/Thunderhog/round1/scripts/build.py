"""build.py [cell_px] [out.npz]: reference hero -> cube grid (cells coloured by dominant palette colour), depth by part profiles, edits.json applied."""
import sys, json, os, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from common import *
c = int(sys.argv[1]) if len(sys.argv) > 1 else 8
out = sys.argv[2] if len(sys.argv) > 2 else R1+"cubes.npz"
im = np.array(Image.open(R1+"benchmark_clean.png").convert("RGBA"))
mask = im[...,3] > 128
ys, xs = np.where(mask); x0, y0 = xs.min(), ys.min()
Hc = (ys.max()-y0)//c + 1; Wc = (xs.max()-x0)//c + 1
from PIL import ImageFilter
med = np.array(Image.fromarray(im[...,:3]).filter(ImageFilter.MedianFilter(int(os.environ.get('MED','5')))))
idx, dist = snap(im[...,:3].astype(float))
idx_med, _ = snap(med.astype(float))
SAL = [p_['box'] for p_ in json.load(open(R1+'bench_boxes.json'))['parts'] if p_['name'] in ('eye_brow','snout','tusks')]
cell_col = -np.ones((Hc, Wc), int)   # row from top
for r in range(Hc):
    for q in range(Wc):
        py, px = y0+r*c, x0+q*c
        m = mask[py:py+c, px:px+c]
        if m.mean() < 0.45: continue
        cxm0, cym0 = px+c/2, py+c/2
        ids = (idx if any(b[0] <= cxm0 < b[2] and b[1] <= cym0 < b[3] for b in SAL) else idx_med)[py:py+c, px:px+c][m]
        w = np.ones(len(PAL))
        cxm, cym = x0+q*c+c/2, y0+r*c+c/2
        if any(b[0] <= cxm < b[2] and b[1] <= cym < b[3] for b in SAL):
            for hname, wt in (("F9D70D",2.2),("131C3B",2.0),("CF830F",2.0),("FDA5AA",1.5)): w[PALETTE_HEX.index(hname)] = wt
        cell_col[r, q] = (np.bincount(ids, minlength=len(PAL))*w).argmax()
# edits (cell-level, ref px boxes): {"box":[x0,y0,x1,y1],"op":"set"|"del"|"map","color":hex,"from":hex}
ep = R1+"edits.json"
if os.path.exists(ep):
    for e in json.load(open(ep)):
        bx0, by0, bx1, by1 = e["box"]
        for r in range(Hc):
            for q in range(Wc):
                cx, cy = x0+q*c+c/2, y0+r*c+c/2
                if bx0 <= cx < bx1 and by0 <= cy < by1:
                    if e["op"] == "del": cell_col[r, q] = -1
                    elif e["op"] == "set": cell_col[r, q] = PALETTE_HEX.index(e["color"])
                    elif e["op"] == "map" and cell_col[r, q] == PALETTE_HEX.index(e["from"]): cell_col[r, q] = PALETTE_HEX.index(e["color"])
cfg = load_boxes()
PI = {h: i for i, h in enumerate(PALETTE_HEX)}
# effect removal: pale glow cells hugging the silhouette in the spike regions (the electric glow is an effect, not modelled)
def inbox(r, q, b):
    cx, cy = x0+q*c+c/2, y0+r*c+c/2
    return b[0] <= cx < b[2] and b[1] <= cy < b[3]
pale = {PI["EFE9EA"], PI["BFB3D1"]}
glow_boxes = [[0,0,300,440]]
for _ in range(2):
    new = cell_col.copy()
    for r in range(Hc):
        for q in range(Wc):
            if cell_col[r, q] in pale and any(inbox(r, q, b) for b in glow_boxes):
                nb = [cell_col[rr, qq] if 0 <= rr < Hc and 0 <= qq < Wc else -1 for rr, qq in ((r-1,q),(r+1,q),(r,q-1),(r,q+1))]
                if min(nb) < 0: new[r, q] = -1
    cell_col = new
# smoothing: lone cells take the majority of their 4 neighbours
for _ in range(2):
    new = cell_col.copy()
    for r in range(1, Hc-1):
        for q in range(1, Wc-1):
            v = cell_col[r, q]
            if v < 0: continue
            nb = [cell_col[r-1,q], cell_col[r+1,q], cell_col[r,q-1], cell_col[r,q+1]]
            nb = [x for x in nb if x >= 0]
            if len(nb) >= 3 and v not in nb:
                cnt = np.bincount(nb); m = cnt.argmax()
                if cnt[m] >= 3 or (cnt[m] >= 2 and len(nb) == 3): new[r, q] = m
    cell_col = new
# family smoothing: shade variants inside one material family follow the local majority (3x3), family borders stay crisp
FAM = {}
for fam, names in {"pale": ["EFE9EA","BFB3D1","6D6C90","8691D1"], "navy": ["132A6D","131C3B"], "blue": ["1B4DB3","308DE5","62CEF6","4C5ACD"], "gold": ["F9D70D","F4B40A","CF830F"], "pink": ["FDA5AA"]}.items():
    for n_ in names: FAM[PI[n_]] = fam
protect = [p_["box"] for p_ in cfg["parts"] if p_["name"] in ("eye_brow","snout","emblem","shoulder_disc","flank_bolt","ear")]
for _ in range(3):
    new = cell_col.copy()
    for r in range(1, Hc-1):
        for q in range(1, Wc-1):
            v = cell_col[r, q]
            if v < 0 or any(inbox(r, q, b) for b in protect): continue
            blk = cell_col[r-1:r+2, q-1:q+2].ravel(); same = [x for x in blk if x >= 0 and FAM[x] == FAM[v]]
            cnt = np.bincount(same, minlength=len(PAL))
            if cnt[v] <= 1 and cnt.max() >= 3: new[r, q] = cnt.argmax()
            elif cnt[v] <= 2 and cnt.max() >= 5: new[r, q] = cnt.argmax()
    cell_col = new
RELIEF = {PI["F9D70D"]: 1, PI["F4B40A"]: 1, PI["CF830F"]: 1, PI["EFE9EA"]: 0, PI["62CEF6"]: 0, PI["FDA5AA"]: 0}
parts = cfg["parts"]
def profile(part_box, zc, half, shape, cx, cy):
    bx0, by0, bx1, by1 = part_box
    u = (cx-(bx0+bx1)/2)/((bx1-bx0)/2); v = (cy-(by0+by1)/2)/((by1-by0)/2)
    if shape == "flat": return half
    r2 = min(1.0, (u*u+v*v)/1.0)
    return max(1.5*8/c, half*np.sqrt(max(0.0, 1-r2**2)))
# smooth colour for the inside of thick slabs (7x7 local mode): side walls read as masses, the two outer layers keep the picture colour
smooth_col = cell_col.copy()
for r in range(Hc):
    for q in range(Wc):
        if cell_col[r, q] < 0: continue
        blk = cell_col[max(0,r-3):r+4, max(0,q-3):q+4].ravel(); blk = blk[blk >= 0]
        smooth_col[r, q] = np.bincount(blk, minlength=len(PAL)).argmax()
cubes = []
partmap = np.full((Hc, Wc), -1, int)
for r in range(Hc):
    for q in range(Wc):
        col = cell_col[r, q]
        if col < 0: continue
        cx, cy = x0+q*c+c/2, y0+r*c+c/2
        j = Hc-1-r
        slabs = None
        for pi, p in enumerate(parts):
            b = p["box"]
            if b[0] <= cx < b[2] and b[1] <= cy < b[3] and p["z"]:
                slabs = [(p["box"],s[0]*8/c,s[1]*8/c,s[2]) for s in p["z"]]; partmap[r, q] = pi; break
        if slabs is None:
            slabs = [(None,s[0]*8/c,s[1]*8/c,s[2]) for s in cfg["fallback"]]
        for (b, zc, half, shape) in slabs:
            d = profile(b, zc, half, shape, cx, cy) if b else half
            lo, hi = int(round(zc-d)), int(round(zc+d))
            if hi <= lo: hi = lo+1
            rl = RELIEF.get(int(col), 0)
            lo -= rl; hi += rl
            for k in range(lo, hi):
                inner = (k - lo >= 2) and (hi - 1 - k >= 2)
                cubes.append((q, j, k, smooth_col[r, q] if inner else col))
cu = np.array(cubes, int)
cu = np.unique(cu, axis=0)
np.savez(out, cubes=cu, c=c, x0=x0, y0=y0, Hc=Hc, Wc=Wc, cell_col=cell_col, partmap=partmap)
print("cells", (cell_col >= 0).sum(), "cubes", len(cu), "grid", Wc, Hc)
