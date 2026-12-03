"""World 3 (Neon Nexus) preview wiring: the place project, the grid loader, the layout, the light, streaming and the unbuilt flag.

Standard library only. Run:  python3 -I -m unittest discover -s tools/tests -p 'test_*.py'
"""
from __future__ import annotations

import json
import pathlib
import sys
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import lint_data  # noqa: E402

DATA = ROOT / "src/shared/data"


def table(name):
    return lint_data.TableReader().read(DATA / f"{name}.luau")


class World3Wiring(unittest.TestCase):
    def test_project_file_names_world_3_and_matches_streaming(self):
        project = json.loads((ROOT / "world3.project.json").read_text())
        props = project["tree"]["Workspace"]["$properties"]
        self.assertEqual(props["Attributes"]["WorldId"]["Float64"], 3)
        self.assertIn("world3.project.json", lint_data.STREAMING_PROJECTS)
        self.assertIs(props["StreamingEnabled"], table("Streaming")["Enabled"][3])
        # the same code tree as the other worlds
        default = json.loads((ROOT / "default.project.json").read_text())
        self.assertEqual(project["tree"]["ServerScriptService"], default["tree"]["ServerScriptService"])
        self.assertEqual(project["tree"]["ReplicatedStorage"], default["tree"]["ReplicatedStorage"])

    def test_grid_loader_knows_worldgen3(self):
        source = (ROOT / "src/shared/WorldGrid.luau").read_text()
        self.assertIn("[3] = function", source)
        self.assertIn("data.WorldGen3", source)

    def test_layout_is_registered_and_matches_the_generator(self):
        self.assertIn("[3] = NeonNexus", (DATA / "Layouts.luau").read_text())
        layout = table("NeonNexus")
        gen = table("WorldGen3")
        self.assertEqual(layout["WorldId"], 3)
        self.assertEqual(gen["World"], 3)
        self.assertEqual(layout["FloorSize"], gen["Count"] * gen["Cell"])
        world = json.loads((ROOT / "tools/blocky/worlds/world3.json").read_text())
        self.assertEqual([layout["Shrine"]["x"], layout["Shrine"]["z"]], world["shrine"])

    def test_world_3_has_its_own_light(self):
        look = table("Lighting")["Worlds"][3]
        self.assertTrue(all(c < 128 for c in look["OutdoorAmbient"]), "a night city is dark")
        self.assertGreater(look["Bloom"]["Intensity"], 1)

    def test_world_3_stays_unbuilt_and_streaming_is_listed(self):
        row = table("Worlds")[3]
        self.assertIs(row["built"], False)
        self.assertEqual(row["placeId"], 0)
        self.assertIn(3, table("Streaming")["Enabled"])

    def test_markers_data_and_builder(self):
        markers = table("WorldMarkers")
        self.assertTrue(0 < markers["GhostTransparency"] < 1)
        gen = (DATA / "WorldGen3.luau").read_text()
        self.assertIn("Shortcuts = {", gen)
        self.assertIn("placeGeneratedMarkers(gen, floorTop, scatter)", (ROOT / "src/server/Services/Meadow.luau").read_text())


if __name__ == "__main__":
    unittest.main()
