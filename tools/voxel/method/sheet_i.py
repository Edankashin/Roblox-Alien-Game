"""Sheets for method (i): python3 -I tools/voxel/method/sheet_i.py <r8_method dir>
Needs flat-light renders (NOSHADOW=1 render_views.py) with prefixes eN (method e) and iN (method g) in $R8/renders (800 px) and $R8/renders_big (2400 px).
Frostfang_methods_sheet_i.png: reference, (e), (i); front, left, right, back, top, bottom, 3/4 front, 3/4 back; IoU under each (iou.py 'norm').
Frostfang_head_closeup_i.png: head front, 3/4, side for reference, (e), (i). Also writes the per-view IoU into i_budget6k/stats.json."""
import sys, os, json
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sheet as sh, iou as I, hullcore as hc
sh.BOXES['bottom'] = hc.BOX['bottom']
COLS = ['front', 'left', 'right', 'back', 'top', 'bottom', 'q_front', 'q_back']
out = sys.argv[1]
M = {'eN': "(e) hull + hand head", 'iN': "(i) hull + sculpted 2x head, 6k budget"}
tri = {p: json.load(open(os.path.join(out, d, "stats.json")))["triangles"] for p, d in (('eN', 'e_hull_head'), ('iN', 'i_budget6k'))}
R = {p: I.evaluate(os.path.join(sh.S, "renders"), p, views=("front", "right", "back", "left", "top", "bottom", "q_front", "q_back")) for p in M}
Wd, Ht = sh.CELL * len(COLS) + 150, 28 + (sh.CELL + 36) * 3
im = Image.new("RGB", (Wd, Ht), (255, 255, 255)); d = ImageDraw.Draw(im)
d.text((6, 4), "Frostfang: board reference, (e), (i). Same ortho camera, height 3.0 studs, flat light (no cast shadows), VFX off. IoU = silhouette vs the board's figure.", fill=(0, 0, 0), font=sh.F)
y = 28
d.text((6, y + 4), "REFERENCE\nboard figures\n(small)", fill=(120, 0, 0), font=sh.Fs)
for i, v in enumerate(COLS):
    im.paste(sh.ref_cell(v) if v != 'bottom' else sh.fit(sh.BOARD.crop(hc.BOX['bottom']), sh.CELL, sh.CELL), (150 + i * sh.CELL, y))
    d.text((152 + i * sh.CELL, y + sh.CELL + 2), {"q_front": "3/4 front", "q_back": "3/4 back"}.get(v, v) + " (board)", fill=(0, 0, 0), font=sh.Fs)
y += sh.CELL + 36
for p, lab in M.items():
    d.text((6, y + 4), f"{lab}\n{tri[p]} tris", fill=(0, 0, 100), font=sh.Fs)
    for i, v in enumerate(COLS):
        im.paste(sh.model_cell(p, v), (150 + i * sh.CELL, y))
        d.text((152 + i * sh.CELL, y + sh.CELL + 2), f"IoU {R[p][v]['iou_norm']:.3f}" + (" (fitted cam)" if v.startswith("q_") else ""), fill=(0, 0, 0), font=sh.Fs)
    y += sh.CELL + 36
im.save(os.path.join(out, "Frostfang_methods_sheet_i.png"))
# head close-up
D = os.path.join(sh.S, "renders_big"); C = 330
def big(p, v, box):
    a = Image.open(os.path.join(D, f"{p}_{v}.png")).convert("RGBA").crop(box); return sh.fit(a, C, C)
crops = [("head, front", "front", (550, 250, 1850, 1750), (668, 78, 782, 192)), ("head, 3/4", "q_front", (250, 450, 1550, 1950), (1022, 262, 1142, 382)),
         ("head, side", "right", (150, 300, 1450, 1800), (815, 66, 935, 190))]
Wd, Ht = 150 + C * len(crops), 28 + (C + 20) * 3
im = Image.new("RGB", (Wd, Ht), (255, 255, 255)); d = ImageDraw.Draw(im)
d.text((6, 4), "Frostfang head: board reference crop, (e), (i). Same ortho camera, flat light.", fill=(0, 0, 0), font=sh.F)
y = 28; d.text((6, y + 4), "REFERENCE\n(board crops,\nabout 100 px)", fill=(120, 0, 0), font=sh.Fs)
for i, (nm, v, bx, rr) in enumerate(crops):
    im.paste(sh.fit(sh.BOARD.crop(rr), C, C), (150 + i * C, y)); d.text((152 + i * C, y + C + 2), nm, fill=(0, 0, 0), font=sh.Fs)
y += C + 20
for p, lab in M.items():
    d.text((6, y + 4), lab, fill=(0, 0, 100), font=sh.Fs)
    for i, (nm, v, bx, rr) in enumerate(crops):
        im.paste(big(p, v, bx), (150 + i * C, y))
    y += C + 20
im.save(os.path.join(out, "Frostfang_head_closeup_i.png"))
# stats
sp = os.path.join(out, "i_budget6k", "stats.json"); st = json.load(open(sp))
st["iou_norm"] = {v: R['iN'][v]['iou_norm'] for v in ("front", "right", "back", "left", "top", "bottom", "q_front", "q_back")}
st["iou_mean_six"] = round(sum(st["iou_norm"][v] for v in ("front", "right", "back", "left", "top", "bottom")) / 6, 4)
st["iou_e"] = {v: R['eN'][v]['iou_norm'] for v in st["iou_norm"]}
st["iou_note"] = "norm IoU vs board masks (iou.py); q_front/q_back use fitted cameras; e figures re-measured with the same flat-light renders"
json.dump(st, open(sp, "w"), indent=1)
print(st["iou_norm"], st["iou_mean_six"], st["iou_e"])
