"""Where the moving parts are: a picture for choosing and checking recipe PARTS boxes.
python3 -I tools/voxel/hand/partmap.py Pebblet        (after a build; reads tools/voxel/hand/<alien>/grid.npz)
Writes media/models-v3/<Alien>/partmap.jpg: the model seen from the front and from the right, each cube in its own colour
dimmed, with every moving part tinted in a strong colour and named in the key. The rulers are in the recipe's own units:
front columns / right columns across, rows down (row 0 = top), a tick every 5 cells, so a box can be read straight off.
Prints per part: cube count and its cell box (front cols, right cols, rows)."""
import sys, os
import numpy as np
from PIL import Image, ImageDraw

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.abspath(os.path.join(here, "..", "..", ".."))
M = 5  # hullpaint's margin
TINT = [(230, 40, 40), (40, 90, 230), (30, 170, 60), (240, 150, 0), (170, 40, 200), (0, 180, 190), (230, 60, 150), (120, 90, 30),
        (90, 90, 90), (200, 200, 0), (0, 110, 110), (255, 120, 90)]


def main(alien):
    d = np.load(os.path.join(here, alien.lower(), "grid.npz"), allow_pickle=True)
    v, p, rgb, parts = d["v"], d["part"], np.array(d["rgb"], float), [str(x) for x in d["parts"]]
    nx, ny, nz = v.shape
    n = nz - 2 * M  # rows
    moving = [i for i, nm in enumerate(parts) if nm not in ("_", "body", "Body")]
    S = 9
    panels = []
    for view in ("front", "right"):
        if view == "front":
            first = (v > 0).argmax(1); hit = (v > 0).any(1)
            ci = np.take_along_axis(v, first[:, None, :], 1)[:, 0, :]; pi = np.take_along_axis(p, first[:, None, :], 1)[:, 0, :]
            cols = nx
        else:  # the right view looks from +x; its column is the y index
            a, b = v[::-1], p[::-1]
            first = (a > 0).argmax(0); hit = (a > 0).any(0)
            ci = np.take_along_axis(a, first[None], 0)[0]; pi = np.take_along_axis(b, first[None], 0)[0]
            cols = ny
        # also any moving part anywhere along the ray (parts hidden behind the body still show as an outline tint)
        img = np.full((nz, cols, 3), 245.0)
        for c in range(cols):
            for z in range(nz):
                if hit[c, z]:
                    base = rgb[ci[c, z]][:3] if ci[c, z] < len(rgb) else np.array([128.0] * 3)
                    base = base * (255.0 if base.max() <= 1.0 else 1.0)
                    px = 0.45 * base + 0.55 * 235
                    if pi[c, z] in moving:
                        px = 0.25 * base + 0.75 * np.array(TINT[moving.index(pi[c, z]) % len(TINT)], float)
                    img[nz - 1 - z, c] = px
        im = Image.fromarray(img.astype(np.uint8)).resize((cols * S, nz * S), Image.NEAREST)
        pad = Image.new("RGB", (cols * S + 40, nz * S + 40), (255, 255, 255)); pad.paste(im, (40, 30))
        dr = ImageDraw.Draw(pad)
        dr.text((40, 2), view + " columns", fill=(0, 0, 0))
        for c in range(0, cols - 2 * M + 1, 5):
            x = 40 + (c + M) * S; dr.line((x, 24, x, 30), fill=(0, 0, 0)); dr.text((x - 4, 13), str(c), fill=(0, 0, 0))
            dr.line((x, 30, x, 30 + nz * S), fill=(200, 200, 200))
        for r in range(0, n + 1, 5):
            y = 30 + (nz - 1 - (M + n - 1 - r)) * S; dr.line((34, y, 40, y), fill=(0, 0, 0)); dr.text((4, y - 5), str(r), fill=(0, 0, 0))
            dr.line((40, y, 40 + cols * S, y), fill=(200, 200, 200))
        panels.append(pad)
    W = Image.new("RGB", (sum(x.width for x in panels) + 190, max(x.height for x in panels)), (255, 255, 255))
    x0 = 0
    for pn in panels:
        W.paste(pn, (x0, 0)); x0 += pn.width
    dr = ImageDraw.Draw(W)
    for k, i in enumerate(moving):
        m = p == i
        if not m.any():
            continue
        xs, ys, zs = np.nonzero(m & (v > 0))
        box = ((xs.min() - M, xs.max() - M), (ys.min() - M, ys.max() - M), (M + n - 1 - zs.max(), M + n - 1 - zs.min()))
        dr.rectangle((x0 + 8, 30 + k * 22, x0 + 22, 44 + k * 22), fill=TINT[k % len(TINT)]); dr.text((x0 + 28, 32 + k * 22), parts[i], fill=(0, 0, 0))
        print(f"{parts[i]:12s} cubes {len(xs):5d}  front {box[0]}  right {box[1]}  rows {box[2]}")
    if not moving:
        print("no moving parts")
    out = os.path.join(root, "media", "models-v3", alien, "partmap.jpg"); W.save(out, quality=88); print(out)


if __name__ == "__main__":
    for a in sys.argv[1:]:
        main(a)
