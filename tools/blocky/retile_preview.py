#!/usr/bin/env python3
"""A PREVIEW of World 1's seven ground tiles in the Verdant palette of tools/blocky/worlds/kit.json (B64, second pass): GrassTop, GrassSide,
Dirt, Path, Stone, Rock, Water, redrawn by tools/blocky/world_tiles.py's own painters (the same cells and noise) with the new colours.

    python3 -I tools/blocky/retile_preview.py        # writes media/redesign-2026-12/tiles-preview/<Key>.png and sheet.jpg

Writes nothing under assets/ and changes no BlockTiles id: the PNGs here are for Ethan's look. Pillow for the sheet.
"""
from __future__ import annotations

import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import world_tiles as W  # noqa: E402
import raster  # noqa: E402

OUT = ROOT / "media/redesign-2026-12/tiles-preview"
# key: (base, aux, accent): the kit colours (kit.json): grass 5DBE45 with lush 3FA040 flecks, earth 7A4A38, path E0A878, stone 9C98B2, rock 6B5A78, water 1FB8E0
NEW = {
    "GrassTop": ("#5DBE45", None, "#3FA040"),
    "GrassSide": ("#5DBE45", "#7A4A38", "#3FA040"),
    "Dirt": ("#7A4A38", None, None),
    "Path": ("#E0A878", None, None),
    "Stone": ("#9C98B2", None, None),
    "Rock": ("#6B5A78", None, None),
    "Water": ("#1FB8E0", None, None),
}


def fleck(painter, seed):
    """The lush flecks: about one grass cell in eight takes the accent colour (the same cell, the same shade step)."""
    def paint(i, j):
        key, lvl, mat = painter(i, j)
        if key == "base" and W.h(seed, i % W.N, j % W.N) < 0.125:
            key = "accent"
        return key, lvl, mat
    return paint


def main() -> int:
    from PIL import Image, ImageDraw
    OUT.mkdir(parents=True, exist_ok=True)
    old_tiles = {}
    for key, (base, aux, accent) in NEW.items():
        world, mat, ob, oa, oc, what = W.TILES[key]
        old_tiles[key] = Image.open(W.OUT / ("%s.png" % key)).convert("RGB")
        W.TILES[key] = (world, mat, base, aux, accent, what)
        if key in ("GrassTop", "GrassSide"):
            W.PAINTERS[key] = fleck(W.PAINTERS[key], 401)
        raster.write_png(str(OUT / ("%s.png" % key)), W.SIZE, W.SIZE, W.tile(key), 3)
    scale, rep, gap, label = 3, 4, 12, 22
    side = W.SIZE * rep * scale
    sheet = Image.new("RGB", (side * 2 + gap * 3, (side + label + gap) * len(NEW) + gap), (236, 236, 232))
    draw = ImageDraw.Draw(sheet)
    for n, key in enumerate(NEW):
        y = gap + n * (side + label + gap)
        for col, (name, img) in enumerate((("old", old_tiles[key]), ("new", Image.open(OUT / ("%s.png" % key)).convert("RGB")))):
            x = gap + col * (side + gap)
            big = Image.new("RGB", (W.SIZE * rep, W.SIZE * rep))
            for a in range(rep):
                for b in range(rep):
                    big.paste(img, (a * W.SIZE, b * W.SIZE))
            sheet.paste(big.resize((side, side), Image.NEAREST), (x, y + label))
            draw.text((x, y + 4), "%s %s" % (key, name), fill=(20, 20, 20))
    sheet.save(OUT / "sheet.jpg", quality=90)
    print("wrote", len(NEW), "tiles and the sheet to", OUT.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
