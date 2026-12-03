#!/usr/bin/env python3
"""A PREVIEW (round 2) of World 1's seven ground tiles drawn to look like the Verdant concept picture
(media/redesign-2026-12/design/concepts/preferred/01_Verdant.jpg), not as a recolour of the old tiles: GrassTop, GrassSide, Dirt, Path,
Stone, Rock, Water. Same format as tools/blocky/world_tiles.py (64 x 64 PNG, 8 x 8 cells of 8 texels, a one-texel grout, seamless: every
hash is on the cell's place modulo the tile) but new painters; the colours are read off crops of the picture (the SAMPLED table below).

    python3 -I tools/blocky/retile_preview.py        # writes media/redesign-2026-12/tiles-preview/<Key>.png and sheet.jpg

Writes nothing under assets/ and changes no BlockTiles id. Pillow for the sheet (crop of the picture, the old tile, the new tile, each 4 x 4).
"""
from __future__ import annotations

import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import cells as C  # noqa: E402
import raster  # noqa: E402
import world_tiles as W  # noqa: E402

OUT = ROOT / "media/redesign-2026-12/tiles-preview"
PICTURE = ROOT / "media/redesign-2026-12/design/concepts/preferred/01_Verdant.jpg"
N, PX = W.N, W.PX
SIZE = N * PX
# where in the picture each surface was read (x0, y0, x1, y1 in the 1536 x 1024 image)
CROPS = {"GrassTop": (0, 330, 60, 370), "GrassSide": (440, 110, 560, 190), "Dirt": (0, 200, 70, 280), "Path": (520, 480, 590, 530),
         "Stone": (80, 427, 165, 467), "Rock": (633, 173, 733, 267), "Water": (830, 380, 930, 430)}
# colours read off those crops (median-cut of each crop, then nudged to the nearest clean hex)
SAMPLED = {
    "grass": {"base": "4E9E3C", "soft": "5FB446", "shade": "3F8A34", "dark": "2F6B2E", "lime": "6CB840", "lime2": "5A9E34", "flowerY": "F8D840"},
    "earth": {"base": "9A5A3A", "dark": "5E3A38", "deep": "83482F", "orange": "C8683A", "purple": "7A6AA8"},
    "brick": {"base": "FBB074", "light": "FFC692", "dark": "E28E50", "mortar": "8A4A2E"},
    "stone": {"base": "B2AEC6", "light": "C4C0D8", "dim": "A4A0BA", "joint": "8884A2"},
    "rock": {"base": "5E5F8E", "mid": "68699A", "dim": "56577F", "dark": "4A4B73", "lit": "7F7FAE", "crack": "3E3F66"},
    "water": {"base": "3BC8E8", "deep": "1EA8D0", "spark": "D8FAFF", "bright": "8CF0FF"},
}


def rgb(h):
    return C.hex_rgb("#" + h)


def h(seed, c, r, *more):
    return C.rand(seed, c % N, r % N, *more)


def pick(seed, c, r, table):
    """A colour of `table` [(share, hex), ...] from the cell's hash."""
    x, acc = h(seed, c, r), 0.0
    for share, col in table:
        acc += share
        if x < acc:
            return col
    return table[-1][1]


# each painter: (column, row from the top) -> (hex, shade steps, grout weight)
def grass_top(c, r):
    """Round 3, calm: a mid emerald base (about 60 percent), soft clumps a shade lighter or darker, no flower cell (see below)."""
    g = SAMPLED["grass"]
    c, r = c % N, r % N
    v = 0.65 * W.pnoise(501, c, r, 4) + 0.35 * h(503, c, r)
    col = g["soft"] if v > 0.705 else (g["shade"] if v < 0.54 else g["base"])
    # no flower cell: one in 64 repeated every 2 studs reads as a polka-dot grid at 8 x 8 (the checked repetition), so the flowers are props
    return col, 0.0, 0.6


