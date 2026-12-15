"""Front view of an exported cube model with a fine grid, for measuring eye boxes (data/BlinkCube), and the writer of that table.

python3 -I tools/voxel/hand/eyesheet.py <Alien> [...] [--out DIR]          the front view, grid every 0.05 (x from the bounds' centre,
                                                                         alien's right + is on the LEFT; y from the feet 0 to the top 1)
python3 -I tools/voxel/hand/eyesheet.py --eyes tools/voxel/hand/eyes.json [--out DIR] [--write]
    eyes.json: {alien: [[x0, y0, x1, y1] or [x0, y0, x1, y1, [r, g, b]], ...]} one box an eye in the sheet's units (a colour
    given by hand replaces the measured one). For each box this finds the part whose surface is
    nearest the viewer there, the lid's place on that part (fractions of the part's box from its centre, model axes), its depth (the
    front-most surface inside the box) and its colour (the median colour of the ring of pixels round the box). It draws the lids on the
    front view (<Alien>_lids.jpg) and with --write writes src/shared/data/BlinkCube.luau. The model Moop is the species Mossbop."""
import sys, os, json
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
import fxsheet  # noqa: E402
from geomcheck import load_glb, parts_of  # noqa: E402

fxsheet.PX = 260
PX, PAD = fxsheet.PX, fxsheet.PAD
SPECIES = {"Moop": "Mossbop"}


def load(alien):
    glb = os.path.join(ROOT, "media", "models-v3", alien, "export", alien + ".glb")
    js, binc = load_glb(glb)
    parts = parts_of(js, binc)
    tex = fxsheet.atlas_of(js, binc, alien)
    per = []
    for part in parts:
        p, c = fxsheet.samples([part], tex)
        per.append((part[0], p, c))
    pts = np.concatenate([p for _n, p, _c in per])
    cols = np.concatenate([c for _n, _p, c in per])
    owner = np.concatenate([np.full(len(p), i) for i, (_n, p, _c) in enumerate(per)])
    return parts, pts, cols, owner


def front(pts, cols, owner, lo, size):
    """The front picture plus, for each pixel, the depth (z of the nearest sample) and the part it belongs to."""
    W, H = int(size[0] * PX) + 2 * PAD, int(size[1] * PX) + 2 * PAD
    px = np.clip((((lo[0] + size[0]) - pts[:, 0]) * PX).astype(int) + PAD, 0, W - 1)
    py = np.clip(H - PAD - ((pts[:, 1] - lo[1]) * PX).astype(int), 0, H - 1)
    order = np.argsort(-pts[:, 2])
    img = np.full((H, W, 3), 236, np.uint8)
    depth = np.full((H, W), np.nan)
    who = np.full((H, W), -1)
    img[py[order], px[order]] = cols[order]
    depth[py[order], px[order]] = pts[order, 2]
    who[py[order], px[order]] = owner[order]
    return img, depth, who, W, H


def grid(img, lo, size, W, H):
    im = Image.fromarray(img)
    d = ImageDraw.Draw(im)
    cx = lo[0] + size[0] / 2
    for k in range(-10, 11):
        f = k / 20
        X = PAD + ((lo[0] + size[0]) - (cx + f * size[0])) * PX
        d.line([(X, PAD), (X, H - PAD)], fill=(0, 0, 0) if k == 0 else ((90, 90, 90) if k % 2 == 0 else (170, 170, 170)), width=1)
        if k % 2 == 0:
            d.text((X - 8, H - PAD + 4), "%.1f" % f, fill=(0, 0, 0))
    for k in range(0, 21):
        f = k / 20
        Y = H - PAD - f * size[1] * PX
        d.line([(PAD, Y), (W - PAD, Y)], fill=(90, 90, 90) if k % 2 == 0 else (170, 170, 170), width=1)
        d.text((4, Y - 5), "%.2f" % f, fill=(0, 0, 0))
    return im


def box_px(b, lo, size, W, H):
    cx = lo[0] + size[0] / 2
    xa = PAD + ((lo[0] + size[0]) - (cx + b[0] * size[0])) * PX
    xb = PAD + ((lo[0] + size[0]) - (cx + b[2] * size[0])) * PX
    ya = H - PAD - b[1] * size[1] * PX
    yb = H - PAD - b[3] * size[1] * PX
    return int(min(xa, xb)), int(min(ya, yb)), int(max(xa, xb)), int(max(ya, yb))


