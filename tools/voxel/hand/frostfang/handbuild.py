"""Frostfang hand build (Round 7): every part placed as 2x2x2-cube blocks from measurements on the Tundra board's orthographic
views (side right: 25.6 blocks long incl. tail, 20 tall; front: crown 15 wide, head 9 wide, body 11 wide). Writes grid.npz and pivots.json.
python3 -I tools/voxel/hand/frostfang/handbuild.py   (unit B = block = 2 cubes; x viewer's right, y back, z up; alien's right = low x)
Seen in reference: front, both sides, back, top. Underside only in the bottom view (flat); left/right sides mirror each other."""
import os, sys, json
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import kit

M = 6  # empty cubes of margin
NB = (17, 29, 21)
base = {"white": "#F6F9FF", "fluff": "#DCE4F8", "purple": "#B49CE4", "deep": "#8E78C8", "lilac": "#D2C4F2", "blue": "#4B8FE6",
        "ice": "#9CCBFF", "cyan": "#6BEFFF", "aqua": "#43F4FF", "violet": "#C48CFF", "cream": "#E8BC58", "creamL": "#FFE9A8",
        "dark": "#2A2036", "pink": "#FF9EC0", "brown": "#6A4A52", "emb": "#BDF3FF", "ear": "#9A78C8", "glint": "#FFFFFF", "peach": "#F7C6BE"}
pal = {}
for k, h in base.items():
    c = np.array(kit.hexrgb(h))
    pal[k] = tuple(c); pal[k + "1"] = tuple(np.clip(c * 0.9, 0, 1)); pal[k + "2"] = tuple(np.clip(c * 1.06 + 0.02, 0, 1))
g = kit.Grid(NB[0] * 2 + 2 * M, NB[1] * 2 + 2 * M, NB[2] * 2 + 2 * M, pal)
g.line_every = 2


def cb(v):  # block coordinate -> cube index
    return int(round(v * 2)) + M


def B(x0, y0, z0, x1, y1, z1, col, tone=True):
    """box in block units (halves allowed); tone: alternate shade per block so blocks read"""
    xs = range(cb(x0), cb(x1)); ys = range(cb(y0), cb(y1)); zs = range(cb(z0), cb(z1))
    for i in xs:
        for j in ys:
            for k in zs:
                bx, by, bz = (i - M) // 2, (j - M) // 2, (k - M) // 2
                t = (bx + by + bz) % 2 if tone else 0
                g.cubes([(i, j, k)], col + ("" if t == 0 else "1"))   # one shade per block, a checker of whole blocks (no single-cube speckle)


def C(x, y, z, col):  # one cube, cube units relative to M
    g.cubes([(x + M, y + M, z + M)], col)


def shard(p0, p1, w0, w1, c0, c1, th=None):
    """crystal: square cross-section stepping from p0 to p1 (block coords of centre), width w0 -> w1 blocks (x), th depth (y) default = w"""
    n = 14
    for s in range(n + 1):
        t = s / n
        x, y, z = [p0[i] + (p1[i] - p0[i]) * t for i in range(3)]
        w = w0 + (w1 - w0) * t
        d = w if th is None else th * (1 - 0.6 * t)
        col = c0 if t < 0.55 else c1
        for i in range(cb(x - w / 2), max(cb(x - w / 2) + 1, cb(x + w / 2))):
            for j in range(cb(y - d / 2), max(cb(y - d / 2) + 1, cb(y + d / 2))):
                for k in range(cb(z) - 1, cb(z) + 1):
                    if g.v[i, j, k] == 0:
                        fx = (i - cb(x)) / max(1, cb(x + w / 2) - cb(x))   # facet: lit left, base middle, shaded right
                        g.cubes([(i, j, k)], col + ("2" if fx < -0.34 else ("1" if fx > 0.34 else "")))


# ---- body
g.begin("body")
B(3, 7, 4, 14, 21, 10, "purple")                       # torso
B(3.5, 6, 4.5, 13.5, 8, 9.5, "lilac")                   # chest ruff base behind head
B(3, 14.5, 4, 14, 21, 7, "deep")                        # hips, darker lower rear
B(3, 7, 4, 14, 21, 5, "ice")                            # belly strip
B(3, 12, 4, 14, 14.5, 5, "blue")
B(4, 21, 5, 13, 22, 9, "deep")                          # rump
# side emblem plate (both sides), half a block proud
for xs_ in (cb(3) - 1, cb(14)):
    for j in range(cb(12), cb(15)):
        for k in range(cb(6), cb(9)):
            g.cubes([(xs_, j, k)], "emb" if (j + k) % 2 else "emb2")
