"""tools/blocky/traversal_gen.py: the committed data/Traversal3.luau matches world3.json and the traversal block passes its own checks."""
import importlib.util
import json
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
_S = importlib.util.spec_from_file_location("traversal_gen", ROOT / "tools/blocky/traversal_gen.py")
T = importlib.util.module_from_spec(_S)
_S.loader.exec_module(T)  # type: ignore[union-attr]


class TraversalGen(unittest.TestCase):
    def test_committed_luau_is_current(self):
        self.assertEqual(T.main(["--check"]), 0)

    def test_block_passes_checks(self):
        t = json.loads((ROOT / "tools/blocky/worlds/world3.json").read_text())["traversal"]
        self.assertEqual(T.check(t, T.limits()), [])

    def test_check_catches_an_uphill_zip_and_no_pads(self):
        t = json.loads((ROOT / "tools/blocky/worlds/world3.json").read_text())["traversal"]
        t["zips"][0]["by"] = t["zips"][0]["ay"] + 1
        t["respawnPads"] = []
        bad = " ".join(T.check(t, T.limits()))
        self.assertIn("downhill", bad)
        self.assertIn("no respawn pads", bad)


if __name__ == "__main__":
    unittest.main()
