"""Tests for tools/voxel/hand/export.py `adopt_islands`: which loose pieces travel with a moving part and which stay with the body.
Small synthetic grids only. Skipped where numpy, scipy or Pillow is missing (./tools/test.sh runs it).
"""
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
    import scipy.ndimage  # noqa: F401
    import export as E
except Exception:  # pragma: no cover
    np = None
    E = None

BODY, ARM = 1, 2


def grid(parts=("_", "body", "arm")):
    """A 30 x 12 x 12 grid: a body block at x 0..9 and an arm block at x 14..19, joined by a body bridge at x 10..13 so the arm
    hangs on the body the way a recipe's part does."""
    v = np.zeros((30, 12, 12), np.uint8)
    part = np.zeros_like(v)
    v[0:10, 2:10, 2:10] = 1
    part[0:10, 2:10, 2:10] = BODY
    v[10:14, 5:7, 5:7] = 1
    part[10:14, 5:7, 5:7] = BODY
    v[14:20, 3:9, 3:9] = 1
    part[14:20, 3:9, 3:9] = ARM
    return types.SimpleNamespace(v=v, part=part, parts=list(parts), n=v.shape)


def put(g, box, label):
    (x0, x1), (y0, y1), (z0, z1) = box
    g.v[x0:x1, y0:y1, z0:z1] = 1
    g.part[x0:x1, y0:y1, z0:z1] = label


@unittest.skipIf(E is None, "numpy, scipy or Pillow not installed")
class AdoptIslands(unittest.TestCase):
    def labels(self, g, box):
        (x0, x1), (y0, y1), (z0, z1) = box
        return set(int(x) for x in np.unique(g.part[x0:x1, y0:y1, z0:z1]))

    def test_body_island_touching_a_mover_joins_it(self):
        g = grid()
        box = ((20, 22), (5, 7), (5, 7))  # body-labelled cubes on the far face of the arm
        put(g, box, BODY)
        E.adopt_islands(g)
        self.assertEqual(self.labels(g, box), {ARM})

    def test_small_island_near_a_mover_joins_it(self):
        g = grid()
        box = ((20 + E.NEAR_REACH - 1, 20 + E.NEAR_REACH + 1), (5, 7), (5, 7))  # a gap of NEAR_REACH - 1 cubes
        put(g, box, BODY)
        E.adopt_islands(g)
        self.assertEqual(self.labels(g, box), {ARM})

    def test_small_island_far_from_any_mover_stays(self):
        g = grid()
        box = ((20 + E.NEAR_REACH + 2, 20 + E.NEAR_REACH + 4), (5, 7), (5, 7))
        put(g, box, BODY)
        E.adopt_islands(g)
        self.assertEqual(self.labels(g, box), {BODY})

    def test_large_island_near_a_mover_stays(self):
        g = grid()
        box = ((22, 27), (2, 10), (2, 10))  # 320 cubes, two cubes from the arm: a floating ornament, not a crumb
        self.assertGreater(5 * 8 * 8, E.NEAR_MAX)
        put(g, box, BODY)
        E.adopt_islands(g)
        self.assertEqual(self.labels(g, box), {BODY})

    def test_main_body_is_never_adopted(self):
        g = grid()
        before = int((g.part == BODY).sum())
        E.adopt_islands(g)
        self.assertEqual(int((g.part == BODY).sum()), before)

    def test_crumb_of_a_mover_against_the_body_joins_the_body(self):
        g = grid()
        box = ((4, 5), (10, 11), (5, 6))  # one arm-labelled cube on top of the body, far from the arm
        put(g, box, ARM)
        E.adopt_islands(g)
        self.assertEqual(self.labels(g, box), {BODY})

    def test_tuft_touching_its_own_part_by_a_corner_stays(self):
        g = grid()
        box = ((20, 21), (9, 10), (9, 10))  # diagonal to the arm's corner cube (19, 8, 8)
        put(g, box, ARM)
        E.adopt_islands(g)
        self.assertEqual(self.labels(g, box), {ARM})

    def test_nothing_goes_to_the_face_plate(self):
        g = grid(parts=("_", "body", "arm", "FacePlate"))
        put(g, ((0, 1), (10, 11), (5, 6)), 3)  # a plate cube
        plate_before = int((g.part == 3).sum())
        box = ((1, 2), (10, 11), (5, 6))  # an arm crumb between the plate and the body
        put(g, box, ARM)
        E.adopt_islands(g)
        self.assertEqual(int((g.part == 3).sum()), plate_before)
        self.assertEqual(self.labels(g, box), {BODY})

    def test_two_part_model_is_left_alone(self):
        g = grid(parts=("_", "body"))
        g.part[g.part == ARM] = BODY
        before = g.part.copy()
        E.adopt_islands(g)
        self.assertTrue((g.part == before).all())


if __name__ == "__main__":
    unittest.main()
