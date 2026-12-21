"""Compose Round 10 Frostfang plates from fixed-camera renders (A = first GLB, B = second). python3 -I r10_frostfang_plates.py <renders_dir> <board.png> <out_dir>
Labels are only 'ref', 'A' and 'B'."""
import sys, os
from PIL import Image, ImageDraw, ImageFont
R, BOARD, OUT = sys.argv[1:4]
board = Image.open(BOARD).convert("RGB")
BG = (232, 236, 242); DARK = (28, 38, 62)
try: F = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 30)
except Exception: F = ImageFont.load_default()
def ren(tag, v): return Image.open(os.path.join(R, f"{tag}_{v}.png")).convert("RGBA")
def put(canvas, im, box, bg=BG):
    """fit im (RGB or RGBA) into box (x, y, w, h) on canvas"""
    x, y, w, h = box
    r = min(w / im.width, h / im.height); im2 = im.resize((max(1, int(im.width * r)), max(1, int(im.height * r))), Image.LANCZOS)
    canvas.paste(im2, (x + (w - im2.width) // 2, y + (h - im2.height) // 2), im2 if im2.mode == "RGBA" else None)
def cropfig(tag, v, box):  # same crop for A and B: fixed box from the 800 px render (all views share the frame)
    return ren(tag, v).crop(box)
C = 360
# ---- plate_views: rows ref / A / B ; columns front, +45, -45, profile, back, overhead
refbox = {"front": (650, 70, 790, 235), "q_pos": (1035, 265, 1205, 430), "profile": (810, 70, 1030, 235), "back": (1050, 70, 1190, 235), "top": (655, 265, 790, 430)}
cols = [("front", "front"), ("q_pos", "+45"), ("q_neg", "-45"), ("profile", "profile"), ("back", "back"), ("top", "overhead")]
LW = 70
im = Image.new("RGB", (LW + C * 6, C * 3), BG); d = ImageDraw.Draw(im)
for i, (v, _) in enumerate(cols):
    x = LW + i * C
    if v == "q_neg": rc = board.crop(refbox["q_pos"]).transpose(Image.FLIP_LEFT_RIGHT)   # board has no opposite 3/4: mirrored 3/4 front
    else: rc = board.crop(refbox[v])
    put(im, rc, (x + 6, 6, C - 12, C - 12))
    for r, tag in ((1, "A"), (2, "B")):
        put(im, cropfig(tag, v, (40, 40, 760, 760)), (x, r * C, C, C))
for r, t in enumerate(("ref", "A", "B")): d.text((14, r * C + C // 2 - 15), t, fill=(20, 20, 20), font=F)
im.save(os.path.join(OUT, "plate_views.png"))
# ---- plate_face: rows front / 3-4; columns ref, A, B
S = 520
im = Image.new("RGB", (LW + S * 3, S * 2), BG); d = ImageDraw.Draw(im)
big = {"face_front": (655, 85, 785, 205), "face_q": (190, 190, 490, 450)}
for r, v in enumerate(("face_front", "face_q")):
    put(im, board.crop(big[v]), (LW + 6, r * S + 6, S - 12, S - 12))
    for c, tag in ((1, "A"), (2, "B")): put(im, ren(tag, v), (LW + c * S, r * S, S, S))
for c, t in enumerate(("ref", "A", "B")): d.text((LW + c * S + 10, 6), t, fill=(20, 20, 20), font=F)
im.save(os.path.join(OUT, "plate_face.png"))
# ---- plate_codex96: 96 px tiles (actual size) and 3x nearest enlargement, light and dark tile
def tile(tag, bg):
    t = Image.new("RGBA", (96, 96), bg + (255,)); f = ren(tag, "q_pos").crop((60, 80, 740, 760)).resize((88, 88), Image.LANCZOS)
    t.paste(f, (4, 4), f); return t.convert("RGB")
im = Image.new("RGB", (LW + 3 * 96 + 20 + 2 * 288 + 20, 2 * 300), (255, 255, 255))
for r, bg in enumerate((BG, DARK)):
    for c, tag in enumerate(("A", "B")):
        t = tile(tag, bg); im.paste(t, (LW + c * 106, 20 + r * 300)); im.paste(t.resize((288, 288), Image.NEAREST), (LW + 2 * 106 + 20 + c * 298, 6 + r * 300))
d = ImageDraw.Draw(im)
for c, t in enumerate(("A", "B")): d.text((LW + c * 106 + 36, 0), t, fill=(0, 0, 0), font=F); d.text((LW + 2 * 106 + 20 + c * 298 + 130, 0), t, fill=(0, 0, 0), font=F)
im.save(os.path.join(OUT, "plate_codex96.png"))
# ---- plate_distance: figure about 120 px tall, front and 3/4, light and dark
def small(tag, v, bg):
    f = ren(tag, v).resize((208, 208), Image.LANCZOS)      # figure 3.0 studs = 120 px at 208 px per 5.2 studs
    t = Image.new("RGBA", (208, 208), bg + (255,)); t.paste(f, (0, 0), f); return t.convert("RGB")
im = Image.new("RGB", (4 * 208 + 20, 2 * 208), (255, 255, 255)); d = ImageDraw.Draw(im)
for r, bg in enumerate((BG, DARK)):
    for k, (tag, v) in enumerate((("A", "front"), ("B", "front"), ("A", "q_pos"), ("B", "q_pos"))):
        im.paste(small(tag, v, bg), (k * 208 + (20 if k >= 2 else 0), r * 208))
for k, t in enumerate("ABAB"): d.text((k * 208 + (20 if k >= 2 else 0) + 6, 4), t, fill=(0, 0, 0) if False else (200, 60, 60), font=F)
im.save(os.path.join(OUT, "plate_distance.png"))
