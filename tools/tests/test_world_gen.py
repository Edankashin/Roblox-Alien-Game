"""Tests for tools/blocky/world_gen.py, the block-cell world generator (docs/vault/06-art-pipelines/World-Gen.md).

Standard library only (./tools/test.sh runs it). The generation is deterministic and the committed Luau matches it; the greedy merge
covers every column with exactly its own cap and only ever runs a part under a column where it is hidden in the ground; paths never
step more than one stud; the shrine, the landmarks and every spot not marked `jump` are reachable on foot from the camp and no column
is a trap; the counts stay under the kit's budget; the props, kinds and the layout's shrine agree with the data the game reads.
"""
from __future__ import annotations

import importlib.util
import math
import pathlib
import re
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
_G = importlib.util.spec_from_file_location("world_gen", ROOT / "tools/blocky/world_gen.py")
G = importlib.util.module_from_spec(_G)
_G.loader.exec_module(G)  # type: ignore[union-attr]

WORLDS = (1, 2)
_cache: dict = {}


def gen(wid):
    if wid not in _cache:
        _cache[wid] = G.generate(wid)
    return _cache[wid]


class Noise(unittest.TestCase):
    def test_value_noise_is_deterministic_and_bounded(self):
        for x, z in ((0.0, 0.0), (3.7, -2.2), (101.5, 44.25)):
            a = G.vnoise(x, z, 7)
            self.assertEqual(a, G.vnoise(x, z, 7))
            self.assertTrue(0.0 <= a < 1.0)
        self.assertNotEqual(G.vnoise(1.5, 1.5, 1), G.vnoise(1.5, 1.5, 2))

    def test_rng_is_deterministic(self):
        a, b = G.Rng(5), G.Rng(5)
        self.assertEqual([a.next() for _ in range(10)], [b.next() for _ in range(10)])

    def test_shapes(self):
        self.assertAlmostEqual(G.shape_distance({"type": "circle", "x": 0, "z": 0, "r": 10}, 13, 0), 3.0)
        self.assertLess(G.shape_distance({"type": "rect", "x0": -2, "z0": -2, "x1": 2, "z1": 2}, 0, 0), 0)
        self.assertAlmostEqual(G.shape_distance({"type": "rect", "x0": -2, "z0": -2, "x1": 2, "z1": 2}, 5, 6), 5.0)
        self.assertLess(G.shape_distance({"type": "poly", "pts": [[0, 0], [10, 0], [0, 10]]}, 2, 2), 0)


