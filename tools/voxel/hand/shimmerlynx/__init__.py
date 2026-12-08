"""Shimmerlynx: built by hullpaint.py from recipe.py (shape from the board's outlines, colour from its cells, relief by hand).
grid.npz is the built grid; rebuild with: python3 -I tools/voxel/hand/hullpaint.py Shimmerlynx"""
import os
import numpy as np
import kit

GLOW = ()
HERO_DIR = (-0.35, -1, 0.06)
PAL = {}


def build():
    return kit.load_npz(os.path.join(os.path.dirname(os.path.abspath(__file__)), "grid.npz"))
