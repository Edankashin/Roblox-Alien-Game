"""Atlas hand build (Round 7): floating-part golem placed as 2x2x2-cube blocks, measured on approved_source.png (hero, 50 px = 1 block:
figure 22 blocks wide x 15 tall; head 4 wide, torso band 9 wide, fists 6 wide x 7 tall, shoulder boulders 5.4 x 4, legs 4 wide).
python3 -I tools/voxel/hand/atlas/handbuild.py. Side and back are unseen in the reference (it shows the turnaround only small): kept
plain, same stone palette, torso 4 blocks deep, fists 5 deep. No grass pedestal (README leaves pedestals out).
Part names: body (head, torso, floaters), armR/armL (shoulder boulder + glow gap + fist; the alien's right is low x), legR/legL."""
import os, sys, json
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import kit

M = 6
NB = (24, 10, 17)
base = {"deep": "#4A3868", "prim": "#6E5598", "sec": "#8570B0", "light": "#A493B2", "moss": "#98B42E", "mossD": "#7E9A22",
        "brown": "#7A5048", "brownL": "#946A5E", "brownD": "#583A3E", "mauve": "#8E6E7C", "mauveL": "#A8848C", "mauveD": "#705462",
        "glow": "#FFC83D", "glowO": "#FF9A2A", "glowL": "#FFF1DB", "glowM": "#FFD99A", "peach": "#E8A07A", "peachL": "#F4C09A",
        "cyan": "#35D8F5", "dark": "#2B2042", "eye": "#FFB020"}
pal = {}
for k, h in base.items():
    c = np.array(kit.hexrgb(h))
    pal[k] = tuple(c); pal[k + "1"] = tuple(np.clip(c * 0.88, 0, 1)); pal[k + "2"] = tuple(np.clip(c * 1.08 + 0.015, 0, 1))
g = kit.Grid(NB[0] * 2 + 2 * M, NB[1] * 2 + 2 * M, NB[2] * 2 + 2 * M, pal)
g.line_every = 2


def cb(v):
    return int(round(v * 2)) + M