class Merge(unittest.TestCase):
    def test_merge_covers_each_cell_once_inside_chunks(self):
        n, chunk = 12, 5
        cells = {j * n + i for j in range(n) for i in range(n) if (i * 7 + j * 3) % 5 != 0}
        rects = G.merge_cells(cells, n, chunk)
        seen = []
        for i, j, w, d in rects:
            self.assertEqual(i // chunk, (i + w - 1) // chunk)
            self.assertEqual(j // chunk, (j + d - 1) // chunk)
            seen += [(j + b) * n + i + a for b in range(d) for a in range(w)]
        self.assertEqual(sorted(seen), sorted(cells))

    def test_free_cells_join_rectangles_without_double_cover(self):
        n = 6
        cells = {j * n + i for j in range(n) for i in range(n) if i != 2}
        free = {j * n + 2 for j in range(n)}
        with_free = G.merge_cells(cells, n, 6, free)
        without = G.merge_cells(cells, n, 6)
        self.assertLess(len(with_free), len(without))
        covered = [(j + b) * n + i + a for i, j, w, d in with_free for b in range(d) for a in range(w)]
        self.assertEqual(sorted(c for c in covered if c in cells), sorted(cells))


class Worlds(unittest.TestCase):
    def test_deterministic_and_committed(self):
        for wid in WORLDS:
            world, caps, bodies, waters, stats = gen(wid)
            again = G.generate(wid)
            self.assertEqual(caps, again[1])
            self.assertEqual(world.props, again[0].props)
            committed = (ROOT / f"src/shared/data/WorldGen{wid}.luau").read_text()
            self.assertEqual(committed, G.emit_world(world, caps, bodies, waters, stats), "run python3 -I tools/blocky/world_gen.py")
        kit = G.load_kit()
        for name, text in G.emit_kit(kit).items():
            self.assertEqual((ROOT / "src/shared/data" / name).read_text(), text, name)

    def test_checks_pass(self):
        for wid in WORLDS:
            world, caps, bodies, waters, stats = gen(wid)
            self.assertEqual(G.check_world(world, stats), [])

    def test_caps_give_every_column_its_height_and_hide_the_rest(self):
        for wid in WORLDS:
            world, caps, bodies, waters, stats = gen(wid)
            n, h = world.n, world.h
            best = [None] * (n * n)
            for i, j, w, d, top, kind, mask in caps:
                for b in range(d):
                    for a in range(w):
                        c = (j + b) * n + i + a
                        if h[c] == top and world.K[c] == kind:
                            self.assertIsNone(best[c], "a column covered twice by its own cap")
                            best[c] = top
                        else:
                            # a cap under a higher column: every neighbour of that column reaches the cap's top
                            self.assertGreater(h[c], top)
                            ci, cj = c % n, c // n
                            for ii, jj in ((ci + 1, cj), (ci - 1, cj), (ci, cj + 1), (ci, cj - 1)):
                                if 0 <= ii < n and 0 <= jj < n:
                                    self.assertGreaterEqual(h[jj * n + ii], top)
            self.assertNotIn(None, best)

    def test_paths_step_one_stud_at_most(self):
        for wid in WORLDS:
            world = gen(wid)[0]
            n = world.n
            for c in world.path_cells:
                i, j = c % n, c // n
                for ii, jj in ((i + 1, j), (i, j + 1)):
                    nb = jj * n + ii
                    if nb in world.path_cells:
                        self.assertLessEqual(abs(world.h[c] - world.h[nb]), 1)

    def test_the_camp_is_flat_at_the_old_floor_top(self):
        for wid in WORLDS:
            world = gen(wid)[0]
            for x in range(-30, 31, 6):
                for z in range(-30, 31, 6):
                    if x * x + z * z <= 30 * 30:
                        self.assertEqual(world.h[world.index_at(x, z)], 0)

    def test_the_layout_shrine_matches_the_description(self):
        names = {1: "Meadow", 2: "Frostbyte"}
        for wid in WORLDS:
            world = gen(wid)[0]
            text = (ROOT / f"src/shared/data/{names[wid]}.luau").read_text()
            m = re.search(r"Shrine = \{ x = (-?\d+), z = (-?\d+)", text)
            self.assertIsNotNone(m)
            self.assertEqual([int(m.group(1)), int(m.group(2))], world.desc["shrine"])
            for name, x, z in world.desc["landmarks"]:
                if f'name = "{name}"' in text:
                    self.assertRegex(text, r'name = "%s", x = %d, z = %d' % (name, x, z))

    def test_props_have_recipes_and_stand_on_the_ground(self):
        for wid in WORLDS:
            world = gen(wid)[0]
            for name, x, y, z, yaw, scale in world.props:
                self.assertIn(name, world.kit["recipes"])
                self.assertTrue(-200 < x < 200 and -200 < z < 200)
                self.assertTrue(0.5 <= scale <= (3 if name.startswith("Sky") else 2))

    def test_the_camp_is_a_deck_with_a_kerb_and_keeps_its_gameplay_clear(self):
        """The camp deck (Services/Meadow draws no round pad over it) is CampPadThickness at the origin and off the grid (walk 0), so
        SurfaceAt stays the floor top; the stations, the ship's hull, the spawn pad and the peddler's landing spot stay free of props."""
        camp = (ROOT / "src/shared/data/Camp.luau").read_text(encoding="utf-8")
        peddler = re.search(r"PeddlerOffset = Vector3.new\((-?[\d.]+), (-?[\d.]+), (-?[\d.]+)\)", camp)
        keep = [(-17, 6, 3.5), (17, 6, 3.5), (0, 19, 2), (0, 0, 4.5), (float(peddler[1]), float(peddler[3]), 4.5)]
        for wid in WORLDS:
            world = gen(wid)[0]
            thick = float(re.search(r"CampPadThickness = ([\d.]+)", (ROOT / "src/shared/data" / ("Meadow.luau" if wid == 1 else "Frostbyte.luau"))
                                    .read_text(encoding="utf-8"))[1])
            decks = [s for s in world.solids if s[0] < 0 < s[3] and s[2] < 0 < s[5] and s[1] <= 0 and abs(s[4] - thick) < 0.01]
            self.assertEqual(len(decks), 1)
            self.assertEqual(decks[0][7], 0)
            self.assertGreaterEqual(sum(1 for s in world.solids if abs(s[0]) <= 14 and abs(s[3]) <= 14 and abs(s[2]) <= 14 and abs(s[5]) <= 14) - 1, 8)
            for name, x, y, z, yaw, scale in world.props:
                for kx, kz, r in keep:
                    if name == "CampAwning":   # a roof over the station: only its posts stand on the ground, 4.6 and 3.6 studs out
                        for px, pz in ((-4.6, -3.6), (4.6, -3.6), (-4.6, 3.6), (4.6, 3.6)):
                            self.assertGreater((x + px - kx) ** 2 + (z + pz - kz) ** 2, r * r)
                        continue
                    self.assertGreater((x - kx) ** 2 + (z - kz) ** 2, r * r, f"world {wid}: {name} at ({x}, {z}) crowds ({kx}, {kz})")
                self.assertFalse(-6 < x < 6 and -30 < z < -10, f"world {wid}: {name} at ({x}, {z}) is under the ship's hull")
            arms = ("SignArmHigh", "SignArmMid", "SignArmLow") if wid == 1 else ("IceSignArmHigh", "IceSignArmMid", "IceSignArmLow")
            self.assertTrue({"SightPost", "CampCrate", "CampFlag", *arms} <= {p[0] for p in world.props})

    def test_every_world_has_its_exploration(self):
        want = {1: {"Lookout", "WaterfallNook", "MoonPool", "GlowcapGrove", "CrystalGrotto"},
                2: {"AuroraRidge", "FrozenFallNook", "CrystalHall", "HotSpring", "LakeIsle"}}
        for wid in WORLDS:
            world = gen(wid)[0]
            self.assertTrue(want[wid] <= {s["id"] for s in world.spots})
            for s in world.spots:
                self.assertGreaterEqual(s["luck"], 1)
        self.assertGreaterEqual(len(gen(1)[0].falls), 1)


class CampGround(unittest.TestCase):
    """Every world: nothing stands in the stations' worker rows, on the ship's pad, on the Peddler's spot or in the spawn view."""

    def test_the_lanes_are_clear_in_every_world(self):
        for wid in range(8):
            world = gen(wid)[0]
            self.assertEqual([p[:4] for p in world.props if p[0] not in G.CAMP_KEEP and G.camp_hit(world.kit, p)], [], wid)

    def test_a_lamp_in_a_worker_row_is_caught(self):
        kit = gen(6)[0].kit
        self.assertEqual(G.camp_hit(kit, ("StarLamp", -17, 0.0, 12, 0.0, 1.0)), "Gather")
        self.assertIsNone(G.camp_hit(kit, ("StarLamp", -11.5, 0.0, 14, 0.0, 1.0)))


class VerdantCascade(unittest.TestCase):
    """B64's terrain pass, a cliff face (2026-12-03): the high ground (30 studs) runs 60 studs along the east face of World 1's plateau north of
    the river (x -102 to -74, z 118 to 178), stepping down in terraces (22, 15) to the north and the south; the stream on top (29.75) drops one
    18-stud fall at (-74, 148) into a large pool (11.75), then two smaller pools (7.75, 3.75) and the river (-0.25) by the pond. Camera about
    (-40, 24, 148) looking west. The faces are VerdantRock under a grass lip, a two-leg switchback ramp climbs it on foot, everything is still reachable."""

    def test_a_cliff_face_not_a_tower(self):
        world = gen(1)[0]
        high = [z for z in range(100, 200, 2) if world.height(-90, z) >= 29]
        self.assertGreaterEqual(max(high) - min(high) + 2, 60)
        self.assertTrue(all(world.height(-100, z) >= 29 for z in range(120, 176, 2)))      # and 28 studs deep
        for z in (116, 180):
            self.assertIn(world.height(-90, z), (22, 21, 20, 23))      # the first terrace on each side
        self.assertTrue(any(world.height(-90, z) in (15, 14, 16) for z in (111, 186)))

    def test_the_face_is_broken_up_ledges_vines_and_a_ring_of_rocks(self):
        world = gen(1)[0]
        # the wall steps in and out: at least four different east edges along the 60 studs, none more than 4 studs off the fall's line
        edges = []
        for z in range(120, 178, 2):
            x = -78
            while world.height(x + 2, z) >= 29:
                x += 2
            edges.append(x)
        self.assertGreaterEqual(len(set(edges)), 4)
        self.assertLessEqual(max(edges) - min(edges), 8)
        rim = {world.height(-78, z) for z in range(120, 178, 2)}
        self.assertTrue(rim >= {29, 30, 31})          # the rim rises and falls by 1 to 2 studs
        ledges = {world.height(x, z) for x, z in ((-74, 127), (-70, 134), (-74, 159), (-70, 166))}
        self.assertEqual(len(ledges), 4)
        for x, z in ((-74, 127), (-70, 134), (-74, 159), (-70, 166)):
            self.assertEqual(world.K[world.index_at(x, z)], "cliff")      # grass-topped
        vines = [p for p in world.props if p[0] == "HangingVine"]
        self.assertTrue(10 <= len(vines) <= 14)
        self.assertTrue(all(0.5 <= p[5] <= 1.5 and 29 <= p[2] + 7 * p[5] <= 31 for p in vines))
        self.assertTrue(any(abs(p[3] - 148) < 8 for p in vines))       # some beside the fall
        self.assertTrue(all(not b.get("collide") for b in world.kit["recipes"]["HangingVine"]["boxes"]))
        ring = [p for p in world.props if p[0] in ("MeadowRock", "MeadowRockB", "Boulder") and -76 < p[1] < -60 and 140 < p[3] < 156]
        self.assertTrue(4 <= len(ring) <= 6)
        self.assertEqual(sum(1 for p in world.props if p[0] == "GlowBulb" and -80 < p[1] < -74 and 140 < p[3] < 156), 2)
        self.assertGreaterEqual(sum(1 for p in world.props if p[0] == "LilyPad" and p[2] == 11.75), 3)
        out = gen(1)
        world, stats = out[0], out[4]
        caps = G.world_budgets(world.desc, world.kit)   # Verdant's raised trial caps (world1.json `budgets`)
        self.assertLessEqual(stats["groundParts"], caps["groundParts"])
        self.assertLessEqual(stats["scatter"], caps["scatter"])

    def test_only_a_world_s_own_budgets_raise_its_caps(self):
        kit = {"budgets": {"groundParts": 5300, "scatter": 1100}}
        self.assertEqual(G.world_budgets({}, kit), {"groundParts": 5300, "scatter": 1100})
        self.assertEqual(G.world_budgets({"budgets": {"scatter": 1430}}, kit), {"groundParts": 5300, "scatter": 1430})

    def test_the_rise_the_pools_and_the_falls(self):
        world = gen(1)[0]
        self.assertEqual(world.height(-90, 160), 30)
        self.assertEqual(world.K[world.index_at(-90, 160)], "verdantCliff")
        levels = sorted({world.water[world.index_at(x, 148)] for x in (-90, -68, -58, -52)}, reverse=True)
        self.assertEqual(levels, [29.75, 11.75, 7.75, 3.75])
        falls = [f for f in world.falls if -80 < f[0] < -45 and f[1] > 130]
        self.assertEqual(sorted((f[3], f[4]) for f in falls), [(-0.25, 3.75), (3.75, 7.75), (7.75, 11.75), (11.75, 29.75)])
        tall = max(falls, key=lambda f: f[4] - f[3])
        self.assertTrue(16 <= tall[4] - tall[3] <= 20)
        big = sum(1 for x in range(-74, -62, 2) for z in range(142, 154, 2) if world.water[world.index_at(x, z)] == 11.75)
        self.assertGreaterEqual(big, 20)
        self.assertTrue(any(p[0] == "LilyPad" and p[2] in (11.75, 7.75, 3.75) for p in world.props))
        cliff = world.kit["kinds"]["verdantCliff"]   # rock faces, a grass lip on every terrace (board 01)
        self.assertEqual((cliff["body"], cliff["side"]), ("VerdantRock", "VerdantGrassSide"))

    def test_the_top_is_climbed_by_a_ramp_on_foot_and_the_fringe_is_planted(self):
        world = gen(1)[0]
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for x, z in ((-90, 125), (-90, 170), (-100, 125), (-124, 122), (-66, 148), (-90, 180)):
            self.assertTrue(walk[world.index_at(x, z)], (x, z))
        self.assertEqual(G.check_world(world, gen(1)[4]), [])
        edge = [p for p in world.props if p[0] in ("SpiralFern", "Bush", "VineArch") and -112 < p[1] < -72 and 110 < p[3] < 180]
        self.assertGreaterEqual(len(edge), 6)
        self.assertLessEqual(gen(1)[4]["scatter"], world.kit["budgets"]["scatter"])

    def test_verdant_owns_its_rock_dirt_and_water_tiles(self):
        kinds = gen(1)[0].kit["kinds"]
        for kind in ("stone", "cave", "cliff", "verdantCliff", "water", "path", "grass"):
            faces = {kinds[kind][f] for f in ("top", "side", "body")}
            self.assertFalse(faces & {"Rock", "Dirt", "Water"}, kind)
        self.assertEqual(kinds["water"]["top"], "VerdantWater")


class FrostbyteCliffs(unittest.TestCase):
    """The Frostbyte terrain pass (2026-12-03, toward 02_Frostbyte.jpg): a 44-stud-wide glacier face (x -150 to -104, face about z 100,
    rim 31 to 35, 25 studs above the packed plateau) cut into uneven columns, a frozen fall at (-126, 100) into a frozen pool, four
    snow-topped ledges, crystals on the rim, ledges, lake and cave mouth, a glowing arch at the Ice Cave mouth, vents in the Geyser Field."""

    def test_the_face_is_uneven_columns_with_ledges(self):
        world = gen(2)[0]
        rims = {world.height(x, 116) for x in range(-148, -104, 2)}
        self.assertTrue(len(rims) >= 5 and max(rims) - min(rims) <= 5 and 25 <= max(rims) - 10 <= 35)
        faces = set()
        for x in range(-148, -106, 2):
            z = 94
            while world.height(x, z + 2) < 30 and z < 130:
                z += 2
            faces.add(z)
        self.assertGreaterEqual(len(faces), 4)
        for x, z in ((-146, 102), (-134, 101), (-118, 100), (-108, 101)):
            self.assertEqual(world.K[world.index_at(x, z)], "snow")      # four snow-topped ledges
            self.assertTrue(12 <= world.height(x, z) <= 28)
        self.assertEqual(world.kit["kinds"]["crystalCliff"]["side"], "Rock")

    def test_the_frozen_fall_and_pool(self):
        world = gen(2)[0]
        falls = [f for f in world.falls if f[0] < -100]
        self.assertEqual(len(falls), 1)
        self.assertEqual(falls[0][6], "iceFall")
        self.assertTrue(24 <= falls[0][4] - falls[0][3] <= 26)
        self.assertEqual(world.K[world.index_at(-126, 91)], "frozen")
        self.assertIsNone(world.water[world.index_at(-126, 91)])
        self.assertTrue(world.kit["water"]["iceFall"]["neon"])

    def test_it_is_climbed_on_foot_and_the_world_is_unchanged_where_it_matters(self):
        world, _, _, _, stats = gen(2)
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for x, z in ((-126, 120), (-140, 110)):
            self.assertTrue(walk[world.index_at(x, z)], (x, z))
        hop = G.reach(world, (0.0, 0.0), G.JUMP)
        self.assertTrue(hop[world.index_at(-108, 108)])
        self.assertEqual(G.check_world(world, stats), [])
        for key, cap in world.kit["budgets"].items():
            self.assertLessEqual(stats[key], cap, key)

    def test_crystals_arch_vents_and_pines(self):
        world = gen(2)[0]
        crystals = [p for p in world.props if p[0] in ("CrystalCluster", "CrystalClusterS", "CrystalBig", "CrystalBigCyan")]
        self.assertTrue(24 <= len(crystals) <= 60)
        self.assertTrue(sum(1 for p in crystals if -152 < p[1] < -104 and 98 < p[3] < 114) >= 7)      # rim and ledges
        self.assertTrue(any(p[1] > 20 and p[3] < -60 for p in crystals))      # the lake
        self.assertTrue(any(-100 < p[1] < -70 and -100 < p[3] < -70 for p in crystals))      # the cave mouth
        recipes = world.kit["recipes"]
        self.assertIn("light", recipes["CrystalCluster"])
        self.assertNotIn("light", recipes["CrystalClusterS"])
        colours = {b["color"] for r in ("CrystalCluster", "CrystalClusterS") for b in recipes[r]["boxes"]}
        self.assertTrue({"8A58DC", "9A8CFF", "96D8F6"} <= colours)
        arch = [p for p in world.props if p[0] == "IceArch"]
        self.assertEqual(len(arch), 2)      # the cave mouth, and the one under the near cliff that camp sees
        self.assertTrue(any(b.get("neon") and b["color"] == "7FE3FF" for b in recipes["IceArch"]["boxes"]))
        self.assertTrue(4 <= sum(1 for p in world.props if p[0] == "GeyserVent") <= 6)
        self.assertTrue(any(b["material"] == "Neon" and b["color"] == "FFB347" for b in recipes["GeyserVent"]["boxes"]))
        self.assertGreaterEqual(sum(1 for p in world.props if p[0] == "CrystalPine"), 20)
        self.assertTrue(any(b["color"] == "F4F8FF" for b in recipes["CrystalPine"]["boxes"]))
        floes = [1 for x in range(30, 110, 2) for z in range(-105, -65, 2) if world.K[world.index_at(x, z)] == "ice" and world.height(x, z) == 0]
        self.assertGreaterEqual(len(floes), 20)      # ice floes: low caps on the frozen lake


class NeonNexusPilot(unittest.TestCase):
    """World 3, Neon Nexus: the pilot district (world3.json). Checked like the other worlds (committed Luau, budgets, reach, no traps) plus its
    keepClear, its rooftop parkour (gaps and climbs a jump clears) and that it is still not a playable place."""

    def test_deterministic_and_committed(self):
        world, caps, bodies, waters, stats = gen(3)
        again = G.generate(3)
        self.assertEqual(caps, again[1])
        self.assertEqual(world.props, again[0].props)
        self.assertEqual((ROOT / "src/shared/data/WorldGen3.luau").read_text(), G.emit_world(world, caps, bodies, waters, stats))

    def test_checks_pass_and_it_is_a_quarter_world(self):
        world, caps, bodies, waters, stats = gen(3)
        self.assertEqual(G.check_world(world, stats), [])
        self.assertLessEqual(world.size * world.size * 4, gen(1)[0].size * gen(1)[0].size + 1)
        for key, cap in world.kit["budgets"].items():
            self.assertLessEqual(stats[key], cap)

    def test_props_are_known_stand_on_the_ground_and_keep_clear(self):
        world = gen(3)[0]
        half = world.size / 2
        for name, x, y, z, yaw, scale in world.props:
            self.assertIn(name, world.kit["recipes"])
            self.assertTrue(-half < x < half and -half < z < half)
            self.assertTrue(0.5 <= scale <= (3 if name.startswith("Sky") else 2))
        loose = {"ServerTower", "CityBlock", "NeonConduit", "GardenPod", "HoloPlant", "RooftopLedge", "HoverStop", "DataSpire", "PowerNode", "HoverRail", "HoverPylon", "LiftPad"}
        self.assertTrue(loose <= {p[0] for p in world.props})
        for p in world.props:
            if p[0] == "HoloPlant":     # a scattered plant never stands where a keepClear circle says nothing may
                for kx, kz, r in world.desc["keepClear"]:
                    self.assertGreater((p[1] - kx) ** 2 + (p[3] - kz) ** 2, r * r)
        self.assertEqual({k for k in world.K}, {k for k in world.K if k in world.kit["kinds"]})

    def test_the_rooftop_parkour_is_jumpable(self):
        world = gen(3)[0]
        routes = world.desc["parkour"]
        self.assertTrue(routes)
        for route in routes:
            self.assertTrue(6 <= len(route["steps"]) <= 10)
        self.assertEqual(G.parkour_problems(world), [])

    def test_a_broken_route_is_caught(self):
        world = G.generate(3)[0]
        steps = world.desc["parkour"][0]["steps"]
        n, x, z = steps[3]
        moved = [i for i, p in enumerate(world.props) if p[0] == n and abs(p[1] - x) < 0.01 and abs(p[3] - z) < 0.01][0]
        p = world.props[moved]
        world.props[moved] = (p[0], p[1] + 9.0, p[2], p[3], p[4], p[5])
        self.assertTrue(G.parkour_problems(world))
        world.props[moved] = (p[0], p[1], p[2] + 9.0, p[3], p[4], p[5])
        steps[3] = [n, x, z]
        self.assertTrue(G.parkour_problems(world))

    def test_the_hover_ring_is_raised_closed_has_four_reachable_stops_and_leaves_the_ground_free(self):
        world = gen(3)[0]
        ring = world.desc["ring"]
        self.assertEqual(ring["pts"][0], ring["pts"][-1])
        self.assertEqual(len(ring["stops"]), 4)
        self.assertGreaterEqual(ring["height"], 12)
        self.assertLessEqual(ring["height"], 14)
        rails = [p for p in world.props if p[0] == "HoverRail"]
        self.assertEqual(len(rails), 66)
        self.assertTrue(all(abs(p[2] - ring["height"]) < 0.01 for p in rails))
        walk = G.reach(world, (0.0, 0.0), G.WALK)
        for name, x, z, *_ in ring["stops"]:
            self.assertTrue(walk[world.index_at(x, z)], f"{name} at ({x}, {z}) is not reachable on foot")
            self.assertEqual(world.height(x, z), ring["height"])
        self.assertEqual(G.ring_problems(world), [])

    def test_a_blocked_ring_is_caught(self):
        world = G.generate(3)[0]
        world.props.append(("DataSpire", 20.0, 0.0, 80.0, 0.0, 1.0))      # a tower standing across the beam
        self.assertTrue(G.ring_problems(world))
        world = G.generate(3)[0]
        world.desc["ring"]["stops"] = world.desc["ring"]["stops"][:3]
        self.assertTrue(G.ring_problems(world))

    def test_the_undercity_is_a_lower_level_walked_to_by_ramps(self):
        world = gen(3)[0]
        u = world.desc["undercity"]
        self.assertEqual(world.height(*u["lift"]), u["floor"])
        self.assertLess(u["floor"], -4)
        self.assertGreaterEqual(len(u["ramps"]), 2)
        out = G.reach(world, tuple(u["lift"]), G.WALK)       # up one stud a step: only the ramps lead out
        for rx, rz in u["ramps"]:
            self.assertEqual(world.height(rx, rz), 0)
            self.assertTrue(out[world.index_at(rx, rz)])
        self.assertTrue(out[world.index_at(0.0, 0.0)])
        self.assertEqual(G.undercity_problems(world), [])
        broken = G.generate(3)[0]
        broken.desc["undercity"]["ramps"] = [u["ramps"][0]]
        self.assertTrue(G.undercity_problems(broken))

    def test_every_power_node_has_a_named_closed_shortcut_and_the_route_end_is_a_quest_step(self):
        world = gen(3)[0]
        nodes = {(p[1], p[3]) for p in world.props if p[0] == "PowerNode"}
        self.assertEqual(len(nodes), 4)
        self.assertEqual({tuple(s["node"]) for s in world.desc["shortcuts"]}, nodes)
        for s in world.desc["shortcuts"]:
            self.assertEqual(s["state"], "closed")
            self.assertFalse(any(p[0] == s["prop"] and abs(p[1] - s["x"]) < 0.5 and abs(p[3] - s["z"]) < 0.5 for p in world.props))
        self.assertEqual(G.shortcut_problems(world), [])
        x, z, y = G.quest_point(world, world.desc["questSteps"][0])
        self.assertEqual([x, z], world.desc["parkour"][0]["steps"][-1][1:])
        self.assertIn(["HoverboardQuestStep", x, z], world.desc["landmarks"])
        luau = (ROOT / "src/shared/data/WorldGen3.luau").read_text()
        self.assertIn("Shortcuts = {", luau)
        self.assertIn('id = "HoverboardQuestStep"', luau)
        broken = G.generate(3)[0]
        broken.desc["shortcuts"].pop()
        self.assertTrue(G.shortcut_problems(broken))

    def test_it_is_not_reachable_by_players_yet(self):
        worlds = (ROOT / "src/shared/data/Worlds.luau").read_text()
        self.assertRegex(worlds, r"\[3\] = \{ id = 3, name = \"Neon Nexus\".*built = false")
        # the preview wiring (2026-12-03): only the grid loader and the layout's comment name it, and the world's own project file
        # (world3.project.json) is the only place that runs it; built = false keeps players and the species lint out
        for path in list((ROOT / "src").rglob("*.luau")) + list((ROOT / "tests").rglob("*.luau")):
            if path.name not in ("WorldGen3.luau", "WorldGrid.luau", "NeonNexus.luau", "HoverTrainMath.spec.luau", "ShortcutMath.spec.luau"):
                self.assertNotIn("WorldGen3", path.read_text(encoding="utf-8"), f"{path.relative_to(ROOT)} requires the unbuilt World 3 pilot")


class VerdantR19(unittest.TestCase):
    """Round 19A: the larger Verdant ground (tools/blocky/worlds/world1_r19.json -> data/WorldGen1R19 and WorldGen1R19Rows). The production
    World 1 stays byte-identical; the variant grows outward, has the habitats the spawner reads, and no empty expanse."""

    KEY = "1R19"

    def setUp(self):
        self.base = gen(1)[0]
        self.world, self.caps, self.bodies, self.waters, self.stats = gen(self.KEY)

    def test_deterministic_and_committed(self):
        out = G.emit_world(self.world, self.caps, self.bodies, self.waters, self.stats, self.KEY)
        again = gen(self.KEY)
        self.assertEqual(out, G.emit_world(again[0], again[1], again[2], again[3], again[4], self.KEY))
        self.assertEqual((ROOT / "src/shared/data/WorldGen1R19.luau").read_text(), out)
        rows = G.emit_rows(self.world, self.caps, self.bodies, self.waters, self.KEY)
        self.assertEqual((ROOT / "src/shared/data/WorldGen1R19Rows.luau").read_text(), rows)
        bodies = G.emit_rows(self.world, self.caps, self.bodies, self.waters, self.KEY, "Bodies")
        self.assertEqual((ROOT / "src/shared/data/WorldGen1R19Bodies.luau").read_text(), bodies)
        for text in (out, rows, bodies):
            self.assertLess(len(text), 180_000)

    def test_round_19b_ground_is_committed(self):
        key = "1R19B"
        world, caps, bodies, waters, stats = gen(key)
        var = G.VARIANTS[key]
        self.assertEqual((ROOT / f"src/shared/data/{var['module']}.luau").read_text(), G.emit_world(world, caps, bodies, waters, stats, key))
        self.assertEqual((ROOT / f"src/shared/data/{var['rows']}.luau").read_text(), G.emit_rows(world, caps, bodies, waters, key))
        self.assertEqual((ROOT / f"src/shared/data/{var['bodies']}.luau").read_text(), G.emit_rows(world, caps, bodies, waters, key, "Bodies"))
        self.assertEqual(world.n, self.world.n)  # the owner: keep Verdant's current island size
        self.assertEqual(G.check_world(world, stats) + G.variant_problems(world, G.reach_area(self.base)), [])

    def test_the_production_ground_is_untouched(self):
        main = gen(1)
        self.assertEqual((ROOT / "src/shared/data/WorldGen1.luau").read_text(), G.emit_world(*main))

    def test_checks_pass(self):
        self.assertEqual(G.check_world(self.world, self.stats), [])
        self.assertEqual(G.variant_problems(self.world, G.reach_area(self.base)), [])

    def test_area_grew_and_the_size_is_560(self):
        self.assertEqual(self.world.size, 560)
        ratio = G.reach_area(self.world) / G.reach_area(self.base)
        self.assertGreaterEqual(ratio, 2.0)   # counts the shallow water the generator treats as walkable
        dry = G.dry_area(self.world) / G.dry_area(self.base)
        self.assertGreaterEqual(dry, 1.4)

    def test_no_empty_expanse(self):
        self.assertEqual(G.empty_expanses(self.world), [])

    def test_no_straight_edge(self):
        self.assertEqual(G.straight_edges(self.world), [])

    def test_camp_spawn_crash_site_and_shrine_ground_is_unchanged(self):
        a, b = self.base, self.world
        spots = [(x, z) for x in range(-72, 60, 2) for z in range(-56, 78, 2)
                 if ((x + 12) ** 2 + (z - 16) ** 2 <= 60 ** 2) or (-52 <= x <= 58 and -55 <= z <= 26)]
        spots += [(0, 155), (0, 0)]
        for x, z in spots:
            self.assertEqual(a.h[a.index_at(x, z)], b.h[b.index_at(x, z)], f"height differs at {x}, {z}")

    def test_habitats_are_whole(self):
        rows = G.habitats(self.world)
        kinds = {}
        for h in rows:
            self.assertIn(h["kind"], G.HABITAT_KINDS)
            self.assertIn(h["ring"], (1, 2, 3, 4))
            self.assertTrue(6 <= len(h["points"]) <= 12, h["id"])
            kinds[h["kind"]] = kinds.get(h["kind"], 0) + 1
            for k, (x, z) in enumerate(h["points"]):
                self.assertTrue(G.point_ok(self.world, G.reach(self.world, (0.0, 0.0), G.WALK), x, z), f"{h['id']} point {k}")
                for u, v in h["points"][k + 1:]:
                    self.assertGreaterEqual(((x - u) ** 2 + (z - v) ** 2) ** 0.5, G.POINT_SEPARATION - 1e-6)
        for kind, want in G.HABITAT_MIN.items():
            self.assertGreaterEqual(kinds.get(kind, 0), want, kind)

    def test_outer_loop_and_spokes(self):
        self.assertEqual(G.loop_problems(self.world), [])
        self.assertGreaterEqual(sum(1 for k in self.world.path_sets if k.startswith("spoke")), 4)

    def test_budget_is_the_round_19a_ceiling(self):
        # the coordinator's relaxed ceilings for the 560 stud ground (hard: 13,000 ground parts, 1,500 scatter)
        self.assertLessEqual(self.stats["groundParts"], 13000)
        self.assertLessEqual(self.stats["scatter"], 1500)
        self.assertLessEqual(self.stats["placeholderParts"], 9950)

    def test_loop_is_long_connected_and_never_dull(self):
        m = G.explore_metrics(self.world)
        self.assertGreaterEqual(m["loopLength"], 1900)
        self.assertGreaterEqual(m["loopSeconds"], 118)
        self.assertLessEqual(m["loopGap"], 15.0)

    def test_pockets_destinations_and_returns(self):
        ids = {d["id"] for d in G.destinations(self.world)}
        for need in ("Overlook", "WaterfallRecess", "StreamBend", "RootGrove"):
            self.assertIn(need, ids)
        times = dict(G.explore_metrics(self.world)["destinations"])
        for name, secs in times.items():
            self.assertLess(secs, 60.0, name)   # walkable on foot from the camp
        returns = [f for f in self.world.desc["features"] if f["type"] == "path" and f.get("name", "").startswith("return")]
        self.assertGreaterEqual(len(returns), 2)
        rooms = {h["id"] for h in G.habitats(self.world)}
        for need in ("StreamBend", "RootDen", "LakeBluff", "SwitchbackLookout"):
            self.assertIn(need, rooms)

    def test_habitat_kinds_by_ring_feed_the_uncommons(self):
        walk = G.reach(self.world, (0, 0), 1)
        def count(kind, rings):
            return sum(1 for h in self.world.desc["habitats"] if h["kind"] == kind and h["ring"] in rings and len(G.habitat_points(self.world, h, walk)) >= 6)
        self.assertGreaterEqual(count("cave", (2, 3)), 2)
        self.assertGreaterEqual(count("stream", (2, 3)), 2)
        self.assertGreaterEqual(count("den", (2, 3)), 2)
        self.assertGreaterEqual(count("viewpoint", (3, 4)), 2)
        self.assertGreaterEqual(count("glade", (3, 4)), 1)
        self.assertEqual([h["id"] for h in self.world.desc["habitats"] if h["ring"] == 1], ["CloverHollow"])

    def test_edges_clearance_and_explore_gates(self):
        self.assertEqual(G.explore_problems(self.world), [])
        m = G.explore_metrics(self.world)
        self.assertLessEqual(m["straight"], self.world.desc.get("straightLimit", G.STRAIGHT_LIMIT) + 2)
        self.assertLessEqual(m["clearance"], G.EMPTY_RADIUS + 1)

    def test_flag_selects_the_variant_only(self):
        grid = (ROOT / "src/shared/WorldGrid.luau").read_text()
        self.assertIn("WorldGen1R19", grid)
        self.assertIn("Flags.Round19A", grid)
        meadow = (ROOT / "src/server/Services/Meadow.luau").read_text()
        self.assertIn("if Flags.Round19A and Layout.FloorSizeR19 ~= nil then Layout.FloorSizeR19 else Layout.FloorSize", meadow)
        code = "\n".join(line.split("--")[0] for line in meadow.splitlines())
        self.assertNotRegex(code, r"Layout\.FloorSize\s*[/,)]")
        self.assertIn(f"FloorSizeR19 = {self.world.n * 2}", (ROOT / "src/shared/data/Meadow.luau").read_text())
        # nothing else requires the variant's ground directly
        for path in (ROOT / "src").rglob("*.luau"):
            if path.name not in ("WorldGen1R19.luau", "WorldGen1R19Rows.luau", "WorldGen1R19Bodies.luau", "WorldGen1R19B.luau", "WorldGen1R19BRows.luau", "WorldGen1R19BBodies.luau", "WorldGen1R19C.luau", "WorldGen1R19CRows.luau", "WorldGen1R19CBodies.luau", "WorldGrid.luau"):
                self.assertNotRegex(path.read_text(encoding="utf-8"), r"require\([^)]*WorldGen1R19", f"{path.name} requires the variant directly")


def w1_names(world):
    return set(world.kit["recipes"])


class VerdantR19C(unittest.TestCase):
    """Round 19C: the Verdant environment art system (worlds/world1_r19c.json + pieces/w1_r19c.py -> data/WorldGen1R19C*). The terrain, routes,
    habitats and landmarks are the 19B island's; only the props change, inside the kit budgets (which stay as they are)."""

    KEY = "1R19C"

    def setUp(self):
        self.b = gen("1R19B") if "1R19B" in _cache else _cache.setdefault("1R19B", G.generate("1R19B"))
        self.world, self.caps, self.bodies, self.waters, self.stats = gen(self.KEY)

    def test_committed(self):
        var = G.VARIANTS[self.KEY]
        w = self.world
        self.assertEqual((ROOT / f"src/shared/data/{var['module']}.luau").read_text(), G.emit_world(w, self.caps, self.bodies, self.waters, self.stats, self.KEY))
        self.assertEqual((ROOT / f"src/shared/data/{var['rows']}.luau").read_text(), G.emit_rows(w, self.caps, self.bodies, self.waters, self.KEY))
        self.assertEqual((ROOT / f"src/shared/data/{var['bodies']}.luau").read_text(), G.emit_rows(w, self.caps, self.bodies, self.waters, self.KEY, "Bodies"))
        for name in (var["module"], var["rows"], var["bodies"]):
            self.assertLess(len((ROOT / f"src/shared/data/{name}.luau").read_text()), 180_000)
        self.assertLess(len((ROOT / "src/shared/data/WorldKitVerdant19C.luau").read_text()), 180_000)
        self.assertLess(len((ROOT / "src/shared/data/WorldKitVerdant19CS.luau").read_text()), 180_000)

    def test_19b_is_the_rollback(self):
        w, caps, bodies, waters, stats = self.b
        self.assertEqual((ROOT / "src/shared/data/WorldGen1R19B.luau").read_text(), G.emit_world(w, caps, bodies, waters, stats, "1R19B"))

    def test_terrain_routes_and_size_are_the_19b_island(self):
        a, c = self.b[0], self.world
        self.assertEqual(c.size, 560)
        self.assertEqual(a.h, c.h)
        self.assertEqual(a.K, c.K)
        self.assertEqual(a.water, c.water)
        self.assertEqual(a.path_cells, c.path_cells)
        self.assertEqual(G.check_world(c, self.stats), [])
        self.assertEqual(G.variant_problems(c, G.reach_area(gen(1)[0])), [])
        # habitat anchors and sizes come from the JSON (identical); the sampled spawn points avoid props, so they may differ but every habitat keeps its count
        strip = lambda hs: [dict(h, anchors=[n for n in h.get("anchors", []) if n != "R19CBurrow"]) for h in hs]   # 19C renames the burrow prop (R19CBurrow)
        self.assertEqual(a.desc["habitats"], strip(c.desc["habitats"]))
        self.assertEqual([(h["id"], len(h["points"])) for h in G.habitats(a)], [(h["id"], len(h["points"])) for h in G.habitats(c)])

    def test_budgets_are_not_raised_and_hold(self):
        kit = self.world.kit
        self.assertEqual(G.world_budgets(self.world.desc, kit), G.world_budgets(self.b[0].desc, kit))
        for key, cap in G.world_budgets(self.world.desc, kit).items():
            self.assertLessEqual(self.stats[key], cap, key)

    def test_no_legacy_flower_patch_and_families_are_applied(self):
        names = [p[0] for p in self.world.props]
        self.assertNotIn("FlowerPatch", names)
        self.assertNotIn("WildTree19", names)
        self.assertNotIn("WildTree19B", names)
        for family in ("R19CTreeBroad", "R19CTreeConifer", "R19CTreeLean", "R19CRockCluster", "R19CCliffFoot", "R19CDrift", "R19CFallFrame", "R19CFallPillar"):
            self.assertTrue(any(n.startswith(family) for n in names), family)
        for fam in ("R19CTreeBroad", "R19CTreeConifer", "R19CTreeLean", "R19CCliffFoot", "R19CDrift"):
            self.assertGreaterEqual(len({n for n in self.world.kit["recipes"] if n.startswith(fam)}), 3)

    def test_small_non_colliding_detail_casts_no_shadow(self):
        for name, rec in self.world.kit["recipes"].items():
            if not name.startswith("R19C"):
                continue
            for b in rec["boxes"]:
                if max(b["size"]) < 2.5 and not b.get("collide"):
                    self.assertTrue(b.get("nocast"), name)

    def test_waterfall_cliffs_have_relief_every_few_studs(self):
        """Pass 5: the faces of 10+ studs inside the falls box (x 130..225, z -200..-110) carry at least 16 relief props, and no face column there is
        more than 12 studs from one (so no bare run of 14 studs)."""
        import math
        w = self.world
        box = (130.0, -200.0, 225.0, -110.0)
        relief = [(p[1], p[3]) for p in w.props if p[0].startswith(("R19CRib", "R19CCliffFoot")) and box[0] - 10 <= p[1] <= box[2] + 10 and box[1] - 10 <= p[3] <= box[3] + 10]
        heavy = [p for p in w.props if p[0].startswith("R19CRibHeavy") and box[0] <= p[1] <= box[2] and box[1] <= p[3] <= box[3]]
        self.assertGreaterEqual(len(heavy), 16)
        n = w.n
        bare = []
        for idx in range(n * n):
            if w.water[idx] is not None or w.nospawn[idx]:
                continue
            i, j = idx % n, idx // n
            x, z = w.centre(i, j)
            if not (box[0] <= x <= box[2] and box[1] <= z <= box[3]):
                continue
            face = any(0 <= i + di < n and 0 <= j + dj < n and w.water[(j + dj) * n + i + di] is None and w.h[(j + dj) * n + i + di] - w.h[idx] >= 10 for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            sx0, sz0, sx1, sz1 = (186.0, -108.0, 177.0, -174.0)   # the open sightline lane (its relief is cleared on purpose)
            t = max(0.0, min(1.0, ((x - sx0) * (sx1 - sx0) + (z - sz0) * (sz1 - sz0)) / ((sx1 - sx0) ** 2 + (sz1 - sz0) ** 2)))
            if math.hypot(x - (sx0 + t * (sx1 - sx0)), z - (sz0 + t * (sz1 - sz0))) < 9.0:
                continue
            if face and min(math.hypot(x - rx, z - rz) for rx, rz in relief) > 12.0:
                bare.append((x, z))
        self.assertEqual(bare, [])

    # --- Stream Bend rebuild (closeout): the Lean prototype fitted to the real opening -----------------------------------------------------------
    @staticmethod
    def _bend():
        import sys
        d = str(ROOT / "tools/blocky/worlds/pieces")
        if d not in sys.path:
            sys.path.insert(0, d)
        import w1_r19c
        return w1_r19c

    @staticmethod
    def _inside(st, x, z, size):
        cx, cz, yaw = st[0], st[1], math.radians(st[2])
        dx, dz = x - cx, z - cz
        u, v = dx * math.cos(yaw) - dz * math.sin(yaw), dx * math.sin(yaw) + dz * math.cos(yaw)
        return abs(u) <= size[0] / 2 and abs(v) <= size[1] / 2

    def _bend_names(self):
        return ("R19CFallFrame", "R19CFallRills", "R19CFallFoam", "R19CRibBendL", "R19CRibBendR", "R19CFallMarkerL", "R19CFallMarkerR", "R19CStepA", "R19CStepB", "R19CStepGlint",
                "R19CShoreSand0", "R19CShoreSand1", "R19CShallows0", "R19CShallows1", "R19CBerryBush")

    def test_bend_has_eight_dry_gap_free_stones_on_one_level(self):
        """The prototype's check.lua logic in Python for the adapted stones: eight solid stones, consecutive centre lines overlap (a gap-free walk of at least
        0.5 studs of shared stone), every top within 0.05 of the next, the first one touches the bank, the last stands at the plunge pool."""
        m, w = self._bend(), self.world
        stones = [p for p in w.props if p[0].startswith("R19CStep")]
        self.assertEqual(len(stones), 8)
        self.assertEqual([(p[1], p[3], p[4]) for p in stones], [(s[0], s[1], s[2]) for s in m.BEND_STEPS])
        tops = []
        for p in stones:
            boxes = w.kit["recipes"][p[0]]["boxes"]
            body = [b for b in boxes if b.get("collide")]
            self.assertEqual(len(body), 1)
            tops.append(p[2] + body[0]["at"][1] + body[0]["size"][1] / 2)
            self.assertEqual(body[0]["size"][0:3:2], list(m.STEP_SIZE))
            # a solid block that reaches below every bed under it, so it stands on the bed and is dry on top
            floor = min(w.h[w.index_at(p[1] + dx, p[3] + dz)] for dx in (-1.8, 0, 1.8) for dz in (-1.6, 0, 1.6))
            self.assertLessEqual(p[2] + body[0]["at"][1] - body[0]["size"][1] / 2, floor)
            self.assertGreater(tops[-1], max(x for x in (w.water[w.index_at(p[1], p[3])] or 0,)))
        for a, b in zip(tops, tops[1:]):
            self.assertLess(abs(a - b), 0.05)
        for a, b in zip(m.BEND_STEPS, m.BEND_STEPS[1:]):
            n, shared, gap = 400, 0.0, False
            length = math.hypot(b[0] - a[0], b[1] - a[1])
            for i in range(n + 1):
                x, z = a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n
                ia, ib = self._inside(a, x, z, m.STEP_SIZE), self._inside(b, x, z, m.STEP_SIZE)
                gap = gap or not (ia or ib)
                shared += length / n if (ia and ib) else 0.0
            self.assertFalse(gap, "a gap between two stones")
            self.assertGreaterEqual(shared, 0.5)
        first, last = m.BEND_STEPS[0], m.BEND_STEPS[-1]
        self.assertTrue(any(w.water[w.index_at(first[0] + dx, first[1] + dz)] is None for dx in (-1.7, 1.7) for dz in (-1.5, 1.5)), "the first stone touches dry bank")
        self.assertLess(math.hypot(last[0] - 176.0, last[1] + 192.0), 7.0)
        self.assertEqual(stones[0][0], "R19CStepGlint")
        self.assertGreaterEqual(len([q for q in w.props if q[0] == "R19CBerryBush"]), 2)
        glint = [b for b in w.kit["recipes"]["R19CStepGlint"]["boxes"] if b.get("neon")]
        self.assertGreaterEqual(len(glint), 2)

    def test_bend_keeps_the_lane_open_and_the_bank_route_walkable(self):
        m, w = self._bend(), self.world
        sx0, sz0, sx1, sz1 = m.LANE
        ddx, ddz = sx1 - sx0, sz1 - sz0
        allowed = ("R19CBlueStone", "R19CFall", "R19CStep", "PawPrints", "CreekSpring", "R19CSCreekSpring", "R19CFootCreekSpring", "R19CReeds", "R19CWetStones", "FallMist", "TrailSign", "R19CSTrailSign", "R19CShore", "R19CShallows", "R19CRibBend")
        for p in w.props:
            t = max(0.0, min(1.0, ((p[1] - sx0) * ddx + (p[3] - sz0) * ddz) / (ddx * ddx + ddz * ddz)))
            if math.hypot(p[1] - (sx0 + t * ddx), p[3] - (sz0 + t * ddz)) < m.LANE_HALF:
                self.assertTrue(p[0].startswith(allowed), f"{p[0]} stands in the open lane at ({p[1]}, {p[3]})")
        # the terrain, the path and the protected cells are the 19B island's (test_terrain_routes_and_size_are_the_19b_island); the stamp trigger and habitat are unchanged
        hab = [h for h in G.habitats(w) if h["id"] == "StreamBend"][0]
        self.assertEqual((hab["x"], hab["z"], hab["radius"]), (190, -104, 18))
        self.assertEqual(len(hab["points"]), 8)
        text = (ROOT / "src/shared/data/Onboarding.luau").read_text()
        self.assertIn('HabitatId = "StreamBend"', text)
        # no colliding prop box stands on a path cell
        for p in w.props:
            if p[0] in self._bend_names() or p[0].startswith("R19CStep"):
                for b in w.kit["recipes"][p[0]]["boxes"]:
                    if b.get("collide"):
                        self.assertNotIn(w.index_at(p[1], p[3]), w.path_cells)

    def test_bend_nothing_floats(self):
        """Every box of the new set rests on the ground or the bed, on water at its surface, against the cliff behind the sheet (back face within 0.6 of the
        sheet plane), or touches a box that does (stacked, embedded or hanging from it)."""
        m, w = self._bend(), self.world
        fx, fz = m.FALL
        pool = w.top(fx, fz + 5)
        for p in w.props:
            if p[0] not in self._bend_names() and not p[0].startswith("R19CStep"):
                continue
            name, ox, oy, oz, yaw, sc = p
            a = math.radians(yaw)
            boxes = []
            for b in w.kit["recipes"][name]["boxes"]:
                bx, by, bz = b["at"]
                cx, cz = ox + bx * math.cos(a) + bz * math.sin(a), oz - bx * math.sin(a) + bz * math.cos(a)
                hx, hz = b["size"][0] / 2, b["size"][2] / 2
                by_yaw = a + math.radians(b.get("yaw", 0))
                ex = abs(hx * math.cos(by_yaw)) + abs(hz * math.sin(by_yaw))
                ez = abs(hx * math.sin(by_yaw)) + abs(hz * math.cos(by_yaw))
                boxes.append({"x0": cx - ex, "x1": cx + ex, "z0": cz - ez, "z1": cz + ez, "y0": oy + by - b["size"][1] / 2, "y1": oy + by + b["size"][1] / 2,
                              "lz0": bz - b["size"][2] / 2, "lx": bx, "cx": cx, "cz": cz})
            grounded = [False] * len(boxes)
            for k, b in enumerate(boxes):
                ground = max(w.h[w.index_at(x, z)] for x in (b["x0"], b["cx"], b["x1"]) for z in (b["z0"], b["cz"], b["z1"]))
                wet = w.water[w.index_at(b["cx"], b["cz"])] is not None and b["y0"] <= pool + 0.06
                wall = name in ("R19CFallFrame", "R19CFallRills") and b["lz0"] <= 0.6 and abs(b["lx"]) <= 9.5
                grounded[k] = b["y0"] <= ground + 0.06 or wet or wall
            changed = True
            while changed:
                changed = False
                for k, b in enumerate(boxes):
                    if grounded[k]:
                        continue
                    for j, o in enumerate(boxes):
                        if grounded[j] and b["x0"] < o["x1"] + 0.05 and o["x0"] < b["x1"] + 0.05 and b["z0"] < o["z1"] + 0.05 and o["z0"] < b["z1"] + 0.05 and b["y0"] < o["y1"] + 0.08 and o["y0"] < b["y1"] + 0.08:
                            grounded[k] = changed = True
                            break
            self.assertTrue(all(grounded), f"{name} at ({ox}, {oz}) has a floating box {[k for k, g in enumerate(grounded) if not g]}")

    def test_bend_markers_frame_the_water_from_the_lane(self):
        """From the existing falls camera and from points along the lane, each marker's box corners sit outside the sheet's azimuth range (or entirely
        below/above it): the markers never cross the water's silhouette."""
        m, w = self._bend(), self.world
        fx, fz = m.FALL
        sx0, sz0, sx1, sz1 = m.LANE
        cams = [(176.0, 9.0, -120.0)] + [(sx0 + t * (sx1 - sx0), 9.0, sz0 + t * (sz1 - sz0)) for t in (0.1, 0.3, 0.5, 0.7, 0.9)]
        sheet = [(fx - 6.0, 3.75, fz), (fx + 6.0, 3.75, fz), (fx - 6.0, 27.75, fz), (fx + 6.0, 27.75, fz)]
        markers = [p for p in w.props if p[0].startswith("R19CFallMarker")]
        self.assertEqual(len(markers), 2)
        for cam in cams:
            fwd = math.atan2(fx - cam[0], -(fz - cam[2]))   # azimuth of the fall's centre; +x right

            def az(pt):
                return math.atan2(pt[0] - cam[0], -(pt[2] - cam[2])) - fwd

            lo, hi = min(az(q) for q in sheet), max(az(q) for q in sheet)
            for name, mx, my, mz, yaw, sc in markers:
                a = math.radians(yaw)
                angs = []
                for b in w.kit["recipes"][name]["boxes"]:
                    for sxn in (-1, 1):
                        for szn in (-1, 1):
                            px, pz = b["at"][0] + sxn * b["size"][0] / 2, b["at"][2] + szn * b["size"][2] / 2
                            angs.append(az((mx + px * math.cos(a) + pz * math.sin(a), 0.0, mz - px * math.sin(a) + pz * math.cos(a))))
                self.assertTrue(max(angs) < lo - 0.004 or min(angs) > hi + 0.004, f"{name} crosses the sheet from {cam}")
        self.assertLess(markers[0][1], fx)
        self.assertGreater(markers[1][1], fx)

    def test_bend_budgets_casters_and_the_old_frame_is_recoverable(self):
        m, w = self._bend(), self.world
        names = self._bend_names()
        new_boxes = sum(len(w.kit["recipes"][n]["boxes"]) for n in ("R19CFallFrame", "R19CFallRills", "R19CFallFoam", "R19CRibBendL", "R19CRibBendR", "R19CFallMarkerL", "R19CFallMarkerR", "R19CStepA", "R19CStepGlint"))
        self.assertLessEqual(new_boxes, 99)       # the Lean study's 75 parts plus the foam, rills and bank pieces the Full study adds, far under Full's 199
        casters = 0
        for n in ("R19CFallFrame", "R19CFallRills", "R19CFallFoam", "R19CRibBendL", "R19CRibBendR", "R19CFallMarkerL", "R19CFallMarkerR", "R19CStepGlint"):
            boxes = w.kit["recipes"][n]["boxes"]
            tall = max(b["at"][1] + b["size"][1] / 2 for b in boxes)
            casters += sum(1 for b in boxes if tall >= 1.5 and not b.get("nocast") and not b.get("neon"))
        self.assertLessEqual(casters, 24)         # the Lean study's 24 shadow casters (the first-pass frame had 91)
        for n in names:
            for b in w.kit["recipes"][n]["boxes"]:
                self.assertFalse(b.get("tile"), n)    # no Texture objects: the tile budget is not touched
        self.assertEqual(m.FALL_STYLE, "bend")
        self.assertEqual(len(m.fall_frame()), 146)  # the first-pass frame and pillars are kept: FALL_STYLE = "stacked" selects them again
        self.assertEqual(len(m.fall_pillar(1)), 13)

    def test_bend_animation_is_data_driven_and_flagged(self):
        fx = (ROOT / "src/shared/data/WorldFx.luau").read_text()
        self.assertIn("StreamBendSpray", fx)
        self.assertIn('"kind": "StreamBendSpray"', (ROOT / "tools/blocky/worlds/world1_r19c.json").read_text())
        self.assertLessEqual(self.stats["fxEmitters"], G.world_budgets(self.world.desc, self.world.kit)["fxEmitters"])   # one place re-kinded, none added
        flow = (ROOT / "src/shared/data/FallFlow.luau").read_text()
        for recipe in ("R19CFallRills", "R19CFallFoam", "R19CStepGlint"):
            self.assertIn(recipe, flow)
            self.assertIn(recipe, w1_names(self.world))
        self.assertIn("FallFlow.Tag", (ROOT / "src/server/Services/Meadow.luau").read_text())
        self.assertRegex((ROOT / "src/server/Services/Meadow.luau").read_text(), r"if ROUND_19C and FallFlow\.Recipes\[name\] ~= nil then")
        client = (ROOT / "src/client/World/WorldFx.luau").read_text()
        self.assertIn("Round19C", client)
        self.assertIn("stepFlow(now)", client)
        step = client[client.index("local function step(dt: number)"):]
        self.assertLess(step.index("Prefs.ReducedMotion()"), step.index("stepFlow(now)"))   # Reduced Motion returns before any part moves

    def test_flag_selects_the_variant_only(self):
        grid = (ROOT / "src/shared/WorldGrid.luau").read_text()
        self.assertIn("WorldGen1R19C", grid)
        self.assertIn("Round19C", grid)
        self.assertIn("Round19C", (ROOT / "src/server/Services/Meadow.luau").read_text())


if __name__ == "__main__":
    unittest.main()
