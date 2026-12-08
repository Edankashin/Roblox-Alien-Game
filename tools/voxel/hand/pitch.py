"""Guess how many blocks tall a board figure is, from the spacing of its block edges.
python3 -I tools/voxel/hand/pitch.py Pebblet      prints the best block pitches in pixels and the rows they give (front figure)
It sums edge strength along rows and columns and looks for the period that repeats; check the answer with measure.py."""
import sys
import numpy as np
from PIL import Image


def guess(alien, view="front"):
    im = Image.open(f"media/models-v2/{alien}/board1/gen_{view}.png").convert("RGBA")
    a = np.asarray(im).astype(float)
    op = a[..., 3] > 128
    ys, xs = np.nonzero(op)
    a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    lum = a[..., :3].mean(-1) * (a[..., 3] > 128)
    h = lum.shape[0]
    out = []
    for sig in (np.abs(np.diff(lum, axis=0)).sum(1), np.abs(np.diff(lum, axis=1)).sum(0)):
        sig = sig - np.convolve(sig, np.ones(41) / 41, mode="same")
        ac = np.correlate(sig, sig, mode="full")[len(sig) - 1:]
        ac /= ac[0]
        out.append(ac[:60])
    ac = (out[0] + out[1][:len(out[0])]) / 2
    cands = sorted(((ac[p], p) for p in range(5, 45) if ac[p] > ac[p - 1] and ac[p] >= ac[p + 1]), reverse=True)[:4]
    return h, [(p, round(float(s), 3), round(h / p, 1)) for s, p in cands]


if __name__ == "__main__":
    h, c = guess(sys.argv[1])
    print(f"{sys.argv[1]}: figure {h} px tall; (pitch px, strength, rows): {c}")
