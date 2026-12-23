"""Lays the Blender tiles of tools/ships/build_ships.py out as the Round 12 review plates (python3 with Pillow, no Blender).

    python3 tools/ships/compose.py [--tiles media/ships-r12/tiles] [--out docs/production/reviews/r12_media/ships]

Every plate carries the line that says what it is: a Blender render of a proposal, not a capture from the game.
"""
from __future__ import annotations

import argparse
import os
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import specs  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONT = os.path.join(ROOT, "assets", "fonts", "FredokaOne.ttf")
FOOT = "Blender render (Cycles) of a Round 12 proposal. Not a Studio or in-game capture. No asset was replaced."
INK, PAPER = (31, 31, 46), (247, 249, 252)
MAX_BYTES = 590_000
PX_PER_STUD_TILE = 800 / (64.0 * 36 / 85)  # an 800 px tile spans 27.1 studs at the ship (85 mm lens, 36 mm sensor, 64 studs away)


def font(size):
    try:
        return ImageFont.truetype(FONT, size)
    except OSError:
        return ImageFont.load_default()


def rgb(hex_):
    return tuple(int(hex_[i:i + 2], 16) for i in (0, 2, 4))


def backdrop(size, sky, floor, horizon=0.42):
    w, h = size
    top = Image.new("RGB", (1, h))
    a, b = rgb(sky), rgb(floor)
    for y in range(h):
        t = min(1.0, max(0.0, (y / h - horizon + 0.12) / 0.24))
        top.putpixel((0, y), tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3)))
    return top.resize(size)


