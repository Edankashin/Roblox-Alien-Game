"""World 7 (The Eclipse) pilot: the generated district, its regions and props, the Eclipse recipe group and the preview wiring (project file,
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
NOTES = ("EclipseGate", "EclipseArchway", "CrystalPedestal", "RuneColumn", "PortalShard", "VoidCrystal", "RingRuin", "VoidRoot", "GoldBrazier")
_cache: list = []


def gen():
    if not _cache:
        _cache.append(G.generate(7))
    return _cache[0]


def table(name):
    return lint_data.TableReader().read(DATA / f"{name}.luau")


class Eclipse(unittest.TestCase):
    def test_deterministic_committed_and_checked(self):
        world, caps, bodies, waters, stats = gen()
        self.assertEqual((DATA / "WorldGen7.luau").read_text(), G.emit_world(world, caps, bodies, waters, stats))
        self.assertEqual(G.check_world(world, stats), [])
        for key, cap in world.kit["budgets"].items():
            self.assertLessEqual(stats[key], cap)
        self.assertTrue(200 <= world.size <= 280)

    def test_regions_exist_where_the_picture_puts_them(self):
        world = gen()[0]
        h = lambda x, z: world.height(x, z)
        self.assertEqual(h(0, 0), 0)                                            # the camp at the origin
        self.assertEqual(h(0, 80), 12)                                          # the gate dais, top tier
        tiers = {h(x, 80) for x in range(0, 30, 2)}
        self.assertTrue({4, 8, 12} <= tiers, tiers)                            # three tiers on the way down
        self.assertEqual(h(0, -80), 3)                                          # the final arena floor
        self.assertEqual(world.K[world.index_at(0, -80)], "arenaGlow")         # its glowing core
        self.assertTrue(any(h(math.cos(math.radians(a)) * 33, -80 + math.sin(math.radians(a)) * 33) >= 8 for a in range(0, 360, 10)))   # the broken wall
        self.assertGreaterEqual(h(-72, -14), 9)                                 # the crystal hill
        self.assertGreaterEqual(h(80, -34), 10)                                 # the ruin hill
        self.assertLessEqual(h(-66, 62), -8)                                    # the void pits under the isles
        self.assertLessEqual(h(66, 66), -8)
        self.assertGreaterEqual(max(world.h) - min(world.h), 20)                # strong height variation
        names = {n for n, _, _ in world.desc["landmarks"]}
        self.assertTrue({"EclipseGate", "FinalArena", "CrystalFields", "RuinHill"} <= names)

    def test_every_island_and_region_is_reachable_on_foot(self):
        world = gen()[0]
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for name, x, z in world.desc["landmarks"]:
            self.assertTrue(walk[world.index_at(x, z)], name)
        for s in world.spots:
            self.assertTrue(walk[world.index_at(s["x"], s["z"])], s["id"])
        self.assertEqual(G.float_problems(world), [])
        self.assertEqual(G.traps(world), 0)
        # the ring path: a closed loop round the dais, and the roads
        paths = [f for f in world.desc["features"] if f["type"] == "path"]
        self.assertGreaterEqual(len(paths), 5)
        ring = [p for p in paths if p["pts"][0] == p["pts"][-1]]
        self.assertTrue(any(all(abs(math.hypot(x, z - 80) - 34) < 1 for x, z in r["pts"]) for r in ring))

    def test_floating_isles_hang_in_the_air_and_are_reachable(self):
        world = gen()[0]
        tops = {f["id"]: f["top"] for f in world.floats}
        self.assertEqual(len(tops), 8)
        self.assertTrue(all(8 <= v <= 20 for v in tops.values()), tops)
        for f in world.floats:
            under = [s for s in world.solids[f["solid"] + 1:] if abs((s[0] + s[3]) / 2 - f["x"]) < 0.01 and abs((s[2] + s[5]) / 2 - f["z"]) < 0.01 and s[7] == 0][:3]
            self.assertGreaterEqual(len(under), 3)
            self.assertGreaterEqual(min(s[1] for s in under) - world.top(f["x"], f["z"]), 0)   # air under every isle: over the ground or the pit
        links = [f for f in world.desc["features"] if f["type"] == "link"]
        self.assertGreaterEqual(len(links), 8)

    def test_prop_kit_is_the_picture_kit(self):
        world = gen()[0]
        recipes = world.kit["recipes"]
        self.assertTrue(set(NOTES) <= set(recipes))
        used = {p[0] for p in world.props}
        self.assertTrue(set(NOTES) <= used, set(NOTES) - used)
        gate = [p for p in world.props if p[0] == "EclipseGate"]
        self.assertEqual(len(gate), 1)
        self.assertEqual(gate[0][2], 12)                                         # on the top tier of the dais
        boxes = recipes["EclipseGate"]["boxes"]
        self.assertGreaterEqual(max(b["at"][1] + b["size"][1] / 2 for b in boxes), 24)   # the tallest thing in the district
        self.assertTrue(any(b.get("neon") and b["color"] == "FFD34E" for b in boxes))  # the gold ring
        self.assertTrue(any(b.get("neon") and b["color"] == "E040FF" for b in boxes))  # the magenta glow
        self.assertTrue(recipes["EclipseGate"]["light"])
        self.assertTrue(recipes["GoldBrazier"]["light"])
        self.assertTrue(any(b.get("collide") for b in recipes["PortalShard"]["boxes"]))
        for note in NOTES:
            text = (ROOT / f"docs/vault/07-alien-game/Props/{note}.md").read_text()
            self.assertIn("world: 7", text)
            self.assertIn("parts:", text)
        stats = gen()[4]
        self.assertLessEqual(stats["lights"], world.kit["budgets"]["lights"])

    def test_ground_kinds_are_dark_violet_with_gold_trim_and_no_tile_art(self):
        kit = __import__("world_gen").load_kit()
        kinds, ids = kit["kinds"], table("BlockTiles")["Ids"]
        for name in ("voidGround", "voidRim", "voidStone", "eclipseStone", "daisIvory", "gatePath", "arenaFloor", "arenaGold", "arenaGlow", "islandStone", "islandTrim", "voidDeep", "crystalBed", "voidGlow"):
            for face in ("top", "side", "body"):
                key = kinds[name][face]
                self.assertTrue(key.startswith("Eclipse"), (name, key))
                self.assertEqual(ids[key]["id"], 0)                  # colours show, no upload
                self.assertIn(key, table("BlockTiles")["FallbackMaterial"])
        rgb = lambda c: tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
        r, g, b = rgb(kinds["voidGround"]["color"])
        self.assertTrue(b > r > g and b < 180)                       # dark violet, readable
        r, g, b = rgb(kinds["gatePath"]["color"])
        self.assertTrue(r > 220 and g > 200 and b < r - 10)          # a pale stone path
        r, g, b = rgb(kinds["arenaGold"]["color"])
        self.assertTrue(r > 230 and g > 170 and b < 100)             # gold trim
        self.assertEqual(kinds["arenaGlow"]["material"], "Neon")

    def test_wiring(self):
        project = json.loads((ROOT / "world7.project.json").read_text())
        props = project["tree"]["Workspace"]["$properties"]
        self.assertEqual(props["Attributes"]["WorldId"]["Float64"], 7)
        self.assertIn("world7.project.json", lint_data.STREAMING_PROJECTS)
        self.assertIs(props["StreamingEnabled"], table("Streaming")["Enabled"][7])
        default = json.loads((ROOT / "default.project.json").read_text())
        self.assertEqual(project["tree"]["ServerScriptService"], default["tree"]["ServerScriptService"])
        source = (ROOT / "src/shared/WorldGrid.luau").read_text()
        self.assertIn("[7] = function", source)
        self.assertIn("data.WorldGen7", source)
        self.assertIn("[7] = Eclipse", (DATA / "Layouts.luau").read_text())
        layout, genv = table("Eclipse"), table("WorldGen7")
        self.assertEqual(layout["WorldId"], 7)
        self.assertEqual(genv["World"], 7)
        self.assertEqual(layout["FloorSize"], genv["Count"] * genv["Cell"])
        world = json.loads((ROOT / "tools/blocky/worlds/world7.json").read_text())
        self.assertEqual([layout["Shrine"]["x"], layout["Shrine"]["z"]], world["shrine"])
        corner = math.ceil(genv["Count"] * genv["Cell"] / 2 * math.sqrt(2))
        self.assertLessEqual(corner, table("Streaming")["TargetRadius"])   # loads whole, so streaming stays off
        self.assertIs(table("Streaming")["Enabled"][7], False)

    def test_world_7_is_still_unbuilt_and_nothing_else_requires_it(self):
        row = table("Worlds")[7]
        self.assertIs(row["built"], False)
        self.assertEqual(row["placeId"], 0)
        self.assertEqual(row["fixedClock"], 0)                          # always night, as World 3
        self.assertEqual(row["rule"], "Endgame")
        for path in list((ROOT / "src").rglob("*.luau")) + list((ROOT / "tests").rglob("*.luau")):
            if path.name not in ("WorldGen7.luau", "WorldGrid.luau", "Eclipse.luau", "WorldGrid.spec.luau"):
                self.assertNotIn("WorldGen7", path.read_text(encoding="utf-8"), f"{path.relative_to(ROOT)} requires the unbuilt World 7 pilot")

    def test_night_violet_look(self):
        lighting = table("Lighting")
        look = lighting["Worlds"][7]
        c = look["Atmosphere"]["Color"]
        self.assertTrue(c[3] > c[1] > c[2] - 1 or c[3] > c[2])           # a violet haze (the reader numbers array items from 1)
        night = lighting["WorldConditions"][7]["Night"]
        amb = night["OutdoorAmbient"]
        self.assertTrue(amb[3] > amb[1] > amb[2])                        # a readable violet ambient
        plain = lighting["Conditions"]["Night"]
        for field in ("Ambient", "OutdoorAmbient"):
            for k in (1, 2, 3):
                self.assertGreaterEqual(night[field][k], plain[field][k])   # never darker than the plain Night row
        self.assertGreater(night["Bloom"]["Threshold"], 1.3)             # only the neon glows, the stone keeps its edges (seen 2026-12-16)
        self.assertLess(night["Bloom"]["Intensity"], 0.6)

    def test_mechanics_are_not_built(self):
        # no endgame logic, Nyxling fight or eclipse weather in this change: the data row only
        meadow = (ROOT / "src/server/Services/Meadow.luau").read_text()
        for word in ("Endgame", "Nyxling", "EclipsePhase"):
            self.assertNotIn(word, meadow)
        self.assertEqual(table("Worlds")[7]["rule"], "Endgame")

    def test_world_7_recipes_live_in_their_own_module(self):
        kit = __import__("world_gen").load_kit()
        eclipse = (DATA / "WorldKitEclipse.luau").read_text()
        for name in kit["groups"]["Eclipse"]:
            self.assertIn(f"\t{name} = {{", eclipse)
        self.assertNotIn("\tEclipseGate = {", (DATA / "WorldKit.luau").read_text().split("local GroupOf")[0])
        for path in DATA.glob("*.luau"):
            self.assertLess(len(path.read_text(encoding="utf-8")), 180000, path.name)


if __name__ == "__main__":
    unittest.main()
