"""Zapfinch wings (round 5): raster the component image onto the cell grid (plate in x/y, depth in z), colours snapped to the palette."""
import sys, collections
sys.path.insert(0, "/home/user/Roblox-Alien-Game/tools/voxel")
import numpy as np
from PIL import Image
from vox import Part
W_ = "/tmp/claude-0/work/Zapfinch"
PAL = {"18BFE0": "cyan", "08ACD1": "cyan_mid", "107B93": "cyan_dark", "F3D91F": "yellow", "EFBB17": "gold", "F4F7FA": "white", "D3DCE3": "white_shade"}
pc = np.array([[int(h[i:i+2], 16) for i in (0, 2, 4)] for h in PAL], float)
KEYS = list(PAL)
S = 32            # image px per cell
img = np.array(Image.open(W_ + "/comp/wingL.png").convert("RGB")).astype(float)
msk = np.array(Image.open(W_ + "/comp/wingL_mask.png").convert("L")) > 128
# drop the callout dot / leader line and label: only keep the wing blob
from scipy import ndimage
lab, n = ndimage.label(msk); sizes = ndimage.sum(msk, lab, range(1, n + 1)); msk = lab == (1 + int(np.argmax(sizes)))
msk = ndimage.binary_closing(msk, iterations=6)
H, Wd = msk.shape
def snap(px):
    if px.sum() < 200: return "107B93"          # dark window / dot
    return KEYS[int(np.argmin(((pc - px) ** 2).sum(1)))]
RX, RY = 540 / S, 215 / S     # ring centre in cells (image)
cells = {}
for j in range(H // S + 1):
    for i in range(Wd // S + 1):
        sub = msk[j*S:(j+1)*S, i*S:(i+1)*S]
        if sub.size == 0 or sub.mean() < 0.5: continue
        px = img[j*S:(j+1)*S, i*S:(i+1)*S][sub]
        cols = collections.Counter(snap(p) for p in px[::3])
        cells[(i, j)] = cols.most_common(1)[0][0]
def xy(i, j): return int(round(-7.5 + (i - RX))), int(round(26 - (j - RY)))
p = Part("wingL", mover=True, pivot=(-7, 24, 4))
for (i, j), c in cells.items():
    x, y = xy(i, j)
    nb = sum((i + a, j + b) in cells for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
    white = c in ("F4F7FA", "D3DCE3")
    z0, z1 = (3, 8) if white else ((4, 7) if nb == 4 else (5, 6))
    for z in range(z0, z1 + 1): p.set(x, y, z, c)
# medallion: white octagon ring 6x6, cyan band, yellow 2x2 centre, both faces
for dx in range(6):
    for dy in range(6):
        x, y = -10 + dx, 23 + dy
        ex = min(dx, 5 - dx); ey = min(dy, 5 - dy)
        if ex + ey < 1: 
            for z in range(3, 9): p.clear(x, y, z)
            continue
        c = "F4F7FA" if min(ex, ey) == 0 else ("18BFE0" if min(ex, ey) == 1 else "F3D91F")
        if min(ex, ey) == 0 and (dx + dy) % 2: c = "F4F7FA"
        for z in range(3, 9): p.set(x, y, z, c)
p.save(W_ + "/parts/wingL.json")
r = Part.load(W_ + "/parts/wingL.json"); r.name = "wingR"; r.mover = True; r.pivot = (7, 24, 4)
l = Part.load(W_ + "/parts/wingL.json"); r.cells = {}
for (x, y, z), c in l.cells.items(): r.cells[(-1 - x, y, z)] = c
r.save(W_ + "/parts/wingR.json")
