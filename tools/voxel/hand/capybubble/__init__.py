"""Capybubble: built by hullpaint.py from recipe.py (shape from the board's outlines, colour from its cells, relief by hand).
grid.npz is the built grid; rebuild with: python3 -I tools/voxel/hand/hullpaint.py Capybubble"""
import os
import numpy as np
import kit

GLOW = ()
HERO_DIR = (-0.35, -1, 0.06)
PAL = {}


def build():
    d = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), "grid.npz"))
    pal = {str(n): tuple(float(c) for c in rgb) for n, rgb in zip(d["names"], d["rgb"])}
    g = kit.Grid(*d["v"].shape, pal)
    g.line_every = int(d["line_every"]) if "line_every" in d else 1
    g.v[:] = d["v"]; g.part[:] = d["part"]; g.parts = [str(p) for p in d["parts"]]
    return g
