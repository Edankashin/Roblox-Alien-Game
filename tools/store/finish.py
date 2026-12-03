#!/usr/bin/env python3
"""Finish a store thumbnail render without an image model: light and effects composited over the real render, never redrawing it.

    python3 -I tools/store/finish.py IN.png OUT.png --hero X,Y --colour RRGGBB [--strength 1.0] [--seed 1]

Adds, in the game's blocky look (everything snaps to an 8 px cell): a soft glow and square light rays in the hero's rarity colour behind
the hero point, bloom on what already glows, square motes around the hero (none over the title band or the bottom fifth), a light
vignette and a small saturation lift. The render's pixels are only brightened or tinted, so every alien stays the real asset.
"""
from __future__ import annotations

import argparse
import math
import random

import numpy as np
from PIL import Image, ImageFilter

CELL = 8


def blocky(a: np.ndarray) -> np.ndarray:
    h, w = a.shape
    small = a[: h - h % CELL, : w - w % CELL].reshape(h // CELL, CELL, w // CELL, CELL).mean((1, 3))
    return np.kron(small, np.ones((CELL, CELL)))[:h, :w] if (h % CELL == 0 and w % CELL == 0) else np.pad(np.kron(small, np.ones((CELL, CELL))), ((0, h % CELL), (0, w % CELL)), mode="edge")


def screen(base: np.ndarray, colour: np.ndarray, alpha: np.ndarray) -> np.ndarray:
    return 1 - (1 - base) * (1 - colour[None, None, :] * alpha[:, :, None])


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--hero", required=True)
    ap.add_argument("--colour", required=True)
    ap.add_argument("--strength", type=float, default=1.0)
    ap.add_argument("--seed", type=int, default=1)
    a = ap.parse_args()
    rnd = random.Random(a.seed)
    im = Image.open(a.src).convert("RGB")
    w, h = im.size
    base = np.asarray(im, float) / 255
    hx, hy = (float(v) for v in a.hero.split(","))
    col = np.array([int(a.colour[i : i + 2], 16) / 255 for i in (0, 2, 4)])
    yy, xx = np.mgrid[0:h, 0:w]
    dx, dy = xx - hx, yy - hy
    r = np.hypot(dx, dy) / h
    ang = np.arctan2(dy, dx)
    lum = base @ np.array([0.299, 0.587, 0.114])
    # what is dark and unsaturated takes the light; the bright, saturated creatures keep their own colours
    sat = base.max(2) - base.min(2)
    take = np.clip(1.15 - 0.55 * sat - 0.35 * lum, 0.25, 1)

    glow = np.exp(-(r / 0.42) ** 2)
    rays = np.zeros_like(r)
    for k in range(14):
        centre = -math.pi + (k + rnd.uniform(-0.25, 0.25)) * (2 * math.pi / 14)
        width = rnd.uniform(0.05, 0.11)
        d = np.abs((ang - centre + math.pi) % (2 * math.pi) - math.pi)
        rays = np.maximum(rays, np.clip(1 - d / width, 0, 1) * rnd.uniform(0.5, 1.0))
    rays *= np.exp(-(r / 0.75) ** 2) * np.clip(r / 0.12, 0, 1)
    out = screen(base, col, blocky(glow * 0.30 * a.strength) * take)
    out = screen(out, 0.5 * col + 0.5, blocky(rays * 0.26 * a.strength) * take)

    # bloom on what already glows
    bright = np.clip((lum - 0.78) / 0.22, 0, 1)[:, :, None] * base
    bloom = np.asarray(Image.fromarray((bright * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(14)), float) / 255
    out = 1 - (1 - out) * (1 - bloom * 0.45 * a.strength)

    # square motes around the hero
    motes = np.zeros((h, w))
    tint = np.zeros((h, w))
    for _ in range(int(60 * a.strength)):
        rad = rnd.uniform(0.18, 0.62) * h
        t = rnd.uniform(0, 2 * math.pi)
        cx, cy = hx + math.cos(t) * rad * 1.25, hy + math.sin(t) * rad * 0.8
        size = rnd.choice((1, 1, 1, 2)) * CELL
        cx, cy = int(cx // CELL * CELL), int(cy // CELL * CELL)
        if cx < 0 or cy < h * 0.17 or cx + size > w or cy + size > h * 0.8:
            continue
        motes[cy : cy + size, cx : cx + size] = rnd.uniform(0.55, 1.0)
        tint[cy : cy + size, cx : cx + size] = rnd.random()
    halo = np.asarray(Image.fromarray((motes * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7)), float) / 255
    out = screen(out, col, halo * 0.7)
    mote_col = np.where(tint[:, :, None] > 0.5, 1.0, 0.45 * col[None, None, :] + 0.55)
    out = out * (1 - motes[:, :, None]) + mote_col * motes[:, :, None]

    # vignette and grade
    vr = np.hypot((xx - w / 2) / (w / 2), (yy - h / 2) / (h / 2))
    out *= (1 - 0.20 * np.clip(vr - 0.75, 0, 1) ** 1.5 / 0.25 ** 0.5)[:, :, None].clip(0.7, 1)
    grey = (out @ np.array([0.299, 0.587, 0.114]))[:, :, None]
    out = grey + (out - grey) * 1.10
    out = (out - 0.5) * 1.04 + 0.5
    Image.fromarray((out.clip(0, 1) * 255).astype(np.uint8)).save(a.dst, optimize=True)
    print("wrote", a.dst)


if __name__ == "__main__":
    main()
