"""World 5 (Pearlreef) pilot: the generated district, its regions and props, and the preview wiring (project file, grid loader, layout,
light, streaming, unbuilt flag). Standard library only. Run:  python3 -I -m unittest discover -s tools/tests -p 'test_*.py'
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
import lint_data  # noqa: E402

_G = importlib.util.spec_from_file_location("world_gen", ROOT / "tools/blocky/world_gen.py")
G = importlib.util.module_from_spec(_G)
_G.loader.exec_module(G)  # type: ignore[union-attr]

DATA = ROOT / "src/shared/data"
FAMILY = {"CoralFanPink", "CoralFanViolet", "CoralFanGold", "KelpStalk", "GiantClam", "BubbleVent", "ShellArch", "Anemone", "SeaStarRock"}
_cache: list = []


def gen():
    if not _cache:
        _cache.append(G.generate(5))
    return _cache[0]


def table(name):
    return lint_data.TableReader().read(DATA / f"{name}.luau")


class Pearlreef(unittest.TestCase):
    def test_deterministic_committed_and_checked(self):
        world, caps, bodies, waters, stats = gen()
        self.assertEqual((DATA / "WorldGen5.luau").read_text(), G.emit_world(world, caps, bodies, waters, stats))
        self.assertEqual(G.check_world(world, stats), [])
        for key, cap in world.kit["budgets"].items():
            self.assertLessEqual(stats[key], cap)
        self.assertTrue(200 <= world.size <= 280)

    def test_regions_exist_where_the_picture_puts_them(self):
        world = gen()[0]
        h = lambda x, z: world.height(x, z)
        self.assertEqual(h(0, 0), 0)                                            # the camp at the origin
        self.assertGreaterEqual(h(-72, 44), 5)                                  # the reef hill, terraced
        self.assertEqual(world.K[world.index_at(80, 44)], "kelpBed")            # the kelp forest bed
        self.assertGreaterEqual(h(22, 84), 8)                                   # the pearl temple floor
        self.assertEqual(h(64, -70), -16)                                       # the trench floor, four rings down
        self.assertEqual([h(64 + d, -70) for d in (24, 18, 12, 4)], [-4, -8, -12, -16])
        self.assertIsNotNone(world.water[world.index_at(64, -70)])
        pools = [1 for x in range(-80, -44, 2) for z in range(-66, -34, 2) if world.K[world.index_at(x, z)] == "poolBed"]
        self.assertGreaterEqual(len(pools), 20)                                 # tide pools
        self.assertIsNotNone(world.water[world.index_at(0, -82)])               # the lagoon
        self.assertGreaterEqual(len({round(world.height(x, 44)) for x in range(-110, -30, 2)}), 4)   # height variation on the reef
        names = {n for n, _, _ in world.desc["landmarks"]}
        self.assertTrue({"PearlTemple", "KelpHeart", "TidePools", "TrenchBeacon", "ReefHill"} <= names)

    def test_paths_lead_from_the_camp_to_each_region(self):
        world = gen()[0]
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for name, x, z in world.desc["landmarks"]:
            self.assertTrue(walk[world.index_at(x, z)], name)
        paths = [f for f in world.desc["features"] if f["type"] == "path"]
        self.assertGreaterEqual(len(paths), 5)

    def test_prop_kit_is_the_picture_kit(self):
        world = gen()[0]
        recipes = world.kit["recipes"]
        self.assertTrue(FAMILY <= set(recipes))
        used = {p[0] for p in world.props}
        self.assertTrue(FAMILY <= used, FAMILY - used)
        coral = {"F06BA8", "B070E8", "F5B84A"}
        self.assertEqual({recipes[n]["boxes"][1]["color"] for n in ("CoralFanPink", "CoralFanViolet", "CoralFanGold")}, coral)
        self.assertTrue(recipes["GiantClam"]["light"] and any(b.get("neon") and b["color"] == "FFFFFF" for b in recipes["GiantClam"]["boxes"]))   # the pearl glows
        self.assertTrue(recipes["BubbleVent"]["light"])
        self.assertFalse(any(b.get("collide") for b in recipes["BubbleVent"]["boxes"]))
        # every prop note exists, with its spec parts
        for note in ("CoralFan", "KelpStalk", "GiantClam", "BubbleVent", "ShellArch", "Anemone", "SeaStarRock"):
            text = (ROOT / f"docs/vault/07-alien-game/Props/{note}.md").read_text()
            self.assertIn("world: 5", text)
            self.assertIn("parts:", text)
        # the kit's budgets stay the shared ones
        stats = gen()[4]
        self.assertLessEqual(stats["lights"], world.kit["budgets"]["lights"])
        self.assertGreater(stats["scatter"], 250)

    def test_ground_kinds_have_picture_colours_and_no_tile_art(self):
        kit = json.loads((ROOT / "tools/blocky/worlds/kit.json").read_text())
        kinds = kit["kinds"]
        ids = table("BlockTiles")["Ids"]
        for name in ("reefSand", "coralTop", "coralPink", "kelpBed", "trenchRim", "templeFloor", "deepSea", "lagoon", "tidePool"):
            for face in ("top", "side", "body"):
                key = kinds[name][face]
                self.assertTrue(key.startswith("Reef"), (name, key))
                self.assertEqual(ids[key]["id"], 0)                 # colours show, no upload
                self.assertIn(key, table("BlockTiles")["FallbackMaterial"])
        self.assertIn("lagoon", kit["water"])
        self.assertIn("deepSea", kit["water"])

    def test_wiring(self):
        project = json.loads((ROOT / "world5.project.json").read_text())
        props = project["tree"]["Workspace"]["$properties"]
        self.assertEqual(props["Attributes"]["WorldId"]["Float64"], 5)
        self.assertIn("world5.project.json", lint_data.STREAMING_PROJECTS)
        self.assertIs(props["StreamingEnabled"], table("Streaming")["Enabled"][5])
        default = json.loads((ROOT / "default.project.json").read_text())
        self.assertEqual(project["tree"]["ServerScriptService"], default["tree"]["ServerScriptService"])
        source = (ROOT / "src/shared/WorldGrid.luau").read_text()
        self.assertIn("[5] = function", source)
        self.assertIn("data.WorldGen5", source)
        self.assertIn("[5] = Pearlreef", (DATA / "Layouts.luau").read_text())
        layout, genv = table("Pearlreef"), table("WorldGen5")
        self.assertEqual(layout["WorldId"], 5)
        self.assertEqual(genv["World"], 5)
        self.assertEqual(layout["FloorSize"], genv["Count"] * genv["Cell"])
        world = json.loads((ROOT / "tools/blocky/worlds/world5.json").read_text())
        self.assertEqual([layout["Shrine"]["x"], layout["Shrine"]["z"]], world["shrine"])
        corner = math.ceil(genv["Count"] * genv["Cell"] / 2 * math.sqrt(2))
        self.assertLessEqual(corner, table("Streaming")["TargetRadius"])   # loads whole, so streaming stays off
        self.assertIs(table("Streaming")["Enabled"][5], False)

    def test_world_5_is_still_unbuilt_and_nothing_else_requires_it(self):
        row = table("Worlds")[5]
        self.assertIs(row["built"], False)
        self.assertEqual(row["placeId"], 0)
        for path in list((ROOT / "src").rglob("*.luau")) + list((ROOT / "tests").rglob("*.luau")):
            if path.name not in ("WorldGen5.luau", "WorldGrid.luau", "Pearlreef.luau"):
                self.assertNotIn("WorldGen5", path.read_text(encoding="utf-8"), f"{path.relative_to(ROOT)} requires the unbuilt World 5 pilot")

    def test_underwater_daylight_look(self):
        look = table("Lighting")["Worlds"][5]
        c = look["Atmosphere"]["Color"]
        r, g, b = c[1], c[2], c[3]   # the table reader numbers array items from 1
        self.assertTrue(b > r and g > r and g > 150)                   # turquoise haze
        amb = look["OutdoorAmbient"]
        self.assertTrue(all(amb[k] > 100 for k in (1, 2, 3)) and amb[1] < amb[3])
        self.assertGreater(look["SunRays"]["Intensity"], 0.2)          # light shafts
        self.assertEqual(look["Sky"]["StarCount"], 0)
        self.assertGreater(look["Brightness"], 1.5)

    def test_mechanics_are_not_built(self):
        # no tides, current tunnels, bubble-vent boost or reel catch in this change: the data row only
        meadow = (ROOT / "src/server/Services/Meadow.luau").read_text()
        for word in ("Tide", "Reel", "CurrentTube", "BubbleBoost"):
            self.assertNotIn(word, meadow)
        self.assertEqual(table("Worlds")[5]["rule"], "Tides")

    def test_second_look_beacon_rim_coral_and_haze(self):
        world, _, _, _, stats = gen()
        kit = world.kit
        # the beacon is a pearl-shell lantern in the reef palette, not a dark neon post
        beacon = [s for f in world.desc["features"] if f["type"] == "solid" and f.get("kind") == "shellViolet" for s in f["boxes"]]
        self.assertTrue({"shellViolet", "shellPink", "templePearl", "pearlGlow", "lanternAqua"} <= {b["kind"] for b in beacon})
        self.assertNotIn("beaconGlow", kit["kinds"])
        self.assertTrue(kit["recipes"]["PearlLantern"]["light"]["range"] >= 40)
        self.assertTrue(any(p[0] == "PearlLantern" for p in world.props))
        # a rock rim of uneven height with coral on top
        n, h = world.n, world.h
        rim = [h[j * n + i] for j in range(n) for i in range(n) if min(i, j, n - 1 - i, n - 1 - j) < 4]
        self.assertGreaterEqual(max(rim), 10)
        self.assertGreaterEqual(len(set(rim)), 5)
        on_rim = [p for p in world.props if world.K[world.index_at(p[1], p[3])] == "coralRock" and p[0] in ("CoralFanPink", "CoralFanViolet", "CoralFanGold", "TubeCoral", "BrainCoral")]
        self.assertGreaterEqual(len(on_rim), 15)
        # three more coral shapes, placed
        used = {p[0] for p in world.props}
        self.assertTrue({"BrainCoral", "TubeCoral", "TableCoral"} <= used)
        for note in ("BrainCoral", "TubeCoral", "TableCoral", "PearlLantern"):
            self.assertIn("world: 5", (ROOT / f"docs/vault/07-alien-game/Props/{note}.md").read_text())
        self.assertLessEqual(stats["placeholderParts"], kit["budgets"]["placeholderParts"])
        look = table("Lighting")["Worlds"][5]
        self.assertGreaterEqual(look["Atmosphere"]["Density"], 0.6)       # a near, thick haze
        self.assertGreaterEqual(look["Atmosphere"]["Haze"], 4)

    def test_world_5_recipes_live_in_their_own_module(self):
        kit = json.loads((ROOT / "tools/blocky/worlds/kit.json").read_text())
        reef = (DATA / "WorldKitReef.luau").read_text()
        for name in kit["groups"]["Reef"]:
            self.assertIn(f"\t{name} = {{", reef)
        self.assertNotIn("\tGiantClam = {", (DATA / "WorldKit.luau").read_text().split("local GroupOf")[0])


if __name__ == "__main__":
    unittest.main()
