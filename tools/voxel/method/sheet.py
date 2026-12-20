"""Matched comparison sheets: the board's approved figures on the first row, then one row per model, same camera for every model.
python3 -I tools/voxel/method/sheet.py <out_dir> label=prefix=tris ...     (renders from render_views.py in $R8/renders)
Under each straight view: silhouette IoU against the board's figure (iou.py, 'norm'). The 3/4 views have no IoU: the board draws one 3/4 figure with no camera."""
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import iou as I
S = I.S
BOARD = Image.open("/Users/edankashin/Roblox-Alien-Game/media/alien-production-v4/aliens/Tundra/candidate_board.png").convert("RGB")
BOXES = {'front': (655, 70, 795, 236), 'left': (1205, 70, 1437, 236), 'right': (815, 70, 1030, 236), 'back': (1050, 70, 1180, 236),
         'top': (660, 265, 790, 432), 'q_front': (1030, 265, 1205, 432), 'q_back': (1210, 265, 1440, 432)}
COLS = ['front', 'left', 'right', 'back', 'top', 'q_front', 'q_back']
CELL = 214
F = ImageFont.load_default(size=13)
Fs = ImageFont.load_default(size=11)


def fit(im, w, h, bg=(255, 255, 255)):
    im = im.convert("RGBA"); s = min(w / im.width, h / im.height)
    im = im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))), Image.LANCZOS)
    c = Image.new("RGB", (w, h), bg); b = Image.new("RGBA", im.size, bg + (255,)); b.alpha_composite(im); c.paste(b.convert("RGB"), ((w - im.width) // 2, (h - im.height) // 2)); return c


def model_cell(prefix, v, rect=None):
    im = Image.open(os.path.join(S, "renders", f"{prefix}_{v}.png")).convert("RGBA")
    return fit(im.crop(rect or (40, 70, 760, 730)), CELL, CELL)


def ref_cell(v, rect=None):
    return fit(BOARD.crop(rect or BOXES[v]), CELL, CELL)


def main_sheet(out, rows, title):
    Wd, Ht = CELL * len(COLS) + 150, 28 + (CELL + 36) * (len(rows) + 1)
    sh = Image.new("RGB", (Wd, Ht), (255, 255, 255)); d = ImageDraw.Draw(sh)
    d.text((6, 4), title, fill=(0, 0, 0), font=F)
    y = 28
    d.text((6, y + 4), "REFERENCE\nboard figures\n(small: about\n130 to 230 px\neach)", fill=(120, 0, 0), font=Fs)
    for i, v in enumerate(COLS):
        sh.paste(ref_cell(v), (150 + i * CELL, y)); d.text((152 + i * CELL, y + CELL + 2), {"q_front": "3/4 front", "q_back": "3/4 back"}.get(v, v) + " (board)", fill=(0, 0, 0), font=Fs)
    y += CELL + 36
    for label, prefix, tris in rows:
        r = I.evaluate(os.path.join(S, "renders"), prefix, views=("front", "left", "right", "back", "top", "q_front", "q_back"))
        d.text((6, y + 4), f"{label}\n{tris} tris", fill=(0, 0, 100), font=Fs)
        for i, v in enumerate(COLS):
            sh.paste(model_cell(prefix, v), (150 + i * CELL, y))
            t = f"IoU {r[v]['iou_norm']:.2f}" + (" (fitted camera)" if v.startswith("q_") else "") if v in r else ""
            d.text((152 + i * CELL, y + CELL + 2), t, fill=(0, 0, 0), font=Fs)
        y += CELL + 36
    sh.save(out, quality=92) if out.endswith(".jpg") else sh.save(out)


def comp_sheet(out, rows, title):
    crops = [("head, front", "front", (250, 250, 550, 570), (20, 30, 120, 145)), ("head, 3/4", "q_front", (60, 200, 420, 620), None),
             ("tail, right side", "right", (560, 340, 780, 580), (150, 60, 215, 150)), ("whole, hero", "hero", (40, 70, 760, 730), None)]
    Wd, Ht = CELL * len(crops) + 150, 28 + (CELL + 20) * (len(rows) + 1)
    sh = Image.new("RGB", (Wd, Ht), (255, 255, 255)); d = ImageDraw.Draw(sh); d.text((6, 4), title, fill=(0, 0, 0), font=F)
    y = 28; d.text((6, y + 4), "REFERENCE\n(board crops)", fill=(120, 0, 0), font=Fs)
    refs = {"front": BOXES["front"], "q_front": BOXES["q_front"], "right": BOXES["right"], "hero": BOXES["q_front"]}
    rr = {"head, front": (655 + 20, 70 + 30, 655 + 120, 70 + 145), "head, 3/4": (1030 + 0, 265 + 20, 1030 + 100, 265 + 110),
          "tail, right side": (815 + 140, 70 + 60, 815 + 215, 70 + 150), "whole, hero": BOXES["q_front"]}
    for i, (nm, v, rect, _) in enumerate(crops):
        sh.paste(fit(BOARD.crop(rr[nm]), CELL, CELL), (150 + i * CELL, y)); d.text((152 + i * CELL, y + CELL + 2), nm, fill=(0, 0, 0), font=Fs)
    y += CELL + 20
    for label, prefix, tris in rows:
        d.text((6, y + 4), f"{label}\n{tris} tris", fill=(0, 0, 100), font=Fs)
        for i, (nm, v, rect, _) in enumerate(crops):
            sh.paste(model_cell(prefix, v, rect), (150 + i * CELL, y))
        y += CELL + 20
    sh.save(out)


if __name__ == "__main__":
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    rows = [tuple(a.split("|")) for a in sys.argv[2:]]
    main_sheet(os.path.join(out, "Frostfang_methods_sheet.png"), rows, "Frostfang: reference, previous export, r7 candidate, three new methods (same camera, height 3.0 studs, ortho)")
    comp_sheet(os.path.join(out, "Frostfang_methods_components.png"), rows, "Isolated head (front, 3/4) and tail (right) crops, same camera")
