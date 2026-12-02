#!/usr/bin/env python3
"""Carve a creature's solid volume from its reference silhouettes (a visual hull), so the assembled model's overall form matches the
references by construction; the component parts then give the detail inside it.

    python3 -I tools/voxel/hull.py SPEC_JSON OUT_NPZ  view:MASK:dx,dy,dz [view:MASK:dx,dy,dz ...] [--height 54] [--mirror]

Each view is an orthographic direction (Blender axes as in assemble.py: from the model to the camera; -Y is the creature's front, +X its left,
+Z up) and a mask (white = creature). A voxel survives when its centre projects inside every mask. The masks are aligned to the projected
grid by their bounding boxes (height-normalised, as checks.py iou does), iterating a few times as the hull settles. --mirror keeps the
hull symmetric in x. Writes a boolean grid (x, y, z in creature cells, y up) with its origin offset, and prints the occupancy.
"""
import json
import sys

import numpy as np
from PIL import Image


def to_bl(x, y, z):
    return np.stack([-x, z, y], -1)


def basis(d):
    d = np.array(d, float)
    d /= np.linalg.norm(d)
    up = np.array([0, 0, 1.0]) if abs(d[2]) < 0.95 else np.array([0, 1.0, 0])
    right = np.cross(up, d)  # camera looking along -d: screen right
    right /= np.linalg.norm(right)
    sup = np.cross(d, right)
    return right, sup


def main():
    args = sys.argv[1:]
    H = int(args[args.index("--height") + 1]) if "--height" in args else 54
    mirror = "--mirror" in args
    views = [a for a in args[2:] if a.count(":") == 2]
    W = H  # half-width in cells, generous
    xs, ys, zs = np.meshgrid(np.arange(-W, W), np.arange(0, H), np.arange(-W, W), indexing="ij")
    occ = np.ones(xs.shape, bool)
    centres = to_bl(xs + 0.5, ys + 0.5, zs + 0.5)
    masks = []
    for v in views:
        name, path, d = v.split(":")
        m = np.asarray(Image.open(path).convert("L")) > 128
        yy, xx = np.nonzero(m)
        masks.append((name, m, (xx.min(), yy.min(), xx.max() + 1, yy.max() + 1), basis([float(t) for t in d.split(",")])))
    # pass 1, the flat views (no elevation): fixed scale, pixels per cell = mask height / H, feet at the mask bottom, centred on x = 0 / z = 0
    # pass 2, the angled views: aligned once to the pass-1 hull's projected box, then carved
    def carve(entry, align):
        name, m, (mx0, my0, mx1, my1), (right, sup) = entry
        u = centres @ right
        w = -(centres @ sup)
        if align is None:
            s_ = (my1 - my0) / H
            cu = (mx0 + mx1) / 2
            px = np.round(u * s_ + cu).astype(int)
            py = np.round(my1 + w * s_).astype(int)  # w = -height for a level view, so y 0 lands on the mask bottom
        else:
            uo, wo = u[align], w[align]
            u0, u1, w0, w1 = uo.min(), uo.max(), wo.min(), wo.max()
            s_ = (my1 - my0) / (w1 - w0 + 1e-9)
            px = np.round((u - (u0 + u1) / 2) * s_ + (mx0 + mx1) / 2).astype(int)
            py = np.round((w - w0) * s_ + my0).astype(int)
        inside = (px >= 0) & (py >= 0) & (px < m.shape[1]) & (py < m.shape[0])
        hit = np.zeros(occ.shape, bool)
        hit[inside] = m[py[inside], px[inside]]
        return hit
    flat = [e for e in masks if abs(e[3][1][2]) > 0.999]  # screen-up is world up: a level view
    tilted = [e for e in masks if e not in flat]
    for e in flat:
        occ &= carve(e, None)
        print("%s: %d cells" % (e[0], occ.sum()))
    if mirror:
        occ &= occ[::-1, :, :]
    base = occ.copy()
    for e in tilted:
        occ &= carve(e, base)
        print("%s: %d cells" % (e[0], occ.sum()))
    if mirror:
        occ &= occ[::-1, :, :]
    np.savez_compressed(sys.argv[2], occ=occ, offset=np.array([-W, 0, -W]))
    ix, iy, iz = np.nonzero(occ)
    print("hull: %d cells, x %d..%d y %d..%d z %d..%d" % (occ.sum(), ix.min() - W, ix.max() - W, iy.min(), iy.max(), iz.min() - W, iz.max() - W))


if __name__ == "__main__":
    main()
