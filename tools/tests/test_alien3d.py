"""Tests for the Round 19B alien modelling standard (tools/alien3d): every species spec builds, stays inside the standard's limits
(strong volumes, a bounded block count, feet on the ground, a face on -y, pivots for every animated group) and the generated
Studio files agree with the specs. Standard library only (./tools/test.sh runs it; no Blender).
"""
from __future__ import annotations

import importlib.util
import pathlib
import re
import sys
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tools/alien3d"))
import core  # noqa: E402

SPECIES = {"zapfinch": "Zapfinch", "moop": "Mossbop", "otis": "Otis"}
MAX_BLOCKS = 160  # the owner's study has 103 meshes; a species is a few strong volumes plus accents, never a microcube shell
HEX = re.compile(r"^[0-9A-F]{6}$")


def load(name):
    # by file path under its own name: tools/blocky has modules with the same species names
    path = ROOT / "tools/alien3d/species" / (name + ".py")
    spec = importlib.util.spec_from_file_location("alien3d_species_" + name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def specs():
    return {name: load(name).build() for name in SPECIES}


class Alien3dSpecs(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.specs = specs()

    def test_ids_and_block_budget(self):
        for name, spec in self.specs.items():
            self.assertEqual(spec.id, SPECIES[name])
            self.assertGreater(len(spec.blocks), 20, name)
            self.assertLessEqual(len(spec.blocks), MAX_BLOCKS, name)

    def test_blocks_are_well_formed(self):
        for name, spec in self.specs.items():
            for b in spec.blocks:
                self.assertTrue(HEX.match(b["color"]), (name, b["name"], b["color"]))
                self.assertTrue(all(d > 0 for d in b["dims"]), (name, b["name"]))
                self.assertLessEqual(b["bevel"] * 2, min(b["dims"]) + 1e-6, (name, b["name"]))  # a chamfer never eats the block

    def test_stands_on_the_ground_and_has_primary_volume(self):
        for name, spec in self.specs.items():
            lo, hi = spec.bounds()
            self.assertGreater(lo[2], -0.15, name)
            self.assertLess(lo[2], 0.15, name)
            height = hi[2] - lo[2]
            biggest = max(b["dims"][0] * b["dims"][1] * b["dims"][2] for b in spec.blocks)
            # one block at least as large as a fifth of the height cubed: a real body, not a shell of small cubes
            self.assertGreater(biggest, (height * 0.2) ** 3, name)

    def test_every_animated_group_has_a_pivot(self):
        for name, spec in self.specs.items():
            groups = {b["group"] for b in spec.blocks} - {"Body"}
            self.assertTrue(groups, name)
            for group in groups:
                self.assertIn(group, spec.pivots, (name, group))

    def test_eyes_face_minus_y(self):
        for name, spec in self.specs.items():
            eyes = [b for b in spec.blocks if b["name"] in ("EyeR", "EyeL")]
            self.assertEqual(len(eyes), 2, name)
            for eye in eyes:
                self.assertLess(eye["pos"][1], 0, (name, "the face is on -y"))

    def test_rear_is_not_empty(self):
        # the standard asks for a readable rear: at least three blocks whose centre is behind the body's middle and that differ in colour
        for name, spec in self.specs.items():
            lo, hi = spec.bounds()
            back = [b for b in spec.blocks if b["pos"][1] > (lo[1] + hi[1]) / 2 + 0.25 * (hi[1] - lo[1]) / 2]
            self.assertGreaterEqual(len({b["color"] for b in back}), 3, name)


class Alien3dOutputs(unittest.TestCase):
    def test_generated_files_cover_every_species(self):
        rigs = (ROOT / "src/shared/data/Rigs19B.luau").read_text()
        self.assertIn('Folder = "DevModels19B"', rigs)
        for species_id in SPECIES.values():
            self.assertIn(species_id, rigs)
            model = ROOT / "dev/models19b" / (species_id + ".rbxmx")
            self.assertTrue(model.exists(), species_id)
            text = model.read_text()
            self.assertNotIn("MeshPart", text)  # plain Parts only: nothing here needs an upload
            self.assertIn("EyeR", text)

    def test_part_boxes_split_large_chamfers(self):
        spec = core.Spec("Test", 1.0)
        small = spec.block("A", (0, 0, 1), (1, 1, 1), "FFFFFF", bevel=0.05)
        big = spec.block("B", (0, 0, 3), (2, 2, 2), "FFFFFF", bevel=0.4)
        self.assertEqual(len(core.part_boxes(small)), 1)
        self.assertEqual(len(core.part_boxes(big)), 3)


if __name__ == "__main__":
    unittest.main()
