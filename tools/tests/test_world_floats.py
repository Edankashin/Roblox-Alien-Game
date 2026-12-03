"""The `float` and `link` features of tools/blocky/world_gen.py: a floating slab with air under it, and the reach check that fails a slab no
stairs or bridge reach. Standard library only. Run:  python3 -I -m unittest discover -s tools/tests -p 'test_*.py'
"""
from __future__ import annotations

import importlib.util
import json
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
_G = importlib.util.spec_from_file_location("world_gen", ROOT / "tools/blocky/world_gen.py")
G = importlib.util.module_from_spec(_G)
_G.loader.exec_module(G)  # type: ignore[union-attr]
KIT = json.loads((ROOT / "tools/blocky/worlds/kit.json").read_text())


def world(features):
    desc = {"world": 0, "seed": 1, "size": 80, "cell": 2, "chunk": 40, "base": {"kind": "cloudGround"}, "shrine": [0, 0], "features": [
        {"type": "base", "height": 0.0, "amp": 0.0, "scale": 30, "octaves": 1}, *features]}
    return G.World(desc, KIT).run()


FLOAT = {"type": "float", "id": "Isle", "x": 0, "z": 20, "r": 8, "top": 12, "kind": "islandMint", "under": ["dreamPink", "dreamViolet"], "tiers": 4}


class Floats(unittest.TestCase):
    def test_a_float_has_a_walkable_slab_and_air_under_its_tiers(self):
        w = world([FLOAT])
        self.assertEqual(len(w.floats), 1)
        slab = w.solids[w.floats[0]["solid"]]
        self.assertEqual((slab[1], slab[4], slab[7]), (10.5, 12, 1))
        tiers = w.solids[w.floats[0]["solid"] + 1:]
        self.assertEqual(len(tiers), 4)
        self.assertEqual(min(s[1] for s in tiers), 10.5 - 4 * 2.0)              # the last tier ends at 2.5, the ground is at 0
        self.assertTrue(all(s[7] == 0 for s in tiers))

    def test_a_float_with_no_link_is_flagged(self):
        w = world([FLOAT])
        self.assertEqual(len(G.float_problems(w)), 1)

    def test_stairs_from_the_ground_reach_it(self):
        w = world([FLOAT, {"type": "link", "pts": [[0, -20, 0], [0, 12, 12]], "width": 4}])
        self.assertEqual(G.float_problems(w), [])

    def test_a_link_that_ends_short_does_not(self):
        w = world([FLOAT, {"type": "link", "pts": [[0, -20, 0], [0, -4, 8]], "width": 4}])
        self.assertEqual(len(G.float_problems(w)), 1)

    def test_a_flat_bridge_is_one_deck(self):
        w = world([FLOAT, {"type": "link", "pts": [[0, -20, 0], [0, 12, 12]], "width": 4},
                   {"type": "float", **{k: v for k, v in FLOAT.items() if k != "type"}, "id": "Far", "x": 30, "z": 20},
                   {"type": "link", "pts": [[8, 20, 12], [22, 20, 12]], "width": 4}])
        self.assertEqual(G.float_problems(w), [])
        decks = [s for s in w.solids if s[7] == 1 and s[0] == 6.0]
        self.assertEqual(len(decks), 1)


if __name__ == "__main__":
    unittest.main()
