"""Per-world camp-slot regression (Round 9, T-R9-REGRESS; Decisions B87), for every world with ship modules.

World 2's and 3's modules once had no row in data/Camp's Modules table, so CampRenderer skipped them and a repair showed
nothing on the ship. The Luau half (the Warden pays each world's Quest Core, B86) is tests/WorldRegression.spec.luau; this
half is Python because data/Camp builds Vector3 values the headless Luau runner does not have.
"""
import pathlib
import re
import sys
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from luau_tables import load  # noqa: E402

_RAW = load(str(ROOT / "src/shared/data/Modules.luau"))["Worlds"]
# The loader turns a table keyed 1..n into a list; key it by world id either way.
MODULES = {i + 1: v for i, v in enumerate(_RAW)} if isinstance(_RAW, list) else dict(_RAW)
CAMP_SRC = (ROOT / "src/shared/data/Camp.luau").read_text()
_BLOCK = CAMP_SRC[CAMP_SRC.index("local Modules"):CAMP_SRC.index("local Stations")]
SLOTS = {m.group(1): m.group(2).replace(" ", "")
         for m in re.finditer(r"^\s*(\w+)\s*=\s*\{\s*offset\s*=\s*Vector3\.new\(([^)]*)\)", _BLOCK, re.M)}


def module_worlds():
    return sorted(MODULES.keys())


class CampSlotsPerWorld(unittest.TestCase):
    def test_several_worlds_are_checked(self):
        self.assertGreaterEqual(len(module_worlds()), 3)
        self.assertGreaterEqual(len(SLOTS), 15)

    def test_every_module_has_a_camp_slot(self):
        for world in module_worlds():
            for module in MODULES[world]:
                with self.subTest(world=world, module=module["id"]):
                    self.assertIn(module["id"], SLOTS, f"world {world}'s {module['id']} has no row in data/Camp Modules")

    def test_a_world_never_puts_two_modules_on_one_slot(self):
        for world in module_worlds():
            with self.subTest(world=world):
                offsets = [SLOTS.get(m["id"]) for m in MODULES[world] if m["id"] in SLOTS]
                self.assertEqual(len(offsets), len(set(offsets)), f"world {world} stacks two modules on one slot")

    def test_horizontal_arrays_are_listed_for_every_world(self):
        renderer = (ROOT / "src/client/World/CampRenderer.luau").read_text()
        line = next(l for l in renderer.splitlines() if l.startswith("local HORIZONTAL_CYLINDERS"))
        for world in module_worlds():
            arrays = [m["id"] for m in MODULES[world] if m["id"].endswith("Array")]
            for array in arrays:
                with self.subTest(world=world, module=array):
                    self.assertIn(array, line)


if __name__ == "__main__":
    unittest.main()
