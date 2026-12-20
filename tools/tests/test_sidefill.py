"""Tests for tools/voxel/hand/sidefill.py: an unverified back face takes the colour of its verified neighbours, front and verified faces stay.
Tiny synthetic grids only. Skipped where numpy or scipy is missing (./tools/test.sh runs it)."""
from __future__ import annotations

import pathlib
import sys
import types
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tools/voxel/hand"))
try:
    import numpy as np
    import sidefill as SF
except Exception:  # pragma: no cover
    np = None
    SF = None


def block(nx=12, ny=6, nz=6):
    g = types.SimpleNamespace()
    g.v = np.ones((nx, ny, nz), np.uint8)
    g.part = np.ones((nx, ny, nz), np.uint8)
    g.rgb = [(255, 0, 0), (0, 0, 255), (0, 255, 0)]
    g.face = np.zeros((6, nx, ny, nz), np.int16)
    return g


@unittest.skipIf(SF is None, "numpy or scipy missing")
class SideFillTest(unittest.TestCase):
    def test_back_takes_neighbour_colour_front_untouched(self):
        g = block()
        g.face[3][:6, -1, :] = 2  # verified back faces, left half, blue
        g.face[2][:, 0, :] = 1  # the front picture, red
        front = g.face[2].copy()
        done = SF.fill(g, {}, dirs=(3,))
        self.assertEqual(done[3], 36)
        self.assertTrue((g.face[3][:, -1, :] == 2).all())
        self.assertTrue((g.face[2] == front).all())

    def test_verified_faces_and_fine_patches_kept(self):
        g = block()
        g.face[3][:6, -1, :] = 2
        g.face[3][6:, -1, :] = 1  # a second verified colour on the right
        fine = {(3, 0, 5, 0): np.zeros((2, 2, 3), np.uint8)}
        SF.fill(g, fine, dirs=(3,))
        self.assertTrue((g.face[3][6:, -1, :] == 1).all())
        self.assertIn((3, 0, 5, 0), fine)

    def test_too_few_verified_faces_keeps_fallback(self):
        g = block(40, 6, 20)
        g.face[3][:2, -1, :10] = 2  # 20 verified against 780 unverified
        self.assertNotIn(3, SF.fill(g, {}, dirs=(3,)))
        self.assertEqual(int((g.face[3][:, -1, :] == 0).sum()), 40 * 20 - 20)

    def test_deterministic(self):
        a, b = block(), block()
        for g in (a, b):
            g.face[3][:6, -1, :] = 2
            g.face[3][6:8, -1, ::2] = 3
        SF.fill(a, {}, dirs=(3,)); SF.fill(b, {}, dirs=(3,))
        self.assertTrue((a.face == b.face).all())

    def test_enabled_switch(self):
        self.assertTrue(SF.enabled("Nobody", {"SIDEFILL": "1"}))
        self.assertFalse(SF.enabled("Drippo", {"SIDEFILL": "0"}))
        self.assertFalse(SF.enabled("NoSuchAlien", {}))


if __name__ == "__main__":
    unittest.main()