def earth_cell(c, r, purple=True):
    e = SAMPLED["earth"]
    c, r = c % N, r % N
    x = 0.6 * h(511, c // 2, r // 2) + 0.4 * h(513, c, r)      # blocks of two cells with their own shade, a little noise on top
    if x < 0.18:
        return e["dark"]
    if x < 0.34:
        return e["deep"]
    if purple and x > 0.90 and h(515, c, r) < 0.5:
        return e["purple"]
    if x > 0.74:
        return e["orange"]
    return e["base"]


def grass_side(c, r):
    g = SAMPLED["grass"]
    c, r = c % N, r % N
    # a thick overhang: the lime cap, emerald under it, a dark cell, and hanging cells of uneven length (0 to 3 more) below
    depth = 2 + int(h(521, c, 0) * 2)                      # 2 to 3 rows of body under the cap
    hang = int(h(523, c, 1) * 4) if h(525, c, 2) < 0.6 else 0
    if r == 0:
        return (g["lime"] if h(527, c, 0) < 0.7 else g["lime2"]), 0.0, 0.6
    if r <= depth:
        return (g["base"] if h(529, c, r) < 0.7 else g["lime2"]), 0.0, 0.6
    if r <= depth + hang:
        return (g["dark"] if r == depth + hang else g["base"]), 0.0, 0.6
    return earth_cell(c, r, False), 0.0, 0.8


def dirt(c, r):
    return earth_cell(c, r), 0.0, 0.8


def path(c, r):
    b = SAMPLED["brick"]
    c, r = c % N, r % N
    off = (r % 2) * 1
    k = ((c + off) % N) // 2                    # the brick of this row (four 2 x 1 bricks, the odd rows shifted a cell)
    first = (c + off) % 2 == 0
    col = pick(531, k, r, [(0.14, b["light"]), (0.24, b["dark"]), (0.62, b["base"])])
    return col, ("brick", first), 0.0


def stone(c, r):
    s = SAMPLED["stone"]
    c, r = c % N, r % N
    row = r // 4
    shift = 2 * row                                          # blocks 3 x 3 cells and a joint cell, the upper row shifted by two
    col = ((c + shift) % N) // 4
    if r % 4 == 3 or (c + shift) % 4 == 3:
        return s["joint"], 0.0, 0.0
    base = pick(541, col, row, [(0.30, s["light"]), (0.30, s["dim"]), (0.40, s["base"])])
    if r % 4 == 0 and (c + shift) % 4 == 0:
        base = s["light"]                                    # the lit corner
    return base, 0.0, 0.6


def rock(c, r):
    k = SAMPLED["rock"]
    c, r = c % N, r % N
    colgrp = (0, 0, 1, 2, 2, 3, 4, 4)[c]                    # vertical slabs one to two cells wide, each with its own strata
    bounds, y, j = [], 0, 0
    while y < N:
        y += 2 + int(C.rand(551, colgrp, j) * 4)             # 2 to 5 rows
        bounds.append(y)
        j += 1
    idx, top = 0, 0
    for n, b in enumerate(bounds):
        if r < b:
            idx, top = n, (bounds[n - 1] if n else 0)
            break
    if r == top:
        col = k["lit"] if C.rand(553, colgrp, idx) < 0.35 else k["mid"]
    else:
        col = pick(555, colgrp, idx, [(0.38, k["base"]), (0.30, k["mid"]), (0.24, k["dim"]), (0.08, k["dark"])])
    if c in (1, 4, 6) and C.rand(557, c, idx) < 0.25 and r != top:
        col = k["crack"]                                     # a dark violet crack down part of a slab
    return col, 0.0, 0.5


def water(c, r):
    w = SAMPLED["water"]
    c, r = c % N, r % N
    x = h(561, c, r)
    if x < 0.07:
        return w["spark"], 0.0, 0.0
    if x < 0.14:
        return w["bright"], 0.0, 0.0
    band = (r in (2, 5)) or (r in (3, 6) and h(563, c, r) < 0.3)
    return (w["deep"] if band else w["base"]), 0.0, 0.0


PAINTERS = {"GrassTop": grass_top, "GrassSide": grass_side, "Dirt": dirt, "Path": path, "Stone": stone, "Rock": rock, "Water": water}


def render(key):
    paint = PAINTERS[key]
    mortar = rgb(SAMPLED["brick"]["mortar"])
    buf = bytearray(SIZE * SIZE * 3)
    stride = SIZE * 3
    for r in range(N):
        for c in range(N):
            hexcol, steps, weight = paint(c, r)
            base = rgb(hexcol)
            col = bytes(base)
            dark = bytes(C.shade(base, C.GROUT_STEPS * W.STEP * weight)) if weight else col
            for y in range(PX):
                for x in range(PX):
                    px = col
                    if key == "Path":
                        if y >= PX - 2 or (x >= PX - 2 and not steps[1]):    # mortar: under every brick and at the end of the second cell
                            px = bytes(mortar)
                    elif weight and (y >= PX - C.GROUT or x >= PX - C.GROUT):
                        px = dark
                    k = (r * PX + y) * stride + (c * PX + x) * 3
                    buf[k:k + 3] = px
    return buf


def sheet():
    from PIL import Image, ImageDraw
    pic = Image.open(PICTURE).convert("RGB")
    scale, rep, gap, label = 2, 4, 10, 18
    side = SIZE * rep * scale
    out = Image.new("RGB", (side * 3 + gap * 4, (side + label + gap) * len(PAINTERS) + gap), (236, 236, 232))
    draw = ImageDraw.Draw(out)
    for n, key in enumerate(PAINTERS):
        y = gap + n * (side + label + gap)
        crop = pic.crop(CROPS[key])
        k = max(side / crop.width, side / crop.height)
        crop = crop.resize((int(crop.width * k), int(crop.height * k)), Image.LANCZOS).crop((0, 0, side, side))
        panels = [("picture", crop)]
        for name, path in (("old", W.OUT / ("%s.png" % key)), ("new", OUT / ("%s.png" % key))):
            img = Image.open(path).convert("RGB")
            big = Image.new("RGB", (SIZE * rep, SIZE * rep))
            for a in range(rep):
                for b in range(rep):
                    big.paste(img, (a * SIZE, b * SIZE))
            panels.append((name, big.resize((side, side), Image.NEAREST)))
        for col, (name, img) in enumerate(panels):
            x = gap + col * (side + gap)
            out.paste(img, (x, y + label))
            draw.text((x, y + 4), "%s %s" % (key, name), fill=(20, 20, 20))
    out.save(OUT / "sheet.jpg", quality=72, optimize=True)
    img = Image.open(OUT / "GrassTop.png").convert("RGB")      # the repetition check: GrassTop 8 x 8, 16 studs a side
    big = Image.new("RGB", (SIZE * 8, SIZE * 8))
    for a in range(8):
        for b in range(8):
            big.paste(img, (a * SIZE, b * SIZE))
    big.resize((SIZE * 8 * 2, SIZE * 8 * 2), Image.NEAREST).save(OUT / "GrassTop_8x8.jpg", quality=80)


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    for key in PAINTERS:
        raster.write_png(str(OUT / ("%s.png" % key)), SIZE, SIZE, render(key), 3)
    sheet()
    print("wrote", len(PAINTERS), "tiles and the sheet to", OUT.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
