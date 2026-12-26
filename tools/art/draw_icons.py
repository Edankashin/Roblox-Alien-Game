#!/usr/bin/env python3
"""Round 19A illustrated HUD icons, drawn with Pillow at 4x and downsampled to 128 x 128 (assets/art19a/<Key>.png).

Style: soft shaded volumes (a top-left light), a thick plum outline round the whole silhouette, a thin plum seam between
parts, a small specular highlight, a palette of cream, plum, mint and gold plus each subject's own colour. Every shape is a
mask (ellipse, rounded rectangle, spline blob, polygon); `part` fills a mask with a lit gradient and bevel bands. Nothing is a
rectangle standing in for art.

Usage: python3 tools/art/draw_icons.py [--only Ship,Scrap] [--sheet]
"""
import argparse
import math
import pathlib

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/art19a"
SHEET = ROOT / "docs/production/reviews/r19a_media/ui/icons_sheet.png"
S = 512          # 4x of 128
K = S / 100.0    # design units are 0..100

PLUM = (59, 26, 74)
CREAM = (251, 238, 220)
CREAM_D = (225, 200, 180)
MINT = (92, 224, 160)
GOLD = (255, 201, 40)
ORANGE = (255, 122, 26)


def hexc(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def mix(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def lighter(c, t):
    return mix(c, (255, 255, 255), t)


def darker(c, t):
    deep = tuple(int(c[i] * 0.5 + PLUM[i] * 0.22) for i in range(3))
    return mix(c, deep, min(1.0, t * 1.5))


# ------------------------------------------------------------------ masks
def blank():
    return Image.new("L", (S, S), 0)


def drawn(fn):
    m = blank()
    fn(ImageDraw.Draw(m))
    return m


def P(pts):
    return [(x * K, y * K) for x, y in pts]


def ell(cx, cy, rx, ry=None, rot=0.0):
    ry = rx if ry is None else ry
    m = drawn(lambda d: d.ellipse([(cx - rx) * K, (cy - ry) * K, (cx + rx) * K, (cy + ry) * K], fill=255))
    return rotate_mask(m, rot, cx, cy)


def rrect(x0, y0, x1, y1, r, rot=0.0):
    m = drawn(lambda d: d.rounded_rectangle([x0 * K, y0 * K, x1 * K, y1 * K], radius=r * K, fill=255))
    return rotate_mask(m, rot, (x0 + x1) / 2, (y0 + y1) / 2)


def poly(pts, rot=0.0, cx=50, cy=50):
    m = drawn(lambda d: d.polygon(P(pts), fill=255))
    return rotate_mask(m, rot, cx, cy)


def rotate_mask(m, rot, cx, cy):
    if not rot:
        return m
    return m.rotate(-rot, resample=Image.BICUBIC, center=(cx * K, cy * K))


def spline(pts, closed=True, steps=24):
    """Catmull-Rom through pts, sampled to a polyline (design units)."""
    n = len(pts)
    out = []
    rng = range(n) if closed else range(n - 1)
    for i in rng:
        p0 = pts[(i - 1) % n] if closed or i > 0 else pts[0]
        p1 = pts[i]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if closed or i + 2 < n else pts[-1]
        for s in range(steps):
            t = s / steps
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * ((2 * p1[j]) + (-p0[j] + p2[j]) * t + (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * t2
                                    + (-p0[j] + 3 * p1[j] - 3 * p2[j] + p3[j]) * t3) for j in range(2)))
    if not closed:
        out.append(pts[-1])
    return out


def blob(pts, rot=0.0, cx=50, cy=50):
    return poly(spline(pts), rot, cx, cy)


def line(pts, w, rot=0.0, cx=50, cy=50):
    def f(d):
        d.line(P(pts), fill=255, width=int(w * K), joint="curve")
        for x, y in pts:
            d.ellipse([(x - w / 2) * K, (y - w / 2) * K, (x + w / 2) * K, (y + w / 2) * K], fill=255)
    return rotate_mask(drawn(f), rot, cx, cy)


def hexagon(cx, cy, r, rot=0.0, round_r=0.0):
    pts = [(cx + r * math.cos(math.radians(60 * i + rot)), cy + r * math.sin(math.radians(60 * i + rot))) for i in range(6)]
    m = poly(pts)
    if round_r:
        m = m.filter(ImageFilter.GaussianBlur(round_r * K)).point(lambda v: 255 if v > 128 else 0)
        m = m.filter(ImageFilter.GaussianBlur(0.8)).point(lambda v: 255 if v > 128 else 0)
    return m


def sector(cx, cy, r0, r1, a0, a1):
    pts = []
    n = 40
    for i in range(n + 1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        pts.append((cx + r1 * math.cos(a), cy + r1 * math.sin(a)))
    for i in range(n, -1, -1):
        a = math.radians(a0 + (a1 - a0) * i / n)
        pts.append((cx + r0 * math.cos(a), cy + r0 * math.sin(a)))
    return poly(pts)


def add(*ms):
    out = ms[0]
    for m in ms[1:]:
        out = ImageChops.lighter(out, m)
    return out


def sub(a, b):
    return ImageChops.subtract(a, b)


def mul(a, b):
    return ImageChops.multiply(a, b)


def grow(m, px):
    for _ in range(int(px)):
        m = m.filter(ImageFilter.MaxFilter(3))
    return m


def shift(m, dx, dy):
    return ImageChops.offset(m, int(dx * K), int(dy * K))


# ------------------------------------------------------------------ painting
def solid(size, c, a=255):
    return Image.new("RGBA", size, c + (a,))


def gradient(box, c_top, c_bot, angle=62.0):
    """Linear gradient across the bbox, light at the top left."""
    x0, y0, x1, y1 = box
    w, h = max(x1 - x0, 1), max(y1 - y0, 1)
    ys, xs = np.mgrid[0:S, 0:S].astype(np.float32)
    ux, uy = math.cos(math.radians(angle)), math.sin(math.radians(angle))
    # position along the direction, 0 at the box's top-left corner, 1 at the bottom-right
    proj = ((xs - x0) * ux * 0.5 / w + (ys - y0) * uy / h * 1.0)
    proj = np.clip(proj / (0.5 * ux + uy), 0, 1)
    arr = np.zeros((S, S, 4), np.float32)
    for i in range(3):
        arr[..., i] = c_top[i] + (c_bot[i] - c_top[i]) * proj
    arr[..., 3] = 255
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def paste_mask(canvas, img, mask):
    img = img.copy()
    img.putalpha(ImageChops.multiply(img.getchannel("A"), mask))
    canvas.alpha_composite(img)


def part(canvas, mask, col, seam=3.0, bevel=2.2, spec=True, tone=0.26, flat=False, seam_col=PLUM):
    """Fill `mask` with `col` as a lit volume: gradient, a lighter top-left bevel band, a darker bottom-right band,
    a specular dab, and a thin plum seam round it."""
    box = mask.getbbox()
    if not box:
        return
    if seam:
        ring = sub(grow(mask, int(seam * K / 4 * 1.0)), mask)
        paste_mask(canvas, solid((S, S), seam_col), ImageChops.lighter(ring, mask))
    top = lighter(col, tone) if not flat else col
    bot = darker(col, tone * 1.1) if not flat else col
    paste_mask(canvas, gradient(box, top, bot), mask)
    if flat:
        return
    k = bevel
    dark = sub(mask, shift(mask, -k, -k)).filter(ImageFilter.GaussianBlur(k * K * 0.45))
    light = sub(mask, shift(mask, k * 0.8, k * 0.8)).filter(ImageFilter.GaussianBlur(k * K * 0.4))
    paste_mask(canvas, solid((S, S), darker(col, 0.5), 110), mul(dark, mask))
    paste_mask(canvas, solid((S, S), lighter(col, 0.8), 170), mul(light, mask))
    if spec:
        w, h = box[2] - box[0], box[3] - box[1]
        sx = box[0] + w * 0.27
        sy = box[1] + h * 0.22
        dab = drawn(lambda d: d.ellipse([sx - w * 0.12, sy - h * 0.07, sx + w * 0.12, sy + h * 0.07], fill=255))
        dab = dab.filter(ImageFilter.GaussianBlur(S / 170))
        paste_mask(canvas, solid((S, S), (255, 255, 255), 150), mul(dab, mask))


def finish(layer, outline=3.6, glow=False):
    """Global thick plum outline behind the whole silhouette, then downsample to 128."""
    alpha = layer.getchannel("A").point(lambda v: 255 if v > 24 else 0)
    ring = grow(alpha, int(outline * K / 4 * 1.0))
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    paste_mask(out, solid((S, S), PLUM), ring)
    out.alpha_composite(layer)
    return out


def fit(img, fill=0.84):
    """Scale and centre the artwork's bbox so it fills `fill` of the frame (the larger side)."""
    bb = img.getchannel("A").getbbox()
    crop = img.crop(bb)
    w, h = crop.size
    sc = fill * S / max(w, h)
    crop = crop.resize((max(1, round(w * sc)), max(1, round(h * sc))), Image.LANCZOS)
    out = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    out.alpha_composite(crop, ((S - crop.size[0]) // 2, (S - crop.size[1]) // 2))
    return out


def layer():
    return Image.new("RGBA", (S, S), (0, 0, 0, 0))


def rotate_layer(img, deg, cx=50, cy=50):
    return img.rotate(-deg, resample=Image.BICUBIC, center=(cx * K, cy * K))


# ------------------------------------------------------------------ the icons
LEAF = hexc("6EDB6A")
LEAF_D = hexc("3DA84C")
MOSS = hexc("86C94A")
SOIL = hexc("A0693B")
HULL = hexc("F4EBDD")
HULL_D = hexc("CDBFA9")
CANOPY = hexc("3C7FC4")
STRIPE = hexc("5CB85C")
ENGINE = hexc("FF8A2A")


def leaf_mask(cx, cy, length, width, rot):
    pts = [(0, 0), (length * 0.25, -width * 0.62), (length * 0.7, -width * 0.5), (length, 0), (length * 0.7, width * 0.5),
           (length * 0.25, width * 0.62)]
    pts = [(cx + p[0], cy + p[1]) for p in pts]
    return blob(pts, rot, cx, cy)


def sprout(c, cx, base_y, scale=1.0, soil=False):
    """A stem and two leaves rising from (cx, base_y)."""
    s = scale
    stem = line([(cx, base_y), (cx + 0.5 * s, base_y - 11 * s), (cx, base_y - 19 * s)], 3.6 * s)
    part(c, stem, LEAF_D, seam=2.4, bevel=1.0, spec=False)
    part(c, leaf_mask(cx, base_y - 17 * s, 25 * s, 13 * s, 195), LEAF, spec=True)
    part(c, leaf_mask(cx, base_y - 17 * s, 25 * s, 13 * s, -15), lighter(LEAF, 0.1), spec=True)
    # leaf veins
    for rot in (195, -15):
        v = line([(cx + math.cos(math.radians(rot)) * 3 * s, base_y - 17 * s + math.sin(math.radians(rot)) * 3 * s),
                  (cx + math.cos(math.radians(rot)) * 17 * s, base_y - 17 * s + math.sin(math.radians(rot)) * 17 * s)], 1.1 * s)
        paste_mask(c, solid((S, S), darker(LEAF_D, 0.2), 200), v)


def icon_verdant():
    c = layer()
    mound = blob([(10, 86), (14, 72), (30, 62), (50, 58), (70, 62), (86, 72), (90, 86), (70, 92), (30, 92)])
    # sprout first, mound over its stem
    sprout(c, 50, 66, 1.45)
    part(c, mound, SOIL, bevel=2.6, tone=0.22)
    for (x, y, r) in ((30, 80, 3.0), (66, 76, 2.4), (50, 85, 2.0), (78, 84, 2.0)):
        part(c, ell(x, y, r, r * 0.7), darker(SOIL, 0.4), seam=0, bevel=0.6, spec=False)
    return c


def icon_scrap():
    c = layer()
    edge = hexagon(50, 56, 40, rot=30, round_r=3.2)
    part(c, edge, hexc("D97706"), bevel=1.2, spec=False, tone=0.12)          # the coin's thickness
    top = shift(hexagon(50, 50, 40, rot=30, round_r=3.2), 0, 0)
    part(c, top, GOLD, bevel=2.8, tone=0.22)
    part(c, ell(50, 50, 28), hexc("FFDD55"), seam=2.6, bevel=2.0, tone=0.15, spec=False)
    part(c, ell(50, 50, 28), hexc("FFD23A"), seam=0, bevel=0, flat=True, spec=False)
    hole = hexagon(50, 50, 13.5, rot=30, round_r=1.2)
    part(c, hole, PLUM, seam=2.4, bevel=0, flat=True, spec=False)
    paste_mask(c, solid((S, S), hexc("6B3FA0")), sub(hole, shift(hole, 0, 1.5)))
    # highlight
    shine = line([(24, 30), (36, 20)], 3.4)
    paste_mask(c, solid((S, S), (255, 255, 255), 200), shine)
    return c


def icon_menu():
    c = layer()
    for i, y in enumerate((24, 50, 76)):
        bar = rrect(12, y - 9.5, 88, y + 9.5, 9.5)
        part(c, bar, hexc("8A5FC9"), bevel=2.2, tone=0.22, seam=0, spec=False)
        rim = line([(21, y - 5.2), (60, y - 5.2)], 2.6)
        paste_mask(c, solid((S, S), (255, 255, 255), 120), mul(rim, bar))
    return c


def icon_arrow():
    c = layer()
    pts = [(8, 36), (52, 36), (52, 12), (94, 50), (52, 88), (52, 64), (8, 64)]
    body = blob(pts) if False else poly(pts)
    body = body.filter(ImageFilter.GaussianBlur(5)).point(lambda v: 255 if v > 128 else 0).filter(ImageFilter.GaussianBlur(1)).point(lambda v: 255 if v > 128 else 0)
    part(c, body, MINT, bevel=3.0, tone=0.26)
    gl = line([(14, 42), (50, 42)], 3)
    paste_mask(c, solid((S, S), (255, 255, 255), 120), mul(gl, body))
    return c


def eyes(c, cx, cy, gap, r, pupil=PLUM):
    for sx in (-1, 1):
        x = cx + sx * gap
        part(c, ell(x, cy, r, r * 1.18), (255, 255, 255), seam=2.6, bevel=0.8, spec=False, flat=True)
        part(c, ell(x + 0.3, cy + r * 0.12, r * 0.74, r * 0.92), hexc("2A1233"), seam=0, flat=True, spec=False)
        paste_mask(c, solid((S, S), (255, 255, 255)), ell(x - r * 0.22, cy - r * 0.25, r * 0.28))
        paste_mask(c, solid((S, S), (255, 255, 255), 210), ell(x + r * 0.3, cy + r * 0.45, r * 0.13))


def smile(c, cx, cy, w, th=2.0):
    pts = [(cx - w, cy - w * 0.15), (cx - w * 0.5, cy + w * 0.35), (cx + w * 0.5, cy + w * 0.35), (cx + w, cy - w * 0.15)]
    paste_mask(c, solid((S, S), PLUM), line(spline(pts, closed=False, steps=10), th))


def moss_head(c, cx, cy, w, h, col=MOSS, sprout_on=True, eye=1.0):
    pts = [(cx - w * 0.5, cy - h * 0.3), (cx - w * 0.3, cy - h * 0.5), (cx + w * 0.3, cy - h * 0.5), (cx + w * 0.5, cy - h * 0.3),
           (cx + w * 0.52, cy + h * 0.25), (cx + w * 0.38, cy + h * 0.5), (cx - w * 0.38, cy + h * 0.5), (cx - w * 0.52, cy + h * 0.25)]
    head = blob(pts)
    if sprout_on:
        sprout(c, cx + 2, cy - h * 0.44, 0.62 * w / 70)
    part(c, head, col, bevel=3.0, tone=0.24)
    rng = np.random.default_rng(7 + int(cx))
    for _ in range(26):
        x = cx + (rng.random() - 0.5) * w * 0.86
        y = cy + (rng.random() - 0.5) * h * 0.86
        dot = ell(x, y, w * 0.028, w * 0.022)
        paste_mask(c, solid((S, S), lighter(col, 0.3) if rng.random() > 0.5 else darker(col, 0.3), 150), mul(dot, head))
    ex = 0.19 * w
    eyes(c, cx, cy - h * 0.02, ex, 0.115 * w * eye)
    smile(c, cx, cy + h * 0.2, 0.09 * w, 2.0)
    for sx in (-1, 1):
        paste_mask(c, solid((S, S), hexc("FF9AA8"), 150), mul(ell(cx + sx * w * 0.34, cy + h * 0.17, w * 0.06, w * 0.04), head))
    return head


def icon_alien():
    c = layer()
    moss_head(c, 50, 58, 76, 66)
    return c


def icon_crew():
    c = layer()
    # back left: purple, back right: orange, front: mint-green
    def head(cx, cy, w, col, antenna):
        if antenna:
            for sx in antenna:
                st = line([(cx + sx * w * 0.2, cy - w * 0.4), (cx + sx * w * 0.3, cy - w * 0.62)], 2.2)
                part(c, st, darker(col, 0.3), seam=1.8, bevel=0.5, spec=False)
                part(c, ell(cx + sx * w * 0.31, cy - w * 0.66, w * 0.07), GOLD, seam=2, bevel=0.6, spec=False)
        h = blob([(cx - w * 0.5, cy - w * 0.1), (cx - w * 0.38, cy - w * 0.42), (cx, cy - w * 0.5), (cx + w * 0.38, cy - w * 0.42),
                  (cx + w * 0.5, cy - w * 0.1), (cx + w * 0.42, cy + w * 0.38), (cx, cy + w * 0.5), (cx - w * 0.42, cy + w * 0.38)])
        part(c, h, col, bevel=2.6, tone=0.24)
        eyes(c, cx, cy, w * 0.2, w * 0.115)
        smile(c, cx, cy + w * 0.27, w * 0.1, 1.8)
    head(26, 48, 44, hexc("9B6CE0"), (-1, 1))
    head(74, 48, 44, hexc("FF9A3C"), (1,))
    head(50, 66, 54, MOSS, None)
    sp = sprout
    sp(c, 51, 41, 0.42)
    return c


def shuttle_parts(c, broken=False, flame=False):
    """The player's shuttle in a three-quarter view, nose to the right, drawn upright (the caller rotates the layer)."""
    # rear fin (upper, behind the hull)
    fin_up = blob([(26, 42), (22, 18), (40, 14), (52, 38)])
    fin_dn = blob([(30, 62), (28, 86), (46, 82), (56, 60)])
    if flame:
        fl = blob([(20, 56), (4, 46), (-4, 56), (4, 66)])
        fl = blob([(22, 50), (2, 40), (-12, 50), (2, 60)])
    # engine nozzle
    nozzle = rrect(12, 38, 34, 64, 6)
    part(c, nozzle, hexc("FF8A2A"), bevel=2.2, tone=0.22)
    ring = rrect(8, 40, 18, 62, 4)
    part(c, ring, hexc("5A4A6A"), bevel=1.6, tone=0.2, spec=False)
    if not broken:
        part(c, fin_up, hexc("E9DFCC"), bevel=1.8, tone=0.16)
        stripe = line([(31, 36), (29, 22)], 4.2)
        paste_mask(c, solid((S, S), STRIPE), mul(stripe, fin_up))
    part(c, fin_dn, hexc("D8CBB4"), bevel=1.8, tone=0.16)
    # hull: a plump teardrop with a rounded nose
    hull = blob([(20, 50), (28, 36), (50, 30), (72, 34), (90, 48), (88, 56), (70, 68), (46, 72), (26, 66)])
    part(c, hull, HULL, bevel=3.0, tone=0.2)
    # belly shade
    belly = mul(blob([(20, 60), (50, 64), (90, 54), (70, 70), (46, 74), (26, 68)]), hull)
    paste_mask(c, solid((S, S), HULL_D, 120), belly)
    # green stripe along the flank
    flank = mul(line([(24, 58), (50, 56), (84, 54)], 3.6), hull)
    paste_mask(c, solid((S, S), STRIPE), flank)
    # canopy
    can = blob([(48, 36), (58, 30), (74, 36), (84, 47), (66, 50), (50, 50)])
    part(c, can, CANOPY if not broken else hexc("5E8FB8"), bevel=2.4, tone=0.3, spec=False)
    glint = line([(55, 38), (68, 38)], 2.4)
    paste_mask(c, solid((S, S), (255, 255, 255), 190), mul(glint, can))
    glint2 = line([(72, 41), (76, 44)], 1.8)
    paste_mask(c, solid((S, S), (255, 255, 255), 150), mul(glint2, can))
    # a porthole door
    door = rrect(36, 46, 46, 62, 3)
    part(c, door, hexc("EFE3CF"), seam=2.2, bevel=1.0, spec=False)
    part(c, ell(41, 52, 2.2), hexc("FFC928"), seam=0, flat=True, spec=False)
    if broken:
        # cracks across the canopy
        crack = [(60, 33), (63, 40), (59, 44), (64, 49)]
        paste_mask(c, solid((S, S), (255, 255, 255)), mul(line(crack, 1.5), can))
        paste_mask(c, solid((S, S), PLUM, 255), mul(line([(63, 40), (70, 41)], 1.2), can))
        # a missing hull panel: a dark hole with torn edges
        hole = blob([(60, 56), (68, 54), (76, 58), (72, 66), (63, 66)])
        part(c, hole, hexc("2A1233"), seam=2.6, flat=True, spec=False)
        paste_mask(c, solid((S, S), hexc("FF8A2A")), mul(ell(68, 62, 3.4, 2), hole))
        # scorch smudges
        for (x, y, r) in ((30, 52, 7), (52, 66, 5)):
            paste_mask(c, solid((S, S), hexc("3B2A3A"), 130), mul(ell(x, y, r, r * 0.6).filter(ImageFilter.GaussianBlur(5)), hull))


def icon_ship():
    c = layer()
    shuttle_parts(c)
    c = rotate_layer(c, -10)
    return c


def smoke(c, x, y, scale=1.0):
    for (dx, dy, r) in ((0, 0, 8.5), (-5, -12, 9.5), (2, -25, 8.5), (-3, -37, 6.5)):
        part(c, ell(x + dx * scale, y + dy * scale, r * scale), hexc("B7AEC4"), bevel=1.8, tone=0.2, spec=False, seam=2.6)


def icon_ship_broken():
    c = layer()
    shuttle_parts(c, broken=True)
    c = rotate_layer(c, 14, 50, 58)
    out = layer()
    smoke(out, 40, 48, 1.0)
    out.alpha_composite(c)
    return out


def icon_launch():
    ship = layer()
    shuttle_parts(ship)
    # scale the shuttle down and move it right so the flame has room behind it
    small = ship.resize((round(S * 0.8), round(S * 0.8)), Image.LANCZOS)
    c = layer()
    c.alpha_composite(small, (int((50 - 40 + 22) * K), int((50 - 40) * K)))
    f = layer()
    part(f, blob([(40, 50), (22, 36), (0, 50), (22, 64)]), hexc("FF6A1A"), bevel=1.6, tone=0.15, spec=False)
    part(f, blob([(38, 50), (24, 41), (9, 50), (24, 59)]), hexc("FFC928"), seam=0, flat=True, spec=False)
    part(f, blob([(36, 50), (26, 45), (17, 50), (26, 55)]), (255, 250, 220), seam=0, flat=True, spec=False)
    f.alpha_composite(c)
    c = rotate_layer(f, -52, 50, 50)
    for (x, y, r) in ((20, 86, 8), (33, 91, 6.5), (8, 76, 6)):
        part(c, ell(x, y, r), hexc("F6F1FF"), bevel=1.4, tone=0.1, spec=False, seam=2.6)
    for (x, y, r) in ((86, 22, 4.2), (92, 52, 2.8)):
        part(c, star(x, y, r), GOLD, seam=2.0, bevel=0.5, spec=False)
    return c


def star(cx, cy, r, points=5, inner=0.46, rot=-90):
    pts = []
    for i in range(points * 2):
        rad = r if i % 2 == 0 else r * inner
        a = math.radians(rot + 180 * i / points)
        pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
    m = poly(pts)
    return m.filter(ImageFilter.GaussianBlur(r * 0.12 * K)).point(lambda v: 255 if v > 118 else 0).filter(ImageFilter.GaussianBlur(1)).point(lambda v: 255 if v > 128 else 0)


def icon_repair():
    c = layer()
    # the ship panel: a cream plate with a green stripe and rivets, tilted
    panel = layer()
    plate = rrect(16, 20, 86, 80, 11)
    part(panel, plate, HULL, bevel=2.8, tone=0.2)
    stripe = mul(line([(18, 52), (86, 48)], 8), plate)
    paste_mask(panel, solid((S, S), STRIPE), stripe)
    paste_mask(panel, solid((S, S), darker(STRIPE, 0.3), 160), mul(line([(18, 56), (86, 52)], 1.6), plate))
    for (x, y) in ((28, 31), (74, 33), (74, 70), (30, 70)):
        part(panel, ell(x, y, 2.8), hexc("9C8FA8"), seam=2, bevel=0.8, spec=False)
    c.alpha_composite(rotate_layer(panel, -8))
    # the wrench: gold, jaw at top-right, crossing the plate at 45 degrees
    w = layer()
    handle = rrect(44, 36, 56, 98, 6)
    head = ell(50, 24, 17)
    jaw = rrect(42, 0, 58, 22, 3)
    jaw_cut = poly([(50, 24), (41, 6), (59, 6)])
    jaw_cut = add(jaw_cut, ell(50, 10, 8.5, 9))
    headm = sub(head, jaw_cut)
    part(w, handle, hexc("B8B2D0"), bevel=2.4, tone=0.28)
    part(w, headm, hexc("B8B2D0"), bevel=2.8, tone=0.28)
    part(w, ell(50, 90, 4.4), PLUM, seam=0, flat=True, spec=False)
    gl = mul(line([(47, 44), (47, 82)], 2.2), handle)
    paste_mask(w, solid((S, S), (255, 255, 255), 130), gl)
    band = mul(rrect(44, 62, 56, 70, 1), handle)
    paste_mask(w, solid((S, S), GOLD), band)
    c.alpha_composite(rotate_layer(w, 42, 50, 50))
    return c


def icon_catch():
    c = layer()
    segs = [(-60, -12), (30, 78), (120, 168), (210, 258)]
    for a0, a1 in segs:
        seg = sector(50, 50, 29, 45, a0, a1)
        seg = seg.filter(ImageFilter.GaussianBlur(4)).point(lambda v: 255 if v > 128 else 0)
        part(c, seg, MINT, bevel=2.4, tone=0.24, spec=False)
    part(c, ell(50, 50, 21), hexc("5B3B86"), seam=2.4, bevel=2.2, tone=0.12, spec=False, flat=True)
    part(c, ell(50, 50, 21), hexc("7A52B0"), seam=0, bevel=0, tone=0.15, spec=False)
    part(c, star(50, 52, 18), GOLD, seam=2.6, bevel=1.8, tone=0.22)
    paste_mask(c, solid((S, S), (255, 255, 255), 220), ell(44, 44, 2.6, 1.8, -30))
    return c


def icon_fuse():
    """Collection and fusion: two small aliens (purple, orange) merge into one bigger mint alien, a gold star above."""
    c = layer()
    moss_head(c, 25, 30, 36, 31, col=hexc("9B6CE0"), sprout_on=False)
    moss_head(c, 25, 70, 36, 31, col=hexc("FF9A3C"), sprout_on=False)
    for (x, y) in ((46, 50),):
        part(c, rrect(x - 8, y - 2.4, x + 8, y + 2.4, 1.2), GOLD, seam=2, bevel=0.6, spec=False)
        part(c, rrect(x - 2.4, y - 8, x + 2.4, y + 8, 1.2), GOLD, seam=2, bevel=0.6, spec=False)
    moss_head(c, 74, 58, 48, 42)
    part(c, star(84, 22, 11), GOLD, seam=2.4, bevel=1.4, tone=0.22)
    return c


ICONS = {
    "Ship": icon_ship,
    "ShipBroken": icon_ship_broken,
    "Alien": icon_alien,
    "Scrap": icon_scrap,
    "Crew": icon_crew,
    "Repair": icon_repair,
    "Launch": icon_launch,
    "Verdant": icon_verdant,
    "Menu": icon_menu,
    "Catch": icon_catch,
    "ArrowNext": icon_arrow,
    "Fuse": icon_fuse,
}


def render(key):
    art = ICONS[key]()
    art = finish(art)
    art = fit(art, 0.84)
    return art.resize((128, 128), Image.LANCZOS)


def sheet(keys):
    tiles = [(k, Image.open(OUT / f"{k}.png").convert("RGBA")) for k in keys]
    cols = len(tiles)
    sizes = (128, 48, 24)
    w = cols * 140 + 20
    h = len(sizes) * 2 * 150 + 20
    img = Image.new("RGB", (w, h), (255, 255, 255))
    d = ImageDraw.Draw(img)
    for bi, bg in enumerate(((255, 255, 255), (40, 24, 54))):
        for si, sz in enumerate(sizes):
            y0 = 10 + (bi * len(sizes) + si) * 150
            d.rectangle([0, y0 - 5, w, y0 + 145], fill=bg)
            for ci, (k, t) in enumerate(tiles):
                im = t.resize((sz, sz), Image.LANCZOS)
                img.paste(im, (10 + ci * 140 + (128 - sz) // 2, y0 + (128 - sz) // 2), im)
                if si == 0:
                    d.text((10 + ci * 140, y0 + 130), k, fill=(0, 0, 0) if bi == 0 else (255, 255, 255))
    SHEET.parent.mkdir(parents=True, exist_ok=True)
    img.save(SHEET)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--sheet", action="store_true")
    args = ap.parse_args()
    keys = [k for k in ICONS if not args.only or k in args.only.split(",")]
    OUT.mkdir(parents=True, exist_ok=True)
    for k in keys:
        render(k).save(OUT / f"{k}.png")
        print("wrote", k)
    if args.sheet:
        sheet(list(ICONS))


if __name__ == "__main__":
    main()