def tile(args, name, size, sky, floor, label=None, sub=None):
    path = os.path.join(args.tiles, name + ".png")
    src = Image.open(path).convert("RGBA").resize(size, Image.LANCZOS)
    out = backdrop(size, sky, floor).convert("RGBA")
    out.alpha_composite(src)
    out = out.convert("RGB")
    if label:
        d = ImageDraw.Draw(out)
        d.text((14, 10), label, font=font(max(18, size[1] // 15)), fill=(255, 255, 255), stroke_width=3, stroke_fill=INK)
        if sub:
            d.text((14, 14 + max(18, size[1] // 15) + 6), sub, font=font(max(13, size[1] // 24)), fill=(255, 255, 255), stroke_width=2, stroke_fill=INK)
    return out


def sheet(tiles, cols, title, gap=8, head=58, foot=34):
    w, h = tiles[0].size
    rows = (len(tiles) + cols - 1) // cols
    W, H = cols * w + (cols + 1) * gap, head + rows * h + (rows + 1) * gap + foot
    img = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(img)
    d.text((gap + 4, 12), title, font=font(30), fill=INK)
    for i, t in enumerate(tiles):
        img.paste(t, (gap + (i % cols) * (w + gap), head + gap + (i // cols) * (h + gap)))
    d.text((gap + 4, H - foot + 6), FOOT, font=font(16), fill=(90, 96, 112))
    return img


def save(img, path):
    q = 88
    while True:
        img.save(path, "JPEG", quality=q, optimize=True)
        if os.path.getsize(path) <= MAX_BYTES or q <= 50:
            break
        q -= 6
    print(f"{os.path.relpath(path, ROOT)}  {img.size[0]}x{img.size[1]}  {os.path.getsize(path) // 1024} KB  q{q}")


def silhouette(args, name, px_per_stud=None, box=None):
    """The ship's alpha as a black shape. px_per_stud scales it as a camera would; box fits it in a square icon."""
    a = Image.open(os.path.join(args.tiles, name + ".png")).convert("RGBA").split()[3]
    a = a.point(lambda v: 255 if v > 40 else 0)
    bb = a.getbbox()
    a = a.crop(bb)
    if box:
        s = (box - 4) / max(a.size)
    else:
        s = px_per_stud / PX_PER_STUD_TILE
    a = a.resize((max(1, round(a.size[0] * s)), max(1, round(a.size[1] * s))), Image.LANCZOS)
    return a


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tiles", default=os.path.join(ROOT, "media", "ships-r12", "tiles"))
    ap.add_argument("--out", default=os.path.join(ROOT, "docs", "production", "reviews", "r12_media", "ships"))
    args = ap.parse_args()
    os.makedirs(args.out, exist_ok=True)
    for name, ship in specs.SHIPS.items():
        sky, floor, w = ship["sky"], ship["backdrop"], ship["world"]
        short = name.lower()
        # (a) the five construction stages
        ts = [tile(args, f"{name}_stage{k}_f34" if k < 5 else f"{name}_full_f34", (520, 403), sky, floor, f"{k}  {ship['modules'][k - 1]}",
                   "the hull stands alone" if k == 1 else "added: " + ship["modules"][k - 1]) for k in range(1, 6)]
        save(sheet(ts, 5, f"{name}: the five construction stages (World {w})"), os.path.join(args.out, f"{short}_a_stages.jpg"))
        # (b) the finished ship from four sides
        ts = [tile(args, f"{name}_full_{v}", (720, 558), sky, floor, lab) for v, lab in
              (("f34", "front three-quarter"), ("side", "side (the launch camera's side)"), ("rear", "rear three-quarter"), ("top", "top"))]
        save(sheet(ts, 2, f"{name}: the finished ship"), os.path.join(args.out, f"{short}_b_views.jpg"))
        # (d) next to the ship the game builds today, same camera, same light, same scale
        ts = [tile(args, f"Current{w}_full_f34", (760, 589), sky, floor, "today: the primitive ship", "to scale from data/Camp.Modules"),
              tile(args, f"{name}_full_f34", (760, 589), sky, floor, f"proposal: {name}", "same camera, light and scale")]
        save(sheet(ts, 2, f"{name}: proposal against the current ship (World {w} colours)"), os.path.join(args.out, f"{short}_d_vs_current.jpg"))
        # (e) Wardrobe paints on the hull zone
        ts = [tile(args, f"{name}_full_f34", (560, 434), sky, floor, "no paint")]
        for pid in ("PaintSky", "PaintSunset", "PaintBerry"):
            ts.append(tile(args, f"{name}_paint_{pid}_f34", (560, 434), sky, floor, pid, f"#{specs.PAINTS[pid]} at PaintStrength {specs.PAINT_STRENGTH}"))
        save(sheet(ts, 4, f"{name}: Wardrobe paint on the hull zone (the rule of WardrobeFx.applyPaint)"), os.path.join(args.out, f"{short}_e_paints.jpg"))

    # (c) silhouettes: the three proposals and today's ship, as the launch camera and as icons
    names = ["Verdant", "Frostbyte", "NeonNexus", "Current1"]
    rows = [("launch camera, side on, 1080p (about 19 px a stud)", "side", 19, None, 330),
            ("launch camera, side on, small phone (about 7 px a stud)", "side", 7, None, 130),
            ("three-quarter, 1080p", "f34", 19, None, 330),
            ("icon 96 px (side)", "side", None, 96, 110), ("icon 48 px (side)", "side", None, 48, 62),
            ("icon 96 px (three-quarter)", "f34", None, 96, 110), ("icon 48 px (three-quarter)", "f34", None, 48, 62)]
    colw, left, head, foot = 500, 20, 96, 34
    H = head + sum(r[4] + 30 for r in rows) + foot
    img = Image.new("RGB", (left * 2 + colw * 4, H), (255, 255, 255))
    d = ImageDraw.Draw(img)
    d.text((left, 10), "Silhouettes only: Verdant, Frostbyte, Neon Nexus, and the ship the game builds today", font=font(28), fill=INK)
    for i, n in enumerate(names):
        d.text((left + i * colw + 10, 54), n if n != "Current1" else "today (all worlds share it)", font=font(22), fill=(90, 96, 112))
    y = head
    for label, view, pps, box, rh in rows:
        d.text((left, y), label, font=font(16), fill=(90, 96, 112))
        for i, n in enumerate(names):
            s = silhouette(args, f"{n}_sil_{view}", pps, box)
            black = Image.new("RGB", s.size, (0, 0, 0))
            img.paste(black, (left + i * colw + (colw - s.size[0]) // 2 if not box else left + i * colw + 20, y + 24 + (rh - s.size[1]) // 2), s)
        y += rh + 30
    d.text((left, H - foot + 6), FOOT, font=font(16), fill=(90, 96, 112))
    save(img, os.path.join(args.out, "all_c_silhouettes.jpg"))

    # one overview: the three finished ships and today's, same camera
    ts = [tile(args, f"{n}_full_f34", (640, 496), specs.SHIPS[n]["sky"], specs.SHIPS[n]["backdrop"], n) for n in specs.SHIPS]
    ts.append(tile(args, "Current1_full_f34", (640, 496), "BFE8FF", "8FCB7A", "today (World 1 colours)"))
    save(sheet(ts, 2, "Round 12 ship proposals: one ship per world, and the ship the game builds today"), os.path.join(args.out, "all_overview.jpg"))


if __name__ == "__main__":
    main()