for xs_ in (cb(3) - 1, cb(14)):
    for (j, k) in ((cb(13), cb(7)), (cb(13) + 1, cb(7) + 1), (cb(13) - 1, cb(7)), (cb(13) + 2, cb(8)), (cb(13), cb(8) + 1)):
        g.cubes([(xs_, j, k)], "aqua")
# fluffy lilac/white fur patches on shoulders (the board's chunky cream-lilac flank)
B(3, 8, 7, 14, 11, 10, "lilac"); B(3, 8, 8, 14, 10, 10.5, "fluff")
# ---- head
g.begin("head")
B(4, 1, 5.5, 13, 8, 11.5, "fluff")                       # skull, face in cool lilac-white so the snout reads lighter
B(4, 3, 11.5, 13, 8, 12.5, "fluff")                       # brow ruff
B(5, -1, 5.5, 12, 2, 9, "white"); B(5.5, -1.5, 6, 11.5, -1, 8.5, "white")   # lighter snout block forward of the face
B(5, -1, 5.5, 12, 0.5, 6.5, "fluff"); B(7, -0.5, 5.5, 10, 0.5, 6, "dark", False)   # upper lip shadow / mouth line
B(3, 1.5, 5.5, 4, 5.5, 9.5, "white"); B(13, 1.5, 5.5, 14, 5.5, 9.5, "white")     # cheek fluff, side tufts
B(2.5, 2.5, 5, 4, 5, 7.5, "ice"); B(13, 2.5, 5, 14.5, 5, 7.5, "ice")
B(3, 3, 4.5, 14, 7, 5.5, "fluff")                          # chin ruff behind the fangs
for x0 in (4, 11.5):
    B(x0, 1, 12.5, x0 + 2, 3, 14, "ear"); B(x0, 5, 12.5, x0 + 2, 7, 14, "ear"); B(x0 + 0.5, 5, 14, x0 + 1.5, 6.5, 15, "ear"); B(x0 + 0.5, 4.5, 12.5, x0 + 1.5, 5, 14, "pink")
# nose: darker, wide
B(7, -2, 8.3, 10, 0, 9.7, "brown"); B(7.5, -2.3, 8.7, 9.5, -2, 9.4, "dark")
# sabre fangs: thick at the root, tapering to a forward-curving point, well below the jaw (about a third of the head height or more)
B(6.5, -0.5, 4.8, 10.5, 2.5, 6.2, "dark", False)           # dark mouth gap between the fangs so they stand out
for x0 in (4.8, 10.2):
    B(x0, -0.5, 5.2, x0 + 2, 2, 6.8, "cream"); B(x0, -0.5, 3.6, x0 + 2, 1.5, 5.2, "cream"); B(x0 + 0.25, -1, 2.2, x0 + 1.75, 1, 3.6, "creamL")
    B(x0 + 0.5, -1.5, 1.2, x0 + 1.5, 0.5, 2.2, "creamL", False); B(x0 + 0.75, -2, 0.6, x0 + 1.25, 0, 1.2, "white", False)
# angry brow bars over the eyes, then eyes
for (x0, up) in ((5.5, 1), (10, -1)):
    B(x0, 0.5, 10.5, x0 + 2.5, 1.5, 11, "dark", False)
    B(x0 + (0 if up == 1 else 1.0), 0.5, 11, x0 + 1.5 + (0 if up == 1 else 1.0), 1.5, 11.5, "dark", False)
    B(x0 + 0.25, 0.5, 9.5, x0 + 2.25, 1, 10.5, "glint", False); B(x0 + (0.75 if up == 1 else 1.0), 0.3, 9.5, x0 + (1.75 if up == 1 else 2.0), 1, 10.5, "dark", False)
    B(x0 - 0.25, 0.5, 8.3, x0 + 1.5, 1, 9, "peach", False)
