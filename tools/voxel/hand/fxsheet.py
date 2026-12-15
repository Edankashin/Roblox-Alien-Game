"""Front and side views of an exported cube model with the effect grid drawn over them, for placing effect pieces
(data/EffectsCube) by measurement instead of by guess.

python3 -I tools/voxel/hand/fxsheet.py <Alien> [<Alien> ...] [--out DIR] [--data] [--points FILE.json]

The grid is in the units data/Effects uses for a body point: x and z from the bounds' centre (-0.5 to 0.5; the face is toward
-z, the alien's right is +x), y from the feet (0) to the top (1). Each moving part's box is outlined and named. With --data
every point src/shared/data/EffectsCube.luau gives the alien is marked on both views (with no alien named: every alien of that
file); --points FILE.json marks points from a JSON {alien: {name: [x, y, z] or {"part": p, "spot": [x, y, z]}}} instead.
The model Moop is the species Mossbop.
Left picture: seen from the front (the alien's right is on the picture's left). Right picture: seen from the alien's right
side (its face is on the picture's left)."""
import sys, os, json, io, re
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, HERE)
from geomcheck import load_glb, parts_of  # noqa: E402

PX = 150  # pixels a stud
PAD = 46
COLOURS = [(255, 60, 60), (40, 200, 60), (60, 110, 255), (240, 170, 0), (200, 60, 220), (0, 200, 200), (140, 90, 40), (120, 120, 120)]