def B(x0, y0, z0, x1, y1, z1, col, tone=True):
    for i in range(cb(x0), cb(x1)):
        for j in range(cb(y0), cb(y1)):
            for k in range(cb(z0), cb(z1)):
                t = (((i - M) // 2) * 7 + ((j - M) // 2) * 3 + ((k - M) // 2) * 5) % 3 if tone else 0
                g.cubes([(i, j, k)], col + ("", "1", "2")[t])


def C(i, j, k, col):  # cube coordinates relative to the margin
    g.cubes([(i + M, j + M, k + M)], col)


def moss(x0, y0, z0, x1, y1, col="moss"):  # stepped cap: slab with a lumpy lip
    B(x0, y0, z0, x1, y1, z0 + 0.5, col); B(x0 + 0.5, y0 + 0.5, z0 + 0.5, x1 - 0.5, y1 - 0.5, z0 + 1, col)
    B(x0 - 0.5, y0 + 0.5, z0 - 0.5, x0 + 0.5, y0 + 1.5, z0, col); B(x1 - 1, y0, z0 - 0.5, x1, y0 + 1, z0, col)


# ---------------- head and torso: part body
g.begin("body")
B(9.4, 1, 11.8, 14.6, 5.5, 15.4, "prim"); B(9.4, 1, 14.4, 14.6, 5.5, 15.4, "sec")            # head block, 5.2 wide
B(10, 0.4, 12.2, 14, 1, 14, "deep")                                                           # darker inset face
B(9.2, 0.2, 14, 14.8, 1.4, 14.8, "light"); B(9.2, 0.4, 13.6, 14.8, 1.2, 14, "mauveD")         # heavy brow slab and its shadow
B(8.9, 1.5, 12.4, 9.4, 5, 14.6, "sec"); B(14.6, 1.5, 12.4, 15.1, 5, 14.6, "prim")             # cheek ledges
moss(9.9, 1.5, 15.4, 14.1, 5)
B(10.2, 0.1, 12.5, 11.8, 0.6, 13.5, "eye", False); B(12.2, 0.1, 12.5, 13.8, 0.6, 13.5, "eye", False)  # two glowing orange slit eyes
B(10.6, 0.2, 13.5, 11.4, 0.5, 13.7, "glowM", False); B(12.6, 0.2, 13.5, 13.4, 0.5, 13.7, "glowM", False)
B(11.4, 0.2, 12.4, 12.6, 0.8, 13.2, "prim")                                                  # nose bridge
B(10.8, 0.3, 11.9, 13.2, 0.8, 12.4, "light", False); B(11.4, 0.3, 12.1, 12.6, 0.5, 12.3, "dark", False)  # brick mouth
B(10.5, 1.5, 11.5, 13.5, 5.5, 12, "prim")                                                      # neck
B(7.8, 1, 9.5, 16.8, 7, 11.8, "mauve"); B(7.8, 1, 10.4, 16.8, 7, 10.8, "deep"); B(7.8, 1, 9.5, 16.8, 7, 9.9, "mauveD")                                                         # shoulder / upper chest band
B(7.8, 1, 11.8, 16.8, 7, 12.2, "mauveL")                                                       # shoulder-top lip
moss(8.2, 1.5, 12.2, 10.2, 5.5); moss(14.4, 1.5, 12.2, 16.2, 6); moss(11.2, 2, 11.7, 12.8, 5)   # moss on the shoulders
B(8.8, 1, 7.4, 15.4, 6.5, 9.5, "mauve"); B(8.8, 1, 7.4, 15.4, 6.5, 8, "brownL"); B(8.8, 1, 8.6, 15.4, 6.5, 9, "deep")                    # chest
B(10.5, 1.2, 5.8, 13.5, 6, 7.4, "brown")                                                    # pelvis block
B(11, 0.5, 6.6, 13, 1.2, 7.4, "brownD", False)
# chest core: orange surround, gold, white-hot centre
B(10, 0.5, 7.6, 14, 1, 10.4, "glowO", False); B(10.5, 0, 8, 13.5, 0.5, 10, "glow", False); B(11, -0.5, 8.4, 13, 0, 9.6, "glowL", False)
B(11.5, 0, 9.6, 12.5, 0.5, 10.4, "glowM", False)
for (x0, z0) in ((9.0, 8.2), (14.6, 8.2), (9.4, 10.2), (14.0, 10.2)):                           # glow patches and runes on the chest
    B(x0, 0.5, z0, x0 + 0.8, 1, z0 + 0.7, "glowM", False)
B(9.2, 0.5, 8.9, 10, 1, 9.6, "glowO", False); B(14, 0.5, 8.9, 14.8, 1, 9.6, "glowO", False)
B(8.9, 0.8, 11, 10.2, 1, 11.6, "glow", False); B(13.8, 0.8, 11, 15.1, 1, 11.6, "glow", False)  # orange runes on the shoulder band
# floating fragments
for (x, y, z, w, h, c, mo) in ((4.6, 2, 13.2, 2.4, 2.2, "prim", True), (17.4, 2, 13, 2.6, 2.6, "sec", True), (20.4, 2.5, 11.6, 1.6, 1.4, "peach", False),
                               (6.6, 2.5, 11.6, 1.2, 1.0, "glow", False), (16.8, 2.5, 12.2, 1.2, 1.0, "glow", False), (2.2, 2.5, 11.6, 1.4, 1.3, "prim", False), (21.2, 2.5, 13.6, 1.2, 1.2, "glow", False), (7.4, 2.5, 14.8, 1.0, 1.0, "peach", False),
                               (8.1, 2, 5.4, 1.5, 2.0, "prim", True), (14.4, 2, 5.4, 1.6, 2.2, "sec", True)):
    d = 2 if w > 1.5 else 1.4
    B(x, y, z, x + w, y + d, z + h, c); B(x + 0.3, y + 0.3, z - 0.5, x + w - 0.3, y + d - 0.3, z, "glowO" if h > 2 else "deep")
    if mo:
        moss(x + 0.2, y + 0.1, z + h, x + w - 0.2, y + d - 0.1)
# ---------------- arms: shoulder boulder, glowing gap, big rounded boulder fist hanging at hip height, held out to the side; mirrored
for nm, flip in (("armR", 1), ("armL", -1)):
    g.begin(nm)
    def X(a, b):  # mirror about x = 12
        return (a, b) if flip == 1 else (24 - b, 24 - a)
    x0, x1 = X(2.2, 7.6)
    B(x0, 0.5, 7.6, x1, 7, 10.6, "prim"); B(x0, 0.5, 9.6, x1, 7, 10.6, "sec"); B(x0, 0.5, 8.6, x1, 7, 9.1, "deep"); B(x0, 0.5, 7.6, x1, 7, 8.1, "brownD")                  # boulder, 6 deep
    B(x0 + 0.5, 1, 7.2, x1 - 0.5, 6.5, 7.6, "mauveD")
    moss(x0 + 0.3, 1, 10.6, x1 - 0.5, 6.5)
    cy = X(x0 + 0.5, x0 + 1.3) if flip == 1 else X(24 - x1 + 0.5, 24 - x1 + 1.3)
    B(cy[0], 0.2, 8.2, cy[1], 0.5, 9.0, "cyan", False)
    for (a, b) in (X(3.6, 4.6), X(5.2, 6.2)):
        B(a, 2.5, 6.6, b, 4.5, 7.2, "glowO", False)                                               # glow in the gap
    cx0, cx1 = X(0.4, 6.8)                                                                       # fist: as wide as the torso, 6 deep
    B(cx0 + 0.5, 0.5, 0.4, cx1 - 0.5, 6, 1.2, "brownD")                                           # rounded foot of the fist
    B(cx0, 0, 1.2, cx1, 6.5, 4.6, "brownD")                                                        # main mass
    B(cx0 + 0.3, 0, 4.6, cx1 - 0.3, 6.2, 5.6, "brownL"); B(cx0, 2.0, 2.4, cx1, 6.5, 2.9, "brownD")                                           # upper tier
    B(cx0 + 0.6, 0.5, 5.6, cx1 - 0.6, 5.8, 6.6, "peach"); B(cx0 + 0.9, 1, 6.6, cx1 - 0.9, 5.4, 7.0, "peachL")   # glowing cuff
    B(cx0 + 0.3, -0.3, 5.9, cx1 - 0.3, 0.5, 6.2, "glow", False); B(cx0 + 0.3, 6, 5.9, cx1 - 0.3, 6.3, 6.2, "glowO", False)
    fw = (cx1 - cx0) / 4
    for t in range(4):                                                                           # four finger columns on the front, alternate proud
        fx0 = cx0 + t * fw
        fy = -0.8 if t % 2 == 0 else -0.4
        B(fx0 + 0.3, fy, 1.4, fx0 + fw - 0.3, 0.5, 4.4, "brownL" if t % 2 == 0 else "mauve")
        B(fx0 + 0.3, fy, 3.6, fx0 + fw - 0.3, 0.5, 4.4, "mauveL")                                 # knuckle cap
        B(fx0 + 0.45, fy - 0.3, 2.4, fx0 + fw - 0.45, fy, 3.2, "glow", False)                       # glow rune on each finger
        B(fx0 + 0.1, 0.5, 1.4, fx0 + fw - 0.1, 1, 2.2, "brownD", False)
    for t in range(4):                                                                           # knuckle blocks stacked on top, two rows
        fx0 = cx0 + t * fw
        B(fx0 + 0.15, 0.3, 4.6, fx0 + fw - 0.15, 2.3, 5.4, "mauve" if t % 2 else "brownL")
        B(fx0 + 0.3, 2.7, 4.6, fx0 + fw - 0.3, 4.5, 5.2, "brownL" if t % 2 else "mauve")
        B(fx0 + 0.4, 0.3, 5.4, fx0 + fw - 0.4, 1.9, 5.7, "glowO", False)
    B(cx0 - 0.4, 0.5, 1.6, cx0 + 0.3, 5.5, 4.2, "brownL"); B(cx1 - 0.3, 0.5, 1.6, cx1 + 0.4, 5.5, 4.2, "brownL")   # side bulges
    tx0, tx1 = X(5.8, 7.8) if flip == 1 else X(0.4, 2.4)                                        # thumb, inner side, curling up
    B(tx0, 0.8, 2.6, tx1, 3.8, 5.4, "brownL"); B(tx0, 0.8, 5.4, tx1, 3.8, 6.0, "brownD")
# ---------------- legs: base slab, mid block, floating capstone
for nm, (a, b) in (("legR", (8, 11.6)), ("legL", (12.4, 16))):
    g.begin(nm)
    B(a - 0.2, 1, 0, b + 0.2, 6, 1.4, "light"); B(a - 0.2, 1, 0, b + 0.2, 1.5, 1, "prim")
    B(a + 0.3, 1.5, 1.4, b - 0.3, 5.5, 3.4, "prim"); B(a + 0.3, 1.5, 2.0, b - 0.3, 5.5, 2.4, "deep"); B(a + 0.3, 1.5, 2.4, b - 0.3, 5.5, 3.4, "sec")
    B(a + 0.6, 1, 2.2, a + 1.4, 1.5, 2.8, "glow", False)                                         # glow slot on the knee
    B(a + 0.8, 1.5, 4, b - 0.8, 5.5, 5.4, "sec"); B(a + 0.6, 1.5, 3.6, b - 0.6, 5.5, 4, "glowO", False)
    moss(a + 0.9, 1.7, 5.4, b - 0.9, 5.3)
parts = list(g.parts)
print(g.stats())
np.savez_compressed(os.path.join(HERE, "grid.npz"), v=g.v, part=g.part, names=np.array(g.names), line_every=2, rgb=np.array(g.rgb), parts=np.array(g.parts))
piv = {"armR": "top", "armL": "top", "legR": "top", "legL": "top"}
json.dump(piv, open(os.path.join(HERE, "pivots.json"), "w"))
