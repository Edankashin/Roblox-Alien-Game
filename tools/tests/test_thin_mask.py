"""Test for tools/voxel/hand/hullpaint.py `thin_mask`: a thin ring standing off a ball is selected, the ball is not.
Skipped where numpy, scipy or Pillow is missing (./tools/test.sh runs it)."""
from __future__ import annotations

import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools/voxel/hand"))
try:
    import numpy as np
    import hullpaint as H
except Exception:  # pragma: no cover
    np = None
    H = None


@unittest.skipIf(H is None, "numpy, scipy or Pillow not installed")
class ThinMask(unittest.TestCase):
    def setUp(self):
        n = 41
        x, y, z = np.mgrid[0:n, 0:n, 0:n] - n // 2
        r = np.sqrt(x * x + y * y + z * z)
        self.ball = r <= 10
        flat = np.sqrt(x * x + y * y)
        self.ring = (np.abs(flat - 16) <= 0.8) & (np.abs(z) <= 0)  # one cube thick, six cubes clear of the ball
        self.bridge = (np.abs(y) <= 0) & (np.abs(z) <= 0) & (x > 0) & (x < 17)  # a one-cube spoke joining ring and ball

    def test_ring_is_taken_and_ball_is_left(self):
        m = H.thin_mask(self.ball | self.ring, 2, 1.5)
        self.assertTrue(m[self.ring].all())
        self.assertFalse(m[self.ball].any())

    def test_a_spoke_does_not_drag_the_ball_in(self):
        m = H.thin_mask(self.ball | self.ring | self.bridge, 2, 1.5)
        self.assertTrue(m[self.ring].all())
        self.assertFalse(m[self.ball].any())

    def test_largest_takes_the_ring_and_leaves_a_small_spike(self):
        spike = np.zeros_like(self.ball)
        c = self.ball.shape[0] // 2
        spike[c, c, c + 11:c + 16] = True  # a one-cube antenna on top of the ball
        solid = self.ball | self.ring | spike
        both = H.thin_mask(solid, 2, 1.5)
        self.assertTrue(both[spike][2:].any())
        m = H.thin_mask(solid, 2, 1.5, True)
        self.assertTrue(m[self.ring].all())
        self.assertFalse(m[spike].any())

    def test_nothing_thin_gives_nothing(self):
        self.assertFalse(H.thin_mask(self.ball, 2, 1.5).any())

    def test_empty_grid(self):
        self.assertFalse(H.thin_mask(np.zeros((8, 8, 8), bool), 2, 1.5).any())


if __name__ == "__main__":
    unittest.main()
