"""World 6 (Dreamdrift) pilot: the generated district, its regions and props, the Dream recipe group and the preview wiring (project file,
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
FAMILY = {"SkyCrescent", "SkyStar", "RainbowArc", "LollipopTree", "LollipopTreeB", "CandyCaneArch", "CloudPuff", "MusicBox", "StarLamp", "GumdropRock", "GumdropRockMint", "GumdropRockLilac", "RibbonPost", "MoonSwing"}
NOTES = ("SkyCrescent", "SkyStar", "RainbowArc", "LollipopTree", "CandyCaneArch", "CloudPuff", "MusicBox", "StarLamp", "GumdropRock", "RibbonPost", "MoonSwing")
_cache: list = []


def gen():
    if not _cache:
        _cache.append(G.generate(6))
    return _cache[0]


def table(name):
    return lint_data.TableReader().read(DATA / f"{name}.luau")


class Dreamdrift(unittest.TestCase):
    def test_deterministic_committed_and_checked(self):
        world, caps, bodies, waters, stats = gen()
        self.assertEqual((DATA / "WorldGen6.luau").read_text(), G.emit_world(world, caps, bodies, waters, stats))
        self.assertEqual(G.check_world(world, stats), [])
        for key, cap in world.kit["budgets"].items():
            self.assertLessEqual(stats[key], cap)
        self.assertTrue(200 <= world.size <= 280)

    def test_regions_exist_where_the_picture_puts_them(self):
        world = gen()[0]
        h = lambda x, z: world.height(x, z)
        self.assertEqual(h(0, 0), 0)                                            # the camp at the origin
        self.assertEqual(h(-84, 70), 16)                                        # the candy summit
        cake = {h(x, z) for x in range(-110, -50, 2) for z in range(20, 80, 2)}
        self.assertTrue({4, 8, 12, 16} <= cake, cake)                           # four tiers, 4 studs a step
        self.assertGreaterEqual(len({h(x, 54) for x in range(-110, -50, 2)}), 4)
        self.assertEqual(h(8, -72), 2)                                          # the cloud plaza
        self.assertEqual(h(8, -48), 0)                                          # a cloud pad
        self.assertIsNotNone(world.water[world.index_at(-20, -50)])            # mist between the pads
        self.assertEqual(h(8 + 40, -72), -2)                                    # the sea's outer ring...
        self.assertLessEqual(h(8 + 40, -72), -2)
        self.assertIsNotNone(world.water[world.index_at(24, 66)])   # the mist pool under Moon Isle
        self.assertEqual(h(80, 18), -1)                                         # the music box mound
        self.assertLessEqual(h(80, 18 + 30), -3)                                # in its bowl
        self.assertGreaterEqual(len(world.falls), 3)                            # the candy cascade
        names = {n for n, _, _ in world.desc["landmarks"]}
        self.assertTrue({"CandySummit", "CloudPlaza", "MusicBox"} <= names)

    def test_every_island_and_region_is_reachable_on_foot(self):
        world = gen()[0]
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for name, x, z in world.desc["landmarks"]:
            self.assertTrue(walk[world.index_at(x, z)], name)
        for s in world.spots:
            self.assertTrue(walk[world.index_at(s["x"], s["z"])], s["id"])
        self.assertEqual(G.float_problems(world), [])
        paths = [f for f in world.desc["features"] if f["type"] == "path"]
        self.assertGreaterEqual(len(paths), 5)

    def test_floating_isles_hang_in_the_air_and_are_reachable(self):
        world = gen()[0]
        tops = {f["id"]: f["top"] for f in world.floats}
        self.assertGreaterEqual(len(tops), 7)                                   # three isles and five small cloud isles
        self.assertTrue(all(10 <= v <= 24 for v in tops.values()), tops)
        self.assertEqual((tops["MoonIsle"], tops["SkyGarden"], tops["StarIsle"]), (14, 18, 22))
        for f in world.floats:
            under = [s for s in world.solids[f["solid"] + 1:] if abs((s[0] + s[3]) / 2 - f["x"]) < 0.01 and abs((s[2] + s[5]) / 2 - f["z"]) < 0.01 and s[7] == 0][:5]
            self.assertGreaterEqual(len(under), 3)
            self.assertGreaterEqual(min(s[1] for s in under), 4)                  # air from the lowest tier down to the ground
        self.assertEqual(G.float_problems(world), [])
        links = [f for f in world.desc["features"] if f["type"] == "link"]
        self.assertGreaterEqual(len(links), 8)
        sky = {p[0] for p in world.props}
        self.assertTrue({"RainbowArc", "SkyCrescent", "SkyStar"} <= sky)
        self.assertGreaterEqual(sum(1 for p in world.props if p[0] == "SkyStar"), 6)
        self.assertEqual(sum(1 for p in world.props if p[0] == "RainbowArc"), 2)
        recipes = world.kit["recipes"]
        for name in ("SkyCrescent", "SkyStar"):
            self.assertTrue(any(b.get("neon") or b.get("material") == "Neon" for b in recipes[name]["boxes"]))
        for name in ("SkyCrescent", "SkyStar", "RainbowArc"):
            self.assertFalse(any(b.get("collide") for b in recipes[name]["boxes"]))
        self.assertEqual(len({b["color"] for b in recipes["RainbowArc"]["boxes"] if b["size"][0] > 0}), 8)

    def test_prop_kit_is_the_picture_kit(self):
        world = gen()[0]
        recipes = world.kit["recipes"]
        self.assertTrue(FAMILY <= set(recipes))
        used = {p[0] for p in world.props}
        self.assertTrue(FAMILY <= used, FAMILY - used)
        gum = {recipes[n]["boxes"][0]["color"] for n in ("GumdropRock", "GumdropRockMint", "GumdropRockLilac")}
        self.assertEqual(len(gum), 3)                                           # three colours
        self.assertTrue(recipes["StarLamp"]["light"])
        self.assertTrue(recipes["RibbonPost"]["boxes"])
        self.assertTrue(any(b.get("collide") for b in recipes["CloudPuff"]["boxes"]))
        for note in NOTES:
            text = (ROOT / f"docs/vault/07-alien-game/Props/{note}.md").read_text()
            self.assertIn("world: 6", text)
            self.assertIn("parts:", text)
        stats = gen()[4]
        self.assertLessEqual(stats["lights"], world.kit["budgets"]["lights"])
        self.assertGreater(stats["scatter"], 150)

    def test_ground_kinds_are_pastel_with_no_tile_art(self):
        kit = __import__("world_gen").load_kit()
        kinds = kit["kinds"]
        ids = table("BlockTiles")["Ids"]
        for name in ("cloudGround", "cloudBank", "cloudPuff", "candyPink", "candyMint", "dreamPath", "islandMint", "islandPeach", "boxPlum", "boxGold", "dreamLav", "noteGlow", "cloudMist", "candyFall"):
            for face in ("top", "side", "body"):
                key = kinds[name][face]
                self.assertTrue(key.startswith("Dream"), (name, key))
                self.assertEqual(ids[key]["id"], 0)                 # colours show, no upload
                self.assertIn(key, table("BlockTiles")["FallbackMaterial"])
        for name in ("cloudGround", "candyPink", "candyMint", "cloudPink"):
            c = kinds[name]["color"]
            r, g, b = (int(c[i:i + 2], 16) for i in (0, 2, 4))
            self.assertGreaterEqual(min(r, g, b), 150, name)        # light, pastel tops
        # round 2: regions read apart from above: a mid lavender floor, white-pink pads, a deep violet-blue mist bed, cream-gold paths, a deep violet hollow
        lum = lambda c: sum(int(c[i:i + 2], 16) for i in (0, 2, 4)) / 3
        self.assertGreater(lum(kinds["cloudGround"]["color"]), 195)   # the board walks on lilac cloud
        self.assertGreater(lum(kinds["cloudPuff"]["color"]), 225)
        self.assertLess(lum(kinds["cloudBed"]["color"]), lum(kinds["cloudGround"]["color"]) - 20)
        self.assertLess(lum(kinds["boxPlum"]["color"]), 160)
        pr, pg, pb = (int(kinds["dreamPath"]["color"][i:i + 2], 16) for i in (0, 2, 4))
        self.assertTrue(pr > pb + 50 and pg > pb + 40)                          # warm cream-gold
        self.assertIn("islandGrass", kinds)                                     # the board's isles are green over brown-violet rock
        for name in ("islandMint", "islandPeach"):
            self.assertNotEqual(kinds[name]["sideColor"], kinds[name]["color"])      # candy-striped sides
        self.assertIn("cloudMist", kit["water"])
        self.assertIn("candyFall", kit["water"])

    def test_wiring(self):
        project = json.loads((ROOT / "world6.project.json").read_text())
        props = project["tree"]["Workspace"]["$properties"]
        self.assertEqual(props["Attributes"]["WorldId"]["Float64"], 6)
        self.assertIn("world6.project.json", lint_data.STREAMING_PROJECTS)
        self.assertIs(props["StreamingEnabled"], table("Streaming")["Enabled"][6])
        default = json.loads((ROOT / "default.project.json").read_text())
        self.assertEqual(project["tree"]["ServerScriptService"], default["tree"]["ServerScriptService"])
        source = (ROOT / "src/shared/WorldGrid.luau").read_text()
        self.assertIn("[6] = function", source)
        self.assertIn("data.WorldGen6", source)
        self.assertIn("[6] = Dreamdrift", (DATA / "Layouts.luau").read_text())
        layout, genv = table("Dreamdrift"), table("WorldGen6")
        self.assertEqual(layout["WorldId"], 6)
        self.assertEqual(genv["World"], 6)
        self.assertEqual(layout["FloorSize"], genv["Count"] * genv["Cell"])
        world = json.loads((ROOT / "tools/blocky/worlds/world6.json").read_text())
        self.assertEqual([layout["Shrine"]["x"], layout["Shrine"]["z"]], world["shrine"])
        corner = math.ceil(genv["Count"] * genv["Cell"] / 2 * math.sqrt(2))
        self.assertLessEqual(corner, table("Streaming")["TargetRadius"])   # loads whole, so streaming stays off
        self.assertIs(table("Streaming")["Enabled"][6], False)

    def test_world_6_is_still_unbuilt_and_nothing_else_requires_it(self):
        row = table("Worlds")[6]
        self.assertIs(row["built"], False)
        self.assertEqual(row["placeId"], 0)
        for path in list((ROOT / "src").rglob("*.luau")) + list((ROOT / "tests").rglob("*.luau")):
            if path.name not in ("WorldGen6.luau", "WorldGrid.luau", "Dreamdrift.luau"):
                self.assertNotIn("WorldGen6", path.read_text(encoding="utf-8"), f"{path.relative_to(ROOT)} requires the unbuilt World 6 pilot")

    def test_pastel_dusk_look(self):
        look = table("Lighting")["Worlds"][6]
        c = look["Atmosphere"]["Color"]
        r, g, b = c[1], c[2], c[3]   # the table reader numbers array items from 1
        self.assertTrue(b > r > g)                                      # a periwinkle haze
        self.assertLess(look["Brightness"], 1.6)                        # eased in round 2: the floor no longer bleaches
        self.assertLess(look["Bloom"]["Intensity"], 0.9)
        amb = look["OutdoorAmbient"]
        self.assertTrue(amb[3] > amb[2] and amb[1] > amb[2])            # lavender ambient
        self.assertGreater(look["Bloom"]["Intensity"], 0.2)             # gentle glow
        self.assertGreater(look["Brightness"], 0.7)

    def test_mechanics_are_not_built(self):
        # no gravity flip, cloud bounce pad, musical puzzle or glider in this change: the data row only
        meadow = (ROOT / "src/server/Services/Meadow.luau").read_text()
        for word in ("GravityFlip", "Gravity", "BouncePad", "Glider"):
            self.assertNotIn(word, meadow)
        self.assertEqual(table("Worlds")[6]["rule"], "GravityFlip")

    def test_world_6_recipes_live_in_their_own_module(self):
        kit = __import__("world_gen").load_kit()
        dream = (DATA / "WorldKitDream.luau").read_text()
        for name in kit["groups"]["Dream"]:
            self.assertIn(f"\t{name} = {{", dream)
        self.assertNotIn("\tMusicBox = {", (DATA / "WorldKit.luau").read_text().split("local GroupOf")[0])
        for path in DATA.glob("*.luau"):
            self.assertLess(len(path.read_text(encoding="utf-8")), 180000, path.name)


if __name__ == "__main__":
    unittest.main()
