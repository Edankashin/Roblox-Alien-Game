"""World 0 (Starhaven): the generated home, its places, its own grass, and the blossom that START_HERE keeps for it alone.
Standard library only. Run:  python3 -I -m unittest discover -s tools/tests -p 'test_*.py'
"""
from __future__ import annotations

import importlib.util
import pathlib
import sys
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools/blocky"))
import lint_data  # noqa: E402

_G = importlib.util.spec_from_file_location("world_gen", ROOT / "tools/blocky/world_gen.py")
G = importlib.util.module_from_spec(_G)
_G.loader.exec_module(G)  # type: ignore[union-attr]

DATA = ROOT / "src/shared/data"
_cache: list = []


def gen():
    if not _cache:
        _cache.append(G.generate(0))
    return _cache[0]


def table(name):
    return lint_data.TableReader().read(DATA / f"{name}.luau")


class Starhaven(unittest.TestCase):
    def test_deterministic_committed_and_checked(self):
        world, caps, bodies, waters, stats = gen()
        self.assertEqual((DATA / "WorldGen0.luau").read_text(), G.emit_world(world, caps, bodies, waters, stats))
        self.assertEqual(G.check_world(world, stats), [])
        for key, cap in world.kit["budgets"].items():
            self.assertLessEqual(stats[key], cap)

    def test_every_place_is_reached_on_foot(self):
        world = gen()[0]
        names = {n for n, _, _ in world.desc["landmarks"]}
        self.assertTrue({"Hangar", "Plot", "TrophyStar", "Hub", "Garden"} <= names)
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for name, x, z in world.desc["landmarks"]:
            self.assertTrue(walk[world.index_at(x, z)], name)

    def test_recoloured_grass_borrows_a_real_tile(self):
        tiles = table("BlockTiles")
        for key in ("HavenGrass", "HavenGrassSide", "VerdantGrass", "VerdantGrassSide"):
            self.assertGreater(tiles["Ids"][tiles["Borrow"][key]["tile"]]["id"], 0, key)

    def test_blossom_trees_stand_in_starhaven_alone(self):
        # START_HERE: pink blossom belongs to Starhaven
        self.assertIn("HavenBlossom", (DATA / "WorldGen0.luau").read_text())
        for n in range(1, 8):
            self.assertNotIn("HavenBlossom", (DATA / f"WorldGen{n}.luau").read_text(), f"world {n}")


if __name__ == "__main__":
    unittest.main()
