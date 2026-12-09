"""The staged rig rows (media/models-v3/rig_rows.json, written by tools/voxel/hand/rigrows.py) must describe the models as exported
(media/models-v3/<Alien>/export/stats.json, written by export.py): every rig part is a part of the export with the same pivot, every
moving part of the export has a rig row, and every alien has its row in Rigs.staged.luau. A recipe change that is exported without
re-running rigrows.py and rigluau.py fails here. Standard library only."""
from __future__ import annotations

import json
import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent.parent
V3 = ROOT / "media/models-v3"
ROWS = V3 / "rig_rows.json"


@unittest.skipUnless(ROWS.exists(), "no staged rig rows")
class RigRowsMatchExports(unittest.TestCase):
    def setUp(self):
        self.rows = json.loads(ROWS.read_text())

    def stats(self, alien):
        return json.loads((V3 / alien / "export" / "stats.json").read_text())

    def test_every_rig_part_is_an_export_part_with_the_same_pivot(self):
        for alien, row in self.rows.items():
            parts = self.stats(alien)["parts"]
            for part in row["parts"]:
                self.assertIn(part["name"], parts, f"{alien}: rig part {part['name']} is not in the export")
                for a, b in zip(parts[part["name"]]["pivot"], part["pivot"]):
                    self.assertAlmostEqual(a, b, delta=0.011, msg=f"{alien} {part['name']}: pivot differs from the export")

    def test_every_moving_export_part_has_a_rig_row(self):
        for alien, row in self.rows.items():
            rigged = {part["name"] for part in row["parts"]}
            for name in self.stats(alien)["parts"]:
                if name not in ("Body", "FacePlate"):
                    self.assertIn(name, rigged, f"{alien}: export part {name} has no rig row")

    def test_triangles_in_the_row_are_the_exports(self):
        for alien, row in self.rows.items():
            self.assertEqual(row["triangles"], self.stats(alien)["triangles"], f"{alien}: triangle count differs from the export")

    def test_every_alien_has_a_staged_luau_row(self):
        staged = (V3 / "Rigs.staged.luau").read_text()
        for alien in self.rows:
            self.assertRegex(staged, r"\n\t%s = \{" % re.escape(alien))


if __name__ == "__main__":
    unittest.main()