# ---- crystal mane: pieces from the face crown back along the spine
g.begin("body")
cols = [("cyan", "creamL"), ("aqua", "emb"), ("violet", "lilac"), ("blue", "cyan"), ("ice", "white")]
cols = [("blue", "cyan"), ("cyan", "emb"), ("violet", "lilac"), ("aqua", "emb"), ("ice", "white")]
rows = [(8, 20.2, "violet", "lilac"), (10.5, 19.5, "cyan", "emb"), (13, 18, "aqua", "emb"), (15.5, 16.2, "violet", "lilac"), (18, 14.2, "blue", "cyan"), (20, 12.2, "cyan", "emb")]
for n, (y, top, c0, c1) in enumerate(rows):
    shard((8.5, y, 10.5), (8.5, y + 3, top), 3.4, 0.8, c0, c1, 3.0)             # centre crystal, leaning back
    for sd, sx in ((-1, 5.4), (1, 11.6)):
        shard((sx, y + 0.5, 10), (sx + sd * 2.2, y + 3, top - 4), 2.8, 0.8, "blue" if n % 2 else "violet", "cyan" if n % 2 else "lilac", 2.6)
        if n == 0 or n == 1:
            shard((sx + sd * 1.5, y + 1, 8.6), (sx + sd * 4.6, y + 2.5, top - 8.5), 2.4, 0.8, "blue", "ice", 2.2)  # outward flare (front view's side crystals)
# crown over the head, between the ears
shard((8.5, 5, 12), (8.5, 7, 20.8), 2.8, 0.8, "violet", "lilac", 2.4)
shard((6.5, 5.5, 12), (5.5, 7, 18), 2.2, 0.8, "cyan", "emb", 2.2); shard((10.5, 5.5, 12), (11.5, 7, 18), 2.2, 0.8, "cyan", "emb", 2.2)
for sd, sx in ((-1, 3.2), (1, 13.8)):
    shard((sx, 5, 9), (sx + sd * 2.4, 6, 12.5), 2.2, 0.8, "cyan", "emb", 2.4); shard((sx, 4.5, 7), (sx + sd * 2.2, 5.2, 8.2), 2.0, 0.8, "blue", "ice", 2.2)
# ---- legs, four separate parts: blue foot with toe blocks, lilac/purple upper
legs = {"legFR": (3, 4), "legFL": (11, 4), "legBR": (3, 14), "legBL": (11, 14)}
for nm, (x0, y0) in legs.items():
    g.begin(nm)
    B(x0, y0 + 1, 2, x0 + 3, y0 + 4, 4, "purple"); B(x0, y0 + 1, 3, x0 + 3, y0 + 4, 4, "lilac")
    B(x0 - 0.5, y0, 0, x0 + 3.5, y0 + 4.5, 2, "blue"); B(x0 - 0.5, y0, 1.5, x0 + 3.5, y0 + 4.5, 2, "ice")
    for tx in (x0 - 0.5, x0 + 0.75, x0 + 2.0):  # toe blocks
        B(tx, y0 - 0.5, 0, tx + 1.5, y0, 1.5, "cyan")
    B(x0, y0 + 4, 0, x0 + 3, y0 + 4.5, 2, "blue")
# ---- tail: three segments sinking then a crystal tip, separate part
g.begin("tailR")
B(6, 21, 5, 11, 23, 8, "deep"); B(6.5, 23, 4, 10.5, 25, 7, "blue"); B(7, 25, 3.5, 10, 27, 6, "ice"); B(7.5, 26, 3, 9.5, 27.5, 5, "blue")
B(6.5, 22, 7, 10.5, 23, 8, "violet")
shard((8.5, 25.5, 5.5), (8.5, 26.5, 9), 2.4, 0.8, "cyan", "emb", 2)
# ---- done
parts = list(g.parts)
print(g.stats())
np.savez_compressed(os.path.join(HERE, "grid.npz"), v=g.v, part=g.part, names=np.array(g.names), line_every=2, rgb=np.array(g.rgb), parts=np.array(g.parts))
piv = {n: "top" for n in ("legFR", "legFL", "legBR", "legBL")}; piv["tailR"] = "centre"; piv["head"] = "centre"
json.dump(piv, open(os.path.join(HERE, "pivots.json"), "w"))
