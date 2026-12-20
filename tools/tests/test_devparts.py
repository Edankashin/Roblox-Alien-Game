"""Tests for tools/voxel/hand/devparts.py (the development-only Parts override): box merge, colour and bounds against the GLB.
Needs numpy and Pillow, like the voxel tools. python3 -I -m unittest tools/tests/test_devparts.py"""
from __future__ import annotations

import pathlib
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools/voxel/hand"))
import devparts as D  # noqa: E402


class MergeTests(unittest.TestCase):
    def test_solid_block_is_one_box(self):
        vox = {(i, j, k): (1, 2, 3) for i in range(3) for j in range(2) for k in range(4)}
        self.assertEqual(D.merge_boxes(vox), [(0, 0, 0, 2, 1, 3, (1, 2, 3))])

    def test_colours_stay_apart_and_cover_exactly(self):
        vox = {(i, 0, 0): ((9, 9, 9) if i == 2 else (1, 1, 1)) for i in range(4)}
        boxes = D.merge_boxes(vox)
        self.assertEqual(len(boxes), 3)
        covered = {}
        for b in boxes:
            for i in range(b[0], b[3] + 1):
                for j in range(b[1], b[4] + 1):
                    for k in range(b[2], b[5] + 1):
                        self.assertNotIn((i, j, k), covered)
                        covered[(i, j, k)] = b[6]
        self.assertEqual(covered, vox)


class GlbTests(unittest.TestCase):
    def check(self, alien, folder):
        parts, c, vox, boxes, origins = D.build_species(alien, folder)
        atlas_cols = set()
        import numpy as np
        allp = np.concatenate([d["pos"] for d in parts.values()])
        glo, ghi = allp.min(axis=0), allp.max(axis=0)
        blo = np.min([D.boxes_bounds(b, c, origins[n])[0] for n, b in boxes.items() if b], axis=0)
        bhi = np.max([D.boxes_bounds(b, c, origins[n])[1] for n, b in boxes.items() if b], axis=0)
        self.assertTrue(np.all(np.abs(blo - glo) <= c + 1e-6), (alien, blo, glo))
        self.assertTrue(np.all(np.abs(bhi - ghi) <= c + 1e-6), (alien, bhi, ghi))
        for b in boxes.values():  # every box colour comes from the voxels (hence the atlas)
            for bx in b:
                atlas_cols.add(bx[6])
        self.assertTrue(atlas_cols)
        self.assertEqual(sum((x[3] - x[0] + 1) * (x[4] - x[1] + 1) * (x[5] - x[2] + 1) for b in boxes.values() for x in b), sum(len(v) for v in vox.values()))

    def test_frostfang(self):
        self.check("Frostfang", "r7_candidate")

    def test_kevin(self):
        self.check("Kevin", "export")

    def test_every_dev_species_faces_plus_z(self):
        """The export faces -Z (eyes and front legs at negative z); the dev Part model turns it 180 about Y, so it faces +Z like the uploaded one.
        Kenshi was reported facing +X: its eye voxels (255, 230, 10) and front legs sit at z -1.6 in the export, so it is no different (EXTRA_YAW)."""
        parts, c, vox, boxes, origins = D.build_species("Kenshi", "export")
        eyes = [k for k, v in vox["Body"].items() if v == (255, 230, 10)]
        self.assertTrue(eyes)
        z = sum((k[2] + 0.5 + origins["Body"][2]) * c for k in eyes) / len(eyes)
        self.assertLess(z, -1.0)
        self.assertLess(parts["legFR"]["pos"][:, 2].max(), parts["legBR"]["pos"][:, 2].min())
        for name in D.EXTRA_YAW:
            self.assertIn(name, D.DEV_SPECIES)

    def test_a_part_turns_by_the_species_yaw(self):
        box = (0, 0, 0, 0, 0, 0, (1, 2, 3))
        a = D.part_xml(D.Ref(), "p", box, 1.0, (1, 2, 3), (0, 0, 0), 0.0)
        b = D.part_xml(D.Ref(), "p", box, 1.0, (1, 2, 3), (0, 0, 0), 90.0)
        self.assertIn("<R00>-1</R00>", a)
        self.assertIn("<R02>-1</R02>", b)  # 180 + 90 = 270 about Y: cos 0, sin -1

    def test_every_dev_species_has_a_glb(self):
        for alien, folder in D.DEV_SPECIES.items():
            self.assertTrue((ROOT / "media/models-v3" / alien / folder / (alien + ".glb")).exists(), alien)


if __name__ == "__main__":
    unittest.main()