def atlas_of(js, binc, alien):
    path = os.path.join(ROOT, "media", "models-v3", alien, "export", alien + "_atlas.png")
    if os.path.exists(path):
        return np.asarray(Image.open(path).convert("RGB"))
    img = js["images"][0]
    v = js["bufferViews"][img["bufferView"]]
    raw = binc[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
    return np.asarray(Image.open(io.BytesIO(raw)).convert("RGB"))


def samples(parts, tex):
    """Points on every triangle, dense enough for PX, with their texture colour."""
    pts, cols = [], []
    th, tw = tex.shape[:2]
    for _name, P, _N, UV, I in parts:
        a, b, c = P[I[:, 0]], P[I[:, 1]], P[I[:, 2]]
        ua, ub, uc = UV[I[:, 0]], UV[I[:, 1]], UV[I[:, 2]]
        edge = np.maximum(np.linalg.norm(b - a, axis=1), np.linalg.norm(c - a, axis=1))
        for n in np.unique(np.clip(np.ceil(edge * PX * 1.5).astype(int), 2, 400)):
            sel = np.clip(np.ceil(edge * PX * 1.5).astype(int), 2, 400) == n
            u, v = np.meshgrid((np.arange(n) + 0.5) / n, (np.arange(n) + 0.5) / n)
            keep = (u + v) <= 1.0
            u, v = u[keep], v[keep]
            w = 1 - u - v
            p = a[sel][:, None, :] * w[None, :, None] + b[sel][:, None, :] * u[None, :, None] + c[sel][:, None, :] * v[None, :, None]
            t = ua[sel][:, None, :] * w[None, :, None] + ub[sel][:, None, :] * u[None, :, None] + uc[sel][:, None, :] * v[None, :, None]
            t = t.reshape(-1, 2)
            tx = np.clip((t[:, 0] * tw).astype(int), 0, tw - 1)
            ty = np.clip((t[:, 1] * th).astype(int), 0, th - 1)
            pts.append(p.reshape(-1, 3))
            cols.append(tex[ty, tx])
    return np.concatenate(pts), np.concatenate(cols)


def view(pts, cols, lo, size, axis):
    """axis 'front': picture x is -X (the alien's right on the left), depth -Z nearest. 'side': picture x is +Z, depth +X nearest."""
    if axis == "front":
        h = (lo[0] + size[0]) - pts[:, 0]
        depth = pts[:, 2]
        width = size[0]
    else:
        h = pts[:, 2] - lo[2]
        depth = -pts[:, 0]
        width = size[2]
    W, H = int(width * PX) + 2 * PAD, int(size[1] * PX) + 2 * PAD
    px = np.clip((h * PX).astype(int) + PAD, 0, W - 1)
    py = np.clip(H - PAD - ((pts[:, 1] - lo[1]) * PX).astype(int), 0, H - 1)
    order = np.argsort(-depth)  # far first, near last wins
    img = np.full((H, W, 3), 236, np.uint8)
    img[py[order], px[order]] = cols[order]
    return Image.fromarray(img), W, H, width


def to_px(axis, lo, size, W, H, x, y, z):
    """A point in studs to picture pixels."""
    if axis == "front":
        return PAD + ((lo[0] + size[0]) - x) * PX, H - PAD - (y - lo[1]) * PX
    return PAD + (z - lo[2]) * PX, H - PAD - (y - lo[1]) * PX


def sheet(alien, points=None):
    glb = os.path.join(ROOT, "media", "models-v3", alien, "export", alien + ".glb")
    js, binc = load_glb(glb)
    parts = parts_of(js, binc)
    tex = atlas_of(js, binc, alien)
    pts, cols = samples(parts, tex)
    lo, hi = pts.min(0), pts.max(0)
    size = hi - lo
    centre = (lo + hi) / 2
    out = []
    for axis in ("front", "side"):
        img, W, H, width = view(pts, cols, lo, size, axis)
        d = ImageDraw.Draw(img)
        for k in range(-5, 6):  # the horizontal fraction, -0.5 to 0.5
            f = k / 10
            if axis == "front":
                X, _ = to_px(axis, lo, size, W, H, centre[0] + f * size[0], 0, 0)
            else:
                X, _ = to_px(axis, lo, size, W, H, 0, 0, centre[2] + f * size[2])
            d.line([(X, PAD), (X, H - PAD)], fill=(0, 0, 0) if k == 0 else (150, 150, 150), width=1)
            d.text((X - 8, H - PAD + 4), "%.1f" % f, fill=(0, 0, 0))
        for k in range(0, 13):
            f = k / 10
            Y = H - PAD - f * size[1] * PX
            if Y < 4:
                break
            d.line([(PAD, Y), (W - PAD, Y)], fill=(150, 150, 150), width=1)
            d.text((4, Y - 5), "%.1f" % f, fill=(0, 0, 0))
        d.text((PAD, 4), ("FRONT  x: alien's right (+) is LEFT" if axis == "front" else "SIDE  z: face (-) is LEFT"), fill=(0, 0, 0))
        for i, (name, P, _N, _UV, _I) in enumerate(parts):
            if name in ("Body", "body"):
                continue
            col = COLOURS[i % len(COLOURS)]
            a, b = P.min(0), P.max(0)
            x0, y0 = to_px(axis, lo, size, W, H, a[0], a[1], a[2])
            x1, y1 = to_px(axis, lo, size, W, H, b[0], b[1], b[2])
            d.rectangle([min(x0, x1), min(y0, y1), max(x0, x1), max(y0, y1)], outline=col, width=2)
            d.text((min(x0, x1) + 2, min(y0, y1) + 2), name, fill=col)
        for j, (pname, p) in enumerate((points or {}).items()):
            if isinstance(p, dict):  # on a part: fractions of the part's box from its centre, along the model's axes
                box = [P for name, P, _N, _UV, _I in parts if name == p["part"]]
                if not box:
                    print("  %s: %s has no part %s" % (alien, pname, p["part"]))
                    continue
                a, b = box[0].min(0), box[0].max(0)
                x, y, z = ((a + b) / 2 + np.array(p["spot"]) * (b - a)).tolist()
            else:
                x = centre[0] + p[0] * size[0]
                y = lo[1] + p[1] * size[1]
                z = centre[2] + p[2] * size[2]
            X, Y = to_px(axis, lo, size, W, H, x, y, z)
            d.ellipse([X - 6, Y - 6, X + 6, Y + 6], outline=(255, 0, 255), width=3)
            d.text((X + 8, Y - 6), pname, fill=(255, 0, 255))
        out.append(img)
    W = sum(i.width for i in out)
    H = max(i.height for i in out)
    canvas = Image.new("RGB", (W, H + 16), (236, 236, 236))
    x = 0
    for i in out:
        canvas.paste(i, (x, 16))
        x += i.width
    ImageDraw.Draw(canvas).text((4, 2), "%s  size %.2f x %.2f x %.2f studs at height 3" % (alien, size[0], size[1], size[2]), fill=(0, 0, 0))
    boxes = {name: {"min": [round(float(v), 3) for v in P.min(0)], "max": [round(float(v), 3) for v in P.max(0)]} for name, P, _N, _UV, _I in parts}
    return canvas, {"lo": [round(float(v), 3) for v in lo], "size": [round(float(v), 3) for v in size], "parts": boxes}


def read_data():
    """src/shared/data/EffectsCube.luau as {species: {name: [x, y, z] or {part, spot}}} (one entry a line, as the file is written)."""
    out, cur = {}, None
    for line in open(os.path.join(ROOT, "src", "shared", "data", "EffectsCube.luau")):
        m = re.match(r"\t(\w+) = \{", line)
        if m and not line.startswith("\t\t"):
            cur = out.setdefault(m[1], {})
            continue
        m = re.match(r"\t\t(\w+) = \{ x = ([-\d.]+), y = ([-\d.]+), z = ([-\d.]+) \}", line)
        if m and cur is not None:
            cur[m[1]] = [float(m[2]), float(m[3]), float(m[4])]
        m = re.match(r'\t\t(\w+) = \{ part = "(\w+)", spot = \{ ([-\d.]+), ([-\d.]+), ([-\d.]+) \} \}', line)
        if m and cur is not None:
            cur[m[1]] = {"part": m[2], "spot": [float(m[3]), float(m[4]), float(m[5])]}
    return out


def main():
    args = sys.argv[1:]
    out_dir, points = os.path.join(ROOT, "media", "models-v3", "_fx"), {}
    if "--out" in args:
        i = args.index("--out"); out_dir = args[i + 1]; del args[i:i + 2]
    if "--points" in args:
        i = args.index("--points"); points = json.load(open(args[i + 1])); del args[i:i + 2]
    if "--data" in args:
        args.remove("--data")
        points = read_data()
        args = args or sorted(points)
    os.makedirs(out_dir, exist_ok=True)
    info = {}
    for alien in args:
        folder = "Moop" if alien == "Mossbop" else alien
        img, info[alien] = sheet(folder, points.get(alien))
        img.save(os.path.join(out_dir, alien + ".jpg"), quality=85)
        print(alien, img.size)
    json.dump(info, open(os.path.join(out_dir, "boxes.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
