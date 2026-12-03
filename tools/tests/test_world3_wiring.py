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

    def test_world_3_is_always_night(self):
        row = table("Worlds")[3]
        self.assertEqual(row["fixedClock"], 0)
        self.assertNotIn("fixedClock", table("Worlds")[1])
        clock = (ROOT / "src/server/Services/WorldClock.luau").read_text()
        self.assertIn("world.fixedClock", clock)
        self.assertIn("math.huge", clock)   # the phase never ends
        plain = table("Lighting")["Conditions"]["Night"]
        night = table("Lighting")["WorldConditions"][3]["Night"]
        for field in ("Ambient", "OutdoorAmbient"):
            self.assertTrue(all(a >= b for a, b in zip(night[field], plain[field])))
            self.assertGreater(night[field][3], night[field][2])   # blue over green: a blue-violet night
            self.assertGreater(night[field][1], night[field][2])   # red over green: violet
        self.assertGreater(table("Lighting")["Worlds"][3]["Sky"]["StarCount"], 0)   # the stars stay

    def test_skyline_ground_kinds_and_light_budget(self):
        world = json.loads((ROOT / "tools/blocky/worlds/world3.json").read_text())
        kit = json.loads((ROOT / "tools/blocky/worlds/kit.json").read_text())
        solids = [b for f in world["features"] if f["type"] == "solid" and str(f.get("kind", "")).startswith("tower") for b in f["boxes"]]
        self.assertTrue(12 <= len(solids) <= 18)
        for b in solids:
            cells = (b["x1"] - b["x0"]) / world["cell"]
            self.assertTrue(2 <= cells <= 5 and cells == (b["z1"] - b["z0"]) / world["cell"])
            self.assertTrue(20 <= b["y1"] <= 70)
        self.assertTrue(any(b["y1"] >= 56 and abs(b["x0"]) < 40 and b["z0"] > 60 for b in solids), "a tall cluster round the Data Spire")
        neon = {"00E5FF", "FF2BD6", "FFE600", "8B5CF6", "FFD86B"}
        skins = [r for n, r in kit["recipes"].items() if n.startswith("TowerSkin")]
        self.assertGreaterEqual(len(skins), len(solids))
        for r in skins:
            self.assertTrue(r["light"]["color"] in neon)
            self.assertTrue({b["color"] for b in r["boxes"]} <= neon)
            self.assertTrue(all(b.get("neon") for b in r["boxes"]))
            tallest = max(b["at"][1] + b["size"][1] / 2 for b in r["boxes"])
            # the roof is the body colour: no neon slab covers it, only a thin rim (0.3 tall) and the antenna
            self.assertTrue(all(not (b["size"][0] > 1.5 and b["size"][2] > 1.5 and b["size"][1] > 0.3) for b in r["boxes"] if b["at"][1] > tallest - 3.5))
            windows = [b for b in r["boxes"] if b["size"][1] == 1.2]
            self.assertTrue({b["color"] for b in windows} <= {"FFD86B", "00E5FF"})
            self.assertTrue(windows)
        kinds = kit["kinds"]
        bodies = {kinds[f"tower{i}"]["color"] for i in range(4)}
        self.assertEqual(bodies, {"2A2F5C", "30356A", "363B72", "3A3F78"})   # visible indigo bodies, varied per tower
        self.assertGreaterEqual(len({b["kind"] for b in solids}), 3)
        self.assertEqual((kinds["street"]["color"], kinds["cityPlaza"]["color"], kinds["plazaEdge"]["color"]), ("1B1F3B", "2E3566", "00E5FF"))
        self.assertEqual(kinds["underTrim"]["color"], "FF2BD6")
        used = {f.get("kind") for f in world["features"]} | {world["base"]["kind"]}
        self.assertTrue({"street", "cityPlaza", "plazaEdge", "underFloor"} <= used)
        gen = table("WorldGen3")
        self.assertLessEqual(gen["Stats"]["lights"], kit["budgets"]["lights"])
        self.assertGreater(gen["Stats"]["lights"], 35)   # the towers add light
        self.assertLessEqual(gen["Stats"]["placeholderParts"], kit["budgets"]["placeholderParts"])

    def test_windows_are_a_seeded_third_lit(self):
        kit = json.loads((ROOT / "tools/blocky/worlds/kit.json").read_text())
        r = kit["recipes"]["TowerSkin5c62"]
        windows = [b for b in r["boxes"] if b["size"][1] == 1.2]
        cells = 5 * ((62 - 5) // 3) * 4
        self.assertTrue(0.25 <= len(windows) / cells <= 0.45)

    def test_sky_has_a_city_glow_and_stars(self):
        lighting = table("Lighting")
        atmosphere = lighting["WorldConditions"][3]["Night"]["Atmosphere"]
        self.assertGreater(atmosphere["Haze"], 1.5)
        self.assertGreater(atmosphere["Decay"][1], atmosphere["Decay"][2] + 60)   # a magenta-violet horizon, not black
        self.assertGreater(lighting["Worlds"][3]["Sky"]["StarCount"], 0)

    def test_world_3_stations_have_their_own_names_and_skins(self):
        skins = table("StationSkins")[3]
        strings = lint_data.TableReader().read(ROOT / "src/shared/strings/en.luau")
        for job in ("Gather", "Build", "Spark"):
            variant = skins[job]["variant"]
            self.assertTrue(len(skins[job]["boxes"]) >= 4)
            for prefix in ("STATION_", "STATION_SHORT_", "STATION_HINT_"):
                self.assertIn(prefix + variant, strings)
            self.assertNotEqual(strings["STATION_" + variant], strings["STATION_" + job])
        self.assertEqual([strings["STATION_W3_" + j] for j in ("Gather", "Build", "Spark")], ["Vending Table", "Charging Bench", "Signal Lamp"])
        self.assertNotIn(1, table("StationSkins"))

    def test_hover_train_wiring(self):
        data = table("HoverTrain")
        for key in ("SpeedStudsPerSecond", "DwellSeconds", "CarCount", "CarLengthStuds", "CarWidthStuds", "BoardingRadiusStuds"):
            self.assertGreater(data[key], 0)
        gen = table("WorldGen3")
        self.assertEqual(len(gen["Ring"]["Stops"]), 4)
        pts = gen["Ring"]["Points"]
        self.assertEqual((pts[1], pts[2]), (pts[len(pts) - 1], pts[len(pts)]))   # a closed ring
        self.assertNotIn("Height", data)   # the ring's height and path are the generated world's, never copied into the train's data
        strings = lint_data.TableReader().read(ROOT / "src/shared/strings/en.luau")
        for stop in gen["Ring"]["Stops"].values():
            self.assertIn("HOVER_STOP_" + stop["id"], strings)
        service = (ROOT / "src/server/Services/HoverTrain.luau").read_text()
        self.assertIn("grid.gen.Ring", service)
        self.assertIn("if ring == nil then", service)   # a world without a ring runs no train
        self.assertIn("SetAttribute(\"StartTime\"", service)
        self.assertNotIn("Scrap", service.replace("Nothing here touches Scrap", ""))
        self.assertRegex((ROOT / "src/server/init.server.luau").read_text(), r'"Sightings", "HoverTrain",')
        renderer = (ROOT / "src/client/World/HoverTrainRenderer.luau").read_text()
        self.assertIn("PreSimulation", renderer)
        self.assertNotIn("Offset", renderer.replace("StudsOffset", ""))   # Scale, never Offset
        self.assertIn("HoverTrainRenderer.Start()", (ROOT / "src/client/init.client.luau").read_text())
        sounds = (DATA / "Sounds.luau").read_text()
        self.assertIn('HoverTrainHum = "rbxassetid://0"', sounds)   # no new upload: a silent keyed id
        self.assertIn('HoverTrainChime = "rbxassetid://0"', sounds)

    def test_power_node_shortcuts_wiring(self):
        data = table("Shortcuts")
        gen = table("WorldGen3")
        self.assertEqual(list(data["Ids"].values()), [s["id"] for s in gen["Shortcuts"].values()])
        self.assertNotIn("scrap", json.dumps(data).lower())   # B67 names no price
        self.assertIs(data["SurgeOpensAll"], True)
        strings = lint_data.TableReader().read(ROOT / "src/shared/strings/en.luau")
        for sid in data["Ids"].values():
            self.assertIn("SHORTCUT_" + sid, strings)
        for key in ("ACTION_POWER", "TOAST_SHORTCUT_OPENED", "TOAST_SHORTCUT_TOO_FAR"):
            self.assertIn(key, strings)
        service = (ROOT / "src/server/Services/Shortcuts.luau").read_text()
        self.assertIn("Net.allow(player, \"OpenShortcut\"", service)
        self.assertIn("ShortcutMath.CanOpen", service)
        self.assertIn("FireClient(player, shortcutId)", service)      # per-player: never FireAllClients
        self.assertNotIn("FireAllClients", service)
        self.assertNotIn("PlayerData", service)                       # session state: nothing saved, no schema change
        self.assertNotIn("Scrap", service.replace("nothing\n-- here touches Scrap", "").replace("touches Scrap", ""))
        self.assertRegex((ROOT / "src/server/init.server.luau").read_text(), r'"HoverTrain", "Shortcuts",')
        client = (ROOT / "src/client/World/ShortcutRenderer.luau").read_text()
        self.assertIn("AssemblyLinearVelocity", client)               # a lift carries its rider, as the train's decks do
        self.assertIn('ShortcutRenderer.Start()', (ROOT / "src/client/init.client.luau").read_text())
        self.assertIn('"Power"', (ROOT / "src/client/init.client.luau").read_text())
        meadow = (ROOT / "src/server/Services/Meadow.luau").read_text()
        self.assertNotIn("Shortcut_", meadow)                         # the ghosts are drawn per player on the client now
        self.assertIn('ShortcutPowerUp = "rbxassetid://0"', (DATA / "Sounds.luau").read_text())


if __name__ == "__main__":
    unittest.main()
