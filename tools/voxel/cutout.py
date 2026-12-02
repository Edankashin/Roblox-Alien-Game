#!/usr/bin/env python3
"""Cut a creature out of a concept or reference image (rembg, isnet-general-use) and write its mask with the holes filled.

    <python with rembg> tools/voxel/cutout.py IMG OUT_PREFIX [--box x0,y0,x1,y1]
writes OUT_PREFIX_cut.png (RGBA, the creature on transparency) and OUT_PREFIX_mask.png (white = creature, holes inside it filled).
The model downloads once (about 180 MB) into ~/.rembg. A mask for tools/voxel/checks.py iou and measure.
"""
import sys

import numpy as np
from PIL import Image
from rembg import new_session, remove


def fill_holes(m):
    h, w = m.shape
    outside = np.zeros_like(m)
    stack = [(x, 0) for x in range(w)] + [(x, h - 1) for x in range(w)] + [(0, y) for y in range(h)] + [(w - 1, y) for y in range(h)]
    while stack:
        x, y = stack.pop()
        if x < 0 or y < 0 or x >= w or y >= h or outside[y, x] or m[y, x]:
            continue
        outside[y, x] = True
        stack.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    return ~outside


def main():
    img, prefix = sys.argv[1], sys.argv[2]
    im = Image.open(img).convert("RGB")
    if "--box" in sys.argv:
        im = im.crop(tuple(int(v) for v in sys.argv[sys.argv.index("--box") + 1].split(",")))
    out = remove(im, session=new_session("isnet-general-use"))
    out.save(prefix + "_cut.png")
    m = fill_holes(np.asarray(out.getchannel("A")) > 128)
    Image.fromarray((m * 255).astype(np.uint8)).save(prefix + "_mask.png")
    print("%s_mask.png: %d creature pixels of %d" % (prefix, m.sum(), m.size))


if __name__ == "__main__":
    main()
