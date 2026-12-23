"""Round 12 blind plates from r12_compare_render.py tiles. Neutral labels; the mapping is written to a separate key file.
python3 -I r12_compare_plates.py <tiles_dir> <out_dir> <species> <label=tag,...> <bg hex list for 'backgrounds' plate or ->"""
import sys, os, json
from PIL import Image, ImageDraw, ImageFont
tiles, out, species, pairs, bgs = sys.argv[1:6]
cands = [p.split("=") for p in pairs.split(",")]
os.makedirs(out, exist_ok=True)
try: F = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 30); Fs = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 18)
except Exception: F = Fs = ImageFont.load_default()
def hexrgb(h): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
def tile(tag, view, bg, size=None, nearest=False):
    im = Image.open(os.path.join(tiles, f"{tag}_{view}.png")).convert("RGBA")
    base = Image.new("RGBA", im.size, bg + (255,)); base.alpha_composite(im); im = base.convert("RGB")
    if size: im = im.resize((size, size), Image.NEAREST if nearest else Image.LANCZOS)
    return im
def plate(name, title, views, bg=(196, 200, 208), size=420, nearest=False, viewbg=None):
    pad, head, left = 8, 60, 70
    W = left + len(views) * (size + pad) + pad; H = head + len(cands) * (size + pad) + 34
    p = Image.new("RGB", (W, H), (245, 246, 250)); d = ImageDraw.Draw(p)
    d.text((pad, 6), f"{species}: {title}", font=F, fill=(20, 24, 40))
    for j, v in enumerate(views): d.text((left + j * (size + pad) + 4, 40), v[1], font=Fs, fill=(60, 64, 80))
    for i, (lab, tag) in enumerate(cands):
        y = head + i * (size + pad); d.text((18, y + size // 2 - 16), lab, font=F, fill=(20, 24, 40))
        for j, v in enumerate(views):
            b = hexrgb(viewbg[j]) if viewbg else bg
            p.paste(tile(tag, v[0], b, size, nearest), (left + j * (size + pad), y))
    d.text((pad, H - 28), "Blender render (EEVEE, flat light, effects off). Same height, camera and light for every row. Not a Studio or in-game capture.", font=Fs, fill=(90, 94, 110))
    p.save(os.path.join(out, name), quality=90); return name
plate("plate_views.jpg", "six matched views", [("front", "front"), ("q_left", "45 left"), ("q_right", "45 right"), ("side_left", "left side"), ("side_right", "right side"), ("back", "back")], size=380)
plate("plate_face.jpg", "face close-up", [("face_q", "3/4 face"), ("face_front", "front face")], size=640)
plate("plate_codex.jpg", "Codex view: 384 px, and the real 96 px tile shown at 1x and 4x", [("codex384", "384 px"), ("codex96", "96 px at 4x")], size=384, nearest=True)
gb = [hexrgb(h) for h in ["7fbf6a", "cfe3f2", "2a2140"]]
def truesize():
    cell = 236; W = 20 + len(cands) * (120 + 3 * cell + 30); H = 400
    p = Image.new("RGB", (W, H), (245, 246, 250)); d = ImageDraw.Draw(p)
    d.text((8, 6), f"{species}: true size. Codex 96 px at 1x; gameplay distance (72 px tile) at 1x and 3x on three ground colours", font=Fs, fill=(20, 24, 40))
    for i, (lab, tag) in enumerate(cands):
        x = 20 + i * (120 + 3 * cell + 30); d.text((x, 36), lab, font=F, fill=(20, 24, 40))
        p.paste(tile(tag, "codex96", (196, 200, 208)), (x, 80))
        for k, g in enumerate(gb):
            p.paste(tile(tag, "dist", g), (x + 120 + k * cell, 80)); p.paste(tile(tag, "dist", g, 216, True), (x + 120 + k * cell, 160))
    d.text((8, H - 22), "Blender render, composited on flat colours. Not a Studio or in-game capture.", font=Fs, fill=(90, 94, 110))
    p.save(os.path.join(out, "plate_truesize.png"))
truesize()
if bgs != "-":
    plate("plate_backgrounds.jpg", "glass on bright sky and dark Neon backgrounds", [("q_left", "bright sky"), ("face_q", "bright sky, face"), ("q_left", "dark Neon"), ("face_q", "dark Neon, face")], size=420, viewbg=["9fd4ff", "9fd4ff", "1b1430", "1b1430"])
