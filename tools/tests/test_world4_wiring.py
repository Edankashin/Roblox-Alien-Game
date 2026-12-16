"""World 4 (Emberfall) pilot: the generated district, its regions and props, the Ember recipe group and the preview wiring (project file,
grid loader, layout, light, streaming, unbuilt flag). Standard library only. Run:  python3 -I -m unittest discover -s tools/tests -p 'test_*.py'
"""
from __future__ import annotations

import importlib.util
import json
import math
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
NOTES = ("CoolingVentStation", "ObsidianColumn", "MagmaBridge", "RuinGate", "AshTree", "LavaPool", "BasaltColumns", "EmberLantern", "EmberShrub")
_cache: list = []


def gen():
    if not _cache:
        _cache.append(G.generate(4))
    return _cache[0]


def table(name):
    return lint_data.TableReader().read(DATA / f"{name}.luau")


class Emberfall(unittest.TestCase):
    def test_deterministic_committed_and_checked(self):
        world, caps, bodies, waters, stats = gen()
        self.assertEqual((DATA / "WorldGen4.luau").read_text(), G.emit_world(world, caps, bodies, waters, stats))
        self.assertEqual(G.check_world(world, stats), [])
        for key, cap in world.kit["budgets"].items():
            self.assertLessEqual(stats[key], cap)
        self.assertTrue(200 <= world.size <= 280)

    def test_regions_exist_where_the_picture_puts_them(self):
        world = gen()[0]
        h = lambda x, z: world.height(x, z)
        self.assertEqual(h(0, 0), 0)                                             # the camp at the origin
        self.assertGreaterEqual(h(-42, 72), 18)                                  # the caldera rim
        self.assertEqual(world.water_kind[world.index_at(-52, 72)], "lavaGlow")  # the crater is lava, 22.5 up
        self.assertGreaterEqual(world.water[world.index_at(-52, 72)], 22)
        self.assertEqual(h(-88, -32), -2)                                        # the cave floor is sunk
        self.assertGreaterEqual(h(-100, 14), 16)                                 # obsidian spires over the caves
        self.assertTrue(any(s[6] == "emberObsidian" for s in world.solids))      # the cave roof
        for x, z in ((86, -44), (12, -82), (104, 14), (100, -84), (60, -12)):    # four lava lakes and the river
            self.assertEqual(world.water_kind[world.index_at(x, z)], "lavaGlow", (x, z))
        self.assertIsNotNone(world.water[world.index_at(-84, -36)])              # the coolant stream in the cave
        self.assertGreaterEqual(len(world.falls), 3)                             # the volcano flow falls
        self.assertGreaterEqual(max(world.h) - min(world.h), 24)                 # strong height variation
        names = {n for n, _, _ in world.desc["landmarks"]}
        self.assertTrue({"Caldera", "ObsidianCaves", "AshForest", "LavaFields", "CoolingVent"} <= names)

    def test_every_region_is_reachable_on_foot(self):
        world = gen()[0]
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for name, x, z in world.desc["landmarks"]:
            self.assertTrue(walk[world.index_at(x, z)], name)
        for s in world.spots:
            self.assertTrue(walk[world.index_at(s["x"], s["z"])], s["id"])
        self.assertEqual(G.traps(world), 0)
        self.assertEqual(len([f for f in world.desc["features"] if f["type"] == "path"]), 4)

    def test_prop_kit_is_the_picture_kit(self):
        world = gen()[0]
        recipes = world.kit["recipes"]
        self.assertTrue(set(NOTES) <= set(recipes))
        used = {p[0] for p in world.props}
        self.assertTrue(set(NOTES) <= used, set(NOTES) - used)
        self.assertEqual(sum(1 for p in world.props if p[0] == "CoolingVentStation"), 9)
        self.assertGreaterEqual(sum(1 for p in world.props if p[0] == "AshTree"), 12)
        self.assertTrue(recipes["CoolingVentStation"]["light"])
        self.assertTrue(any(b.get("neon") and int(b["color"][4:], 16) > int(b["color"][:2], 16) + 60 for b in recipes["CoolingVentStation"]["boxes"]))   # the cyan reads from far
        self.assertTrue(any(b.get("neon") for b in recipes["LavaPool"]["boxes"]))
        self.assertTrue(any(b.get("collide") for b in recipes["MagmaBridge"]["boxes"]))
        # bare black trees: no green or pink canopy, the trunk collides
        self.assertTrue(any(b.get("collide") for b in recipes["AshTree"]["boxes"]))
        for b in recipes["AshTree"]["boxes"]:
            r, g, bl = (int(b["color"][i:i + 2], 16) for i in (0, 2, 4))
            self.assertFalse(g > r and g > bl, b["color"])
        for note in NOTES:
            text = (ROOT / f"docs/vault/07-alien-game/Props/{note}.md").read_text()
            self.assertIn("world: 4", text)
            self.assertIn("parts:", text)
        stats = gen()[4]
        self.assertLessEqual(stats["lights"], world.kit["budgets"]["lights"])

    def test_ground_kinds_are_warm_dark_rock_and_glowing_lava(self):
        kit = __import__("world_gen").load_kit()
        kinds, ids = kit["kinds"], table("BlockTiles")["Ids"]
        for name in ("emberBasalt", "emberCliff", "emberAsh", "emberScorch", "emberCrust", "emberObsidian", "emberCaveFloor", "emberRuin", "emberPath", "emberVent", "volcanoRock", "lavaGlow"):
            for face in ("top", "side", "body"):
                key = kinds[name][face]
                self.assertTrue(key.startswith("Ember"), (name, key))
                self.assertEqual(ids[key]["id"], 0)                  # colours show, no upload
                self.assertIn(key, table("BlockTiles")["FallbackMaterial"])
        self.assertEqual(kinds["lavaGlow"]["material"], "Neon")
        self.assertIs(kinds["lavaGlow"]["tint"], False)
        self.assertEqual(kit["water"]["lavaGlow"]["neon"], True)
        lum = lambda c: sum(int(c[i:i + 2], 16) for i in (0, 2, 4)) / 3
        self.assertGreater(lum(kinds["emberBasalt"]["color"]), 55)  # a readable ground, not black
        self.assertLess(lum(kinds["emberBasalt"]["color"]), 125)
        r, g, b = (int(kinds["lavaGlow"]["color"][i:i + 2], 16) for i in (0, 2, 4))
        self.assertTrue(r > 240 and g > 90 and b < 60)              # orange

    def test_wiring(self):
        project = json.loads((ROOT / "world4.project.json").read_text())
        props = project["tree"]["Workspace"]["$properties"]
        self.assertEqual(props["Attributes"]["WorldId"]["Float64"], 4)
        self.assertIn("world4.project.json", lint_data.STREAMING_PROJECTS)
        self.assertIs(props["StreamingEnabled"], table("Streaming")["Enabled"][4])
        default = json.loads((ROOT / "default.project.json").read_text())
        self.assertEqual(project["tree"]["ServerScriptService"], default["tree"]["ServerScriptService"])
        source = (ROOT / "src/shared/WorldGrid.luau").read_text()
        self.assertIn("[4] = function", source)
        self.assertIn("data.WorldGen4", source)
        self.assertIn("[4] = Emberfall", (DATA / "Layouts.luau").read_text())
        layout, genv = table("Emberfall"), table("WorldGen4")
        self.assertEqual(layout["WorldId"], 4)
        self.assertEqual(genv["World"], 4)
        self.assertEqual(layout["FloorSize"], genv["Count"] * genv["Cell"])
        world = json.loads((ROOT / "tools/blocky/worlds/world4.json").read_text())
        self.assertEqual([layout["Shrine"]["x"], layout["Shrine"]["z"]], world["shrine"])
        corner = math.ceil(genv["Count"] * genv["Cell"] / 2 * math.sqrt(2))
        self.assertLessEqual(corner, table("Streaming")["TargetRadius"])   # loads whole, so streaming stays off
        self.assertIs(table("Streaming")["Enabled"][4], False)

    def test_world_4_is_still_unbuilt_and_nothing_else_requires_it(self):
        row = table("Worlds")[4]
        self.assertIs(row["built"], False)
        self.assertEqual(row["placeId"], 0)
        self.assertNotIn("fixedClock", row)
        self.assertEqual(row["rule"], "HeatMeter")
        for path in list((ROOT / "src").rglob("*.luau")) + list((ROOT / "tests").rglob("*.luau")):
            if path.name not in ("WorldGen4.luau", "WorldGrid.luau", "Emberfall.luau", "WorldGrid.spec.luau"):
                self.assertNotIn("WorldGen4", path.read_text(encoding="utf-8"), f"{path.relative_to(ROOT)} requires the unbuilt World 4 pilot")

    def test_warm_dusk_look(self):
        look = table("Lighting")["Worlds"][4]
        c = look["Atmosphere"]["Color"]
        r, g, b = c[1], c[2], c[3]   # the table reader numbers array items from 1
        self.assertTrue(r > 160 and r > b >= g)                         # a rose dusk haze, red leading, as board 04 (was orange until 2026-12-16)
        amb = look["OutdoorAmbient"]
        self.assertTrue(amb[1] > amb[2] > amb[3])                       # a warm ambient: the rock stays readable
        self.assertLess(look["Bloom"]["Intensity"], 0.6)             # the neon glows without washing the place out (seen 2026-12-16)
        self.assertGreater(look["Brightness"], 0.9)
        night = table("Lighting")["WorldConditions"][4]["Night"]
        plain = table("Lighting")["Conditions"]["Night"]
        for field in ("Ambient", "OutdoorAmbient"):
            for k in (1, 2, 3):
                self.assertGreaterEqual(night[field][k], plain[field][k])

    def test_mechanics_are_not_built(self):
        # no heat meter, eruption platform, ashfall or overheating reset in this change: the data row only
        meadow = (ROOT / "src/server/Services/Meadow.luau").read_text()
        for word in ("HeatMeter", "Overheat", "Eruption", "Ashfall"):
            self.assertNotIn(word, meadow)
        self.assertEqual(table("Worlds")[4]["rule"], "HeatMeter")

    def test_world_4_recipes_live_in_their_own_module(self):
        kit = __import__("world_gen").load_kit()
        ember = (DATA / "WorldKitEmber.luau").read_text()
        for name in kit["groups"]["Ember"]:
            self.assertIn(f"\t{name} = {{", ember)
        self.assertNotIn("\tMagmaBridge = {", (DATA / "WorldKit.luau").read_text().split("local GroupOf")[0])
        for path in DATA.glob("*.luau"):
            self.assertLess(len(path.read_text(encoding="utf-8")), 180000, path.name)


if __name__ == "__main__":
    unittest.main()
