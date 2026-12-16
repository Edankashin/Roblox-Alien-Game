"""Does every exported cube model look solid from every side? True 90 degree views of the shipped GLBs, and a number per view.

python3 -I tools/voxel/hand/roundcheck.py [--only A,B] [--out DIR] [--root DIR]

Per alien, as a share of its height: how wide it is seen from the front and from the side (`side / front`), and the relief of the
side view: the spread (10th to 90th percentile) of how far the visible side surface lies behind its nearest point, over the half
width. A cardboard cut-out has a thin side view (THIN) or a side that is one flat plane (FLAT). Sheets: front, front quarter,
side, back, with plain top-lit shading so steps show."""
import sys, os, pathlib
import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from geomcheck import load_glb, parts_of  # noqa: E402

ROOT = pathlib.Path(HERE).parents[2] / "media" / "models-v3"
PX = 56          # pixels a stud
BOX = 250        # a picture's side
THIN = 0.62      # side width over front width below this reads as a cut-out
FLAT = 0.16      # side relief below this reads as a painted board
VIEWS = (("front", 0), ("quarter", 45), ("side", 90), ("back", 180))


def flag(name, fallback=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else fallback


def samples(parts, tex):
    P, C, N = [], [], []
    th, tw = tex.shape[:2]
    for _n, p, nn, uv, I in parts:
        a, b, c = p[I[:, 0]], p[I[:, 1]], p[I[:, 2]]
        ta, tb, tc = uv[I[:, 0]], uv[I[:, 1]], uv[I[:, 2]]
        nor = nn[I[:, 0]]
        edge = np.maximum(np.linalg.norm(b - a, axis=1), np.linalg.norm(c - a, axis=1))
        ks = np.clip(np.ceil(edge * PX * 1.6).astype(int), 2, 320)
        for k in np.unique(ks):
            s = ks == k
            u, v = np.meshgrid((np.arange(k) + .5) / k, (np.arange(k) + .5) / k)
            m = u + v <= 1
            u, v = u[m], v[m]
            w = 1 - u - v
            mix = lambda A, B, D: (A[s][:, None] * w[None, :, None] + B[s][:, None] * u[None, :, None] + D[s][:, None] * v[None, :, None])
            q, t = mix(a, b, c).reshape(-1, 3), mix(ta, tb, tc).reshape(-1, 2)
            P.append(q)
            C.append(tex[np.clip((t[:, 1] * th).astype(int), 0, th - 1), np.clip((t[:, 0] * tw).astype(int), 0, tw - 1)][:, :3])
            N.append(np.repeat(nor[s], len(u), 0))
    return np.concatenate(P), np.concatenate(C), np.concatenate(N)


def view(P, C, N, deg):
    """The model turned so `deg` 0 faces the camera (its face is toward -Z); orthographic. Returns the picture and the depth map."""
    r = np.radians(deg)
    right = np.array([-np.cos(r), 0, -np.sin(r)])
    ahead = np.array([np.sin(r), 0, -np.cos(r)])   # toward the camera
    h, d = P @ right, P @ ahead
    x = np.clip((h * PX + BOX / 2).astype(int), 0, BOX - 1)
    y = np.clip((BOX - 24 - P[:, 1] * PX).astype(int), 0, BOX - 1)
    shade = 0.62 + 0.26 * np.clip(N[:, 1], 0, 1) + 0.28 * np.clip(N @ (ahead * .8 + right * .6), 0, 1)
    col = np.clip(C * shade[:, None], 0, 255).astype(np.uint8)
    o = np.argsort(d)
    img = np.full((BOX, BOX, 3), 205, np.uint8)
    depth = np.full((BOX, BOX), np.nan)
    img[y[o], x[o]] = col[o]
    depth[y[o], x[o]] = d[o]
    return img, depth


def measure(P, side):
    w = [np.ptp(P[:, 0]), np.ptp(P[:, 2])]
    d = side[~np.isnan(side)]
    relief = (np.percentile(d, 90) - np.percentile(d, 10)) / max(w[0] / 2, 1e-6)
    return w[1] / w[0], relief


def main():
    root = pathlib.Path(flag("--root", str(ROOT)))
    out = pathlib.Path(flag("--out", "."))
    only = flag("--only")
    names = [d.name for d in sorted(root.iterdir()) if (d / "export" / (d.name + ".glb")).is_file() and (not only or d.name in only.split(","))]
    tiles, rows = [], []
    for n in names:
        js, b = load_glb(str(root / n / "export" / (n + ".glb")))
        P, C, N = samples(parts_of(js, b), np.asarray(Image.open(root / n / "export" / (n + "_atlas.png")).convert("RGB")))
        P = P - np.array([(P[:, 0].min() + P[:, 0].max()) / 2, P[:, 1].min(), (P[:, 2].min() + P[:, 2].max()) / 2])
        pics = [view(P, C, N, a) for _v, a in VIEWS]
        ratio, relief = measure(P, pics[2][1])
        word = " ".join(w for w, on in (("THIN", ratio < THIN), ("FLAT", relief < FLAT)) if on)
        rows.append((n, ratio, relief, word))
        im = Image.fromarray(np.concatenate([p[0] for p in pics], 1))
        ImageDraw.Draw(im).text((4, 2), "%s  side/front %.2f  relief %.2f  %s" % (n, ratio, relief, word), fill=(200, 0, 0) if word else (0, 0, 0))
        tiles.append(im)
    for r in sorted(rows, key=lambda r: (r[3] == "", r[0])):
        print("%-12s side/front %.2f  relief %.2f  %s" % r)
    print("%d models, %d flagged" % (len(rows), sum(1 for r in rows if r[3])))
    per = 12
    for k in range(0, len(tiles), per):
        part = tiles[k:k + per]
        s = Image.new("RGB", (BOX * 8, BOX * ((len(part) + 1) // 2)), "white")
        for i, t in enumerate(part):
            s.paste(t, ((i % 2) * BOX * 4, (i // 2) * BOX))
        s.save(out / ("round_%d.jpg" % (k // per)), quality=86)


if __name__ == "__main__":
    main()