def skin(pixels):
    """The commonest colour of the ring: the pixels fall in bins of 32 a channel, the fullest bin wins and its mean is the colour. A
    median mixed the skin with the eye's rim, its shine and its shadow and gave a colour that is none of them."""
    bins = (pixels // 32).astype(int)
    keys = bins[:, 0] * 64 + bins[:, 1] * 8 + bins[:, 2]
    best = np.bincount(keys).argmax()
    return pixels[keys == best].mean(axis=0)


GROW = 0.08  # each box grows by this share of its own size on every side, so no sliver of the eye shows past the lid


def grown(b):
    x0, x1 = sorted((b[0], b[2]))
    y0, y1 = sorted((b[1], b[3]))
    gx, gy = (x1 - x0) * GROW, (y1 - y0) * GROW
    return [x0 - gx, y0 - gy, x1 + gx, y1 + gy] + list(b[4:])


def eyes_of(alien, boxes):
    boxes = [grown(b) for b in boxes]
    parts, pts, cols, owner = load(alien)
    lo, hi = pts.min(0), pts.max(0)
    size = hi - lo
    img, depth, who, W, H = front(pts, cols, owner, lo, size)
    rows = []
    for b in boxes:
        x0, y0, x1, y1 = box_px(b, lo, size, W, H)
        inside = who[y0:y1 + 1, x0:x1 + 1]
        ids = inside[inside >= 0]
        if len(ids) == 0:
            raise SystemExit("%s: the box %s is off the model" % (alien, b))
        part = int(np.bincount(ids).argmax())
        zs = depth[y0:y1 + 1, x0:x1 + 1][inside == part]
        zfront = float(np.nanpercentile(zs, 10))  # the face is toward -z; the 10th percentile, so one stray near sample does not float the lid
        m = 12  # the ring round the box, 12 px wide (5 px sat on the eye's rim on many models, round 8 in Studio)
        ring = np.zeros((H, W), bool)
        ring[max(0, y0 - m):y1 + m + 1, max(0, x0 - m):x1 + m + 1] = True
        ring[y0:y1 + 1, x0:x1 + 1] = False
        ring &= who == part
        colour = skin(img[ring]) if ring.any() else np.array([40, 40, 40])
        if len(b) > 4:  # a colour given by hand, where the ring falls on an eye's frame or glow
            colour = np.array(b[4])
        name, P = parts[part][0], parts[part][1]
        a, bb = P.min(0), P.max(0)
        cx = lo[0] + size[0] / 2
        ex = cx + (b[0] + b[2]) / 2 * size[0]
        ey = lo[1] + (b[1] + b[3]) / 2 * size[1]
        psize = bb - a
        pc = (a + bb) / 2
        rows.append({
            "part": name,
            "spot": [round(float((ex - pc[0]) / psize[0]), 4), round(float((ey - pc[1]) / psize[1]), 4), round(float((zfront - pc[2]) / psize[2]), 4)],
            "size": [round(float(abs(b[2] - b[0]) * size[0] / psize[0]), 4), round(float(abs(b[3] - b[1]) * size[1] / psize[1]), 4)],
            "color": [int(v) for v in colour],
        })
        img[y0:y1 + 1, x0:x1 + 1] = colour
    return rows, Image.fromarray(img)


def luau(table):
    out = ["--!strict",
           "-- GENERATED by tools/voxel/hand/eyesheet.py from tools/voxel/hand/eyes.json (eye boxes measured on each export's front view); do not",
           "-- hand edit: change eyes.json and run `python3 -I tools/voxel/hand/eyesheet.py --eyes tools/voxel/hand/eyes.json --write`.",
           "-- The lids of the cube models (Flags.CubeModels): a cube model has no face plate, so its blink is a thin lid in the colour of the",
           "-- skin round each eye, shown over the eye while the blink is shut (client World.RigAnimator). Each lid: the part it rides, its",
           "-- centre as fractions of that part's box from the box's centre along the MODEL's axes (x the alien's right, y up, z back; the",
           "-- face is toward -z; an imported part stands turned half a turn, data/EffectsCube.PartYawDegrees), its width and height as",
           "-- fractions of the part's box, and its colour (hex, as data/Effects). Every, Length: the blink's clock in seconds; Half: how far a lid is shut over the",
           "-- first and last third of a blink; Proud: how far the lid stands off the surface and Thick its thickness, in studs.",
           "local Types = require(script.Parent.Parent.types.Types)",
           "",
           "local lids: { [string]: { Types.CubeLid } } = {"]
    for alien in sorted(table, key=lambda a: SPECIES.get(a, a)):
        out.append("\t%s = {" % SPECIES.get(alien, alien))
        for r in table[alien]:
            out.append('\t\t{ part = "%s", spot = { %s }, size = { %s }, color = "%02X%02X%02X" },' % (
                r["part"], ", ".join("%g" % v for v in r["spot"]), ", ".join("%g" % v for v in r["size"]), *r["color"]))
        out.append("\t},")
    out += ["}", "", "return { Lids = lids, Every = 4.2, Length = 0.18, Half = 0.5, Proud = 0.02, Thick = 0.04 }", ""]
    return "\n".join(out)


def main():
    args = sys.argv[1:]
    out = os.path.join(ROOT, "media", "models-v3", "_eyes")
    if "--out" in args:
        i = args.index("--out")
        out = args[i + 1]
        del args[i:i + 2]
    write = "--write" in args
    args = [a for a in args if a != "--write"]
    os.makedirs(out, exist_ok=True)
    if "--eyes" in args:
        table = json.load(open(args[args.index("--eyes") + 1]))
        done = {}
        for alien, boxes in table.items():
            done[alien], im = eyes_of(alien, boxes)
            im.save(os.path.join(out, alien + "_lids.jpg"), quality=85)
            print(alien, json.dumps(done[alien]))
        if write:
            open(os.path.join(ROOT, "src", "shared", "data", "BlinkCube.luau"), "w").write(luau(done))
            print("wrote src/shared/data/BlinkCube.luau (%d species)" % len(done))
        return
    for alien in args:
        _parts, pts, cols, owner = load(alien)
        lo, hi = pts.min(0), pts.max(0)
        img, _d, _w, W, H = front(pts, cols, owner, lo, hi - lo)
        grid(img, lo, hi - lo, W, H).save(os.path.join(out, alien + "_front.jpg"), quality=88)
        print(alien, W, H)


if __name__ == "__main__":
    main()
