"""Sheets for method (e): python3 -I tools/voxel/method/sheet_e.py <out_dir> [renders at $R8/renders with prefixes bb (b) and e1 (e); head crops from $R8/renders_big]
Frostfang_methods_sheet_e.png: reference, (b), (e), six straight views (front, left, right, back, top, bottom) + 3/4 front, same camera, IoU under each.
Frostfang_head_closeup_e.png: head front, head 3/4, head side, reference / (b) / (e). VFX off (flat unlit-style Blender render of the GLB)."""
import sys, os
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sheet as sh, iou as I, hullcore as hc
sh.BOXES['bottom'] = hc.BOX['bottom']
sh.COLS = ['front', 'left', 'right', 'back', 'top', 'bottom', 'q_front']
out = sys.argv[1]
tri = {'bb': sys.argv[2], 'e1': sys.argv[3]}
sh.main_sheet(os.path.join(out, "Frostfang_methods_sheet_e.png"), [("(b) calibrated hull", "bb", tri['bb']), ("(e) hull + hand head", "e1", tri['e1'])],
              "Frostfang: reference, (b) hull, (e) hull body + hand-placed double-resolution head; same camera, height 3.0 studs, ortho, VFX off")
# head close-up
D = os.path.join(sh.S, "renders_big"); C = 330
def big(prefix, v, box):
    im = Image.open(os.path.join(D, f"{prefix}_{v}.png")).convert("RGBA").crop(box)
    return sh.fit(im, C, C)
crops = [("head, front", "front", (550, 300, 1850, 1500), (675, 80, 775, 175)), ("head, 3/4", "q_front", (300, 500, 1500, 1750), (1030, 265, 1130, 360)),
         ("head, side", "right", (250, 350, 1450, 1650), (815, 70, 925, 185))]
rows = [("(b) hull", "bb"), ("(e) hull + head", "e1")]
Wd, Ht = 150 + C * len(crops), 28 + (C + 20) * (len(rows) + 1)
im = Image.new("RGB", (Wd, Ht), (255, 255, 255)); d = ImageDraw.Draw(im); d.text((6, 4), "Frostfang head: reference (board crop), (b), (e). Same ortho camera.", fill=(0, 0, 0), font=sh.F)
y = 28; d.text((6, y + 4), "REFERENCE\n(board crops,\nabout 100 px)", fill=(120, 0, 0), font=sh.Fs)
for i, (nm, v, bx, rr) in enumerate(crops):
    im.paste(sh.fit(sh.BOARD.crop(rr), C, C), (150 + i * C, y)); d.text((152 + i * C, y + C + 2), nm, fill=(0, 0, 0), font=sh.Fs)
y += C + 20
for lab, p in rows:
    d.text((6, y + 4), lab, fill=(0, 0, 100), font=sh.Fs)
    for i, (nm, v, bx, rr) in enumerate(crops):
        im.paste(big(p, v, bx), (150 + i * C, y))
    y += C + 20
im.save(os.path.join(out, "Frostfang_head_closeup_e.png"))
