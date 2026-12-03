#!/usr/bin/env python3
"""Fast preview of voxel parts without Blender: flat-colour pictures from the benchmark camera, the front and the side, and the
silhouette overlap with the benchmark cut-out. For part builders to iterate in seconds; assemble.py stays the real build.

    python3 -I tools/voxel/preview.py WORK [--bench CUT.png] [--only part,part] [--az 118 --el 17]

Reads WORK/parts/*.json (vox.Part files: cells [x, y, z, "RRGGBB"], x = the creature's right, y = up, z = its back).
Writes WORK/preview/bench.png (model beside the benchmark), front.png, side.png, overlay.png (green both, red only in the benchmark,
blue only in the model) and prints the IoU. The camera looks from the creature's front-right (az 118, el 17 fits the Zapfinch benchmark).
"""
from __future__ import annotations

import glob
import json
import math
import os
import sys

import numpy as np
from PIL import Image

SC = 12  # pixels a cell


def opt(args, name, default=None):
    return args[args.index(name) + 1] if name in args else default


def render(P, RGB, az, el):
    a, e = math.radians(az), math.radians(el)
    f = np.array([math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e)])
    r = np.cross([0, 1, 0.0], f)
    r /= np.linalg.norm(r)
    u = np.cross(f, r)
    X, Y, Z = P @ r, P @ u, P @ f
    w, h = int((X.max() - X.min() + 3) * SC), int((Y.max() - Y.min() + 3) * SC)
    img = np.zeros((h, w, 4), np.uint8)
    xi = ((X - X.min() + 1.5) * SC).astype(int)
    yi = ((Y.max() - Y + 1.5) * SC).astype(int)
    k = int(SC * 0.75)
    # shade by which way the cell faces the light is unknown here: darken by depth a little so layers read
    zn = (Z - Z.min()) / max(1e-6, Z.max() - Z.min())
    for i in np.argsort(Z):
        c = (RGB[i] * (0.72 + 0.28 * zn[i])).astype(np.uint8)
        img[max(0, yi[i] - k) : yi[i] + k + 1, max(0, xi[i] - k) : xi[i] + k + 1] = (c[0], c[1], c[2], 255)
    return img


def norm(m, H=400):
    ys, xs = np.nonzero(m)
    m = m[ys.min() : ys.max() + 1, xs.min() : xs.max() + 1]
    W = max(1, round(m.shape[1] * H / m.shape[0]))
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize((W, H), Image.NEAREST)) > 0


def main() -> int:
    args = sys.argv[1:]
    work = args[0]
    only = opt(args, "--only")
    az, el = float(opt(args, "--az", 118)), float(opt(args, "--el", 17))
    cells = []
    for path in sorted(glob.glob(os.path.join(work, "parts", "*.json"))):
        part = json.load(open(path))
        if only and part["name"] not in only.split(","):
            continue
        cells += part["cells"]
    if not cells:
        print("no cells")
        return 1
    P = np.array([c[:3] for c in cells], float)
    RGB = np.array([[int(c[3][i : i + 2], 16) for i in (0, 2, 4)] for c in cells], float)
    out = os.path.join(work, "preview")
    os.makedirs(out, exist_ok=True)
    bench = render(P, RGB, az, el)
    Image.fromarray(render(P, RGB, 180, 0)).save(os.path.join(out, "front.png"))
    Image.fromarray(render(P, RGB, 90, 0)).save(os.path.join(out, "side.png"))
    print("cells %d   x %d..%d   y %d..%d   z %d..%d" % (len(cells), P[:, 0].min(), P[:, 0].max(), P[:, 1].min(), P[:, 1].max(), P[:, 2].min(), P[:, 2].max()))
    ref_path = opt(args, "--bench")
    if ref_path:
        ref = Image.open(ref_path).convert("RGBA")
        H = 720
        a = Image.fromarray(bench)
        a = a.resize((round(a.width * H / a.height), H), Image.NEAREST)
        b = ref.resize((round(ref.width * H / ref.height), H))
        sheet = Image.new("RGBA", (a.width + b.width + 20, H), (20, 20, 24, 255))
        sheet.alpha_composite(b, (0, 0))
        sheet.alpha_composite(a, (b.width + 20, 0))
        sheet.convert("RGB").save(os.path.join(out, "bench.jpg"), quality=88)
        if not only:
            m, r = norm(bench[..., 3] > 0), norm(np.asarray(ref)[..., 3] > 128)
            W = max(m.shape[1], r.shape[1])

            def pad(x, right):  # the beak tip is the right edge in both: align on it
                o = np.zeros((x.shape[0], W), bool)
                o[:, W - x.shape[1] :] = x
                return o

            m, r = pad(m, True), pad(r, True)
            print("IoU %.3f   missing %.1f%%   extra %.1f%%   width/height model %.2f benchmark %.2f" % ((m & r).sum() / (m | r).sum(), 100 * (r & ~m).sum() / r.sum(), 100 * (m & ~r).sum() / m.sum(), bench.shape[1] / bench.shape[0], ref.width / ref.height))
            img = np.zeros(m.shape + (3,), np.uint8) + 255
            img[m & r] = (90, 200, 90)
            img[r & ~m] = (230, 60, 60)
            img[m & ~r] = (60, 110, 240)
            Image.fromarray(img).save(os.path.join(out, "overlay.png"))
    else:
        Image.fromarray(bench).save(os.path.join(out, "bench.png"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
