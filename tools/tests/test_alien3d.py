"""Tests for the Round 19B alien modelling standard (tools/alien3d): every species spec builds, stays inside the standard's limits
(strong volumes, a bounded block count, feet on the ground, a face on -y, pivots for every animated group) and the generated
Studio files agree with the specs. Standard library only (./tools/test.sh runs it; no Blender).
"""
from __future__ import annotations

import importlib.util
import os
import pathlib
import re
import sys
import unittest

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(ROOT / "tools/alien3d"))
import core  # noqa: E402

SPECIES = {"zapfinch": "Zapfinch", "moop": "Mossbop", "otis": "Otis"}
MAX_BLOCKS = 260  # 19B was 160 (the owner's study has 103 meshes); 19C Otis has stepped glass, arcs and lights. Never a microcube shell
MAX_CASTERS = 8  # Parts that cast a shadow per generated model (shadow cost)
HEX = re.compile(r"^[0-9A-F]{6}$")


def load(name):
    # by file path under its own name: tools/blocky has modules with the same species names
    path = ROOT / "tools/alien3d/species" / (name + ".py")
    spec = importlib.util.spec_from_file_location("alien3d_species_" + name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def specs():
    return {name: load(name).build() for name in SPECIES}


class Alien3dSpecs(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.specs = specs()

    def test_models_face_minus_z_and_are_not_turned_again(self):
        """R-ASK-037: the generated models face -Z; World/Models.Clone must not give them the half turn the uploaded meshes need."""
        import glob
        import xml.etree.ElementTree as ET
        root = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
        files = glob.glob(os.path.join(root, "dev", "models19[bc]", "*.rbxmx"))
        self.assertGreaterEqual(len(files), 6)
        for path in files:
            eyes = []
            for item in ET.parse(path).iter("Item"):
                name = item.find("Properties/string[@name='Name']")
                frame = item.find("Properties/CoordinateFrame[@name='CFrame']")
                if name is not None and name.text in ("EyeL", "EyeR") and frame is not None:
                    eyes.append(float(frame.find("Z").text))
            self.assertTrue(eyes and max(eyes) < 0, path)
        clone = open(os.path.join(root, "src", "client", "World", "Models.luau")).read()
        self.assertIn("Config.ModelFacesPlusZ and not builtFacingFront", clone)

    def test_ids_and_block_budget(self):
        for name, spec in self.specs.items():
            self.assertEqual(spec.id, SPECIES[name])
            self.assertGreater(len(spec.blocks), 20, name)
            self.assertLessEqual(len(spec.blocks), MAX_BLOCKS, name)

    def test_blocks_are_well_formed(self):
        for name, spec in self.specs.items():
            for b in spec.blocks:
                self.assertTrue(HEX.match(b["color"]), (name, b["name"], b["color"]))
                self.assertTrue(all(d > 0 for d in b["dims"]), (name, b["name"]))
                self.assertLessEqual(b["bevel"] * 2, min(b["dims"]) + 1e-6, (name, b["name"]))  # a chamfer never eats the block

    def test_stands_on_the_ground_and_has_primary_volume(self):
        for name, spec in self.specs.items():
            lo, hi = spec.bounds()
            self.assertGreater(lo[2], -0.15, name)
            self.assertLess(lo[2], 0.15, name)
            height = hi[2] - lo[2]
            biggest = max(b["dims"][0] * b["dims"][1] * b["dims"][2] for b in spec.blocks)
            # one block at least as large as a fifth of the height cubed: a real body, not a shell of small cubes
            self.assertGreater(biggest, (height * 0.2) ** 3, name)

    def test_every_animated_group_has_a_pivot(self):
        for name, spec in self.specs.items():
            groups = {b["group"] for b in spec.blocks} - {"Body"}
            self.assertTrue(groups, name)
            for group in groups:
                self.assertIn(group, spec.pivots, (name, group))

    def test_eyes_face_minus_y(self):
        for name, spec in self.specs.items():
            eyes = [b for b in spec.blocks if b["name"] in ("EyeR", "EyeL")]
            self.assertEqual(len(eyes), 2, name)
            for eye in eyes:
                self.assertLess(eye["pos"][1], 0, (name, "the face is on -y"))

    def test_rear_is_not_empty(self):
        # the standard asks for a readable rear: at least three blocks whose centre is behind the body's middle and that differ in colour
        for name, spec in self.specs.items():
            lo, hi = spec.bounds()
            back = [b for b in spec.blocks if b["pos"][1] > (lo[1] + hi[1]) / 2 + 0.25 * (hi[1] - lo[1]) / 2]
            self.assertGreaterEqual(len({b["color"] for b in back}), 3, name)


class Alien3dOutputs(unittest.TestCase):
    def test_generated_files_cover_every_species(self):
        for rigfile, folder, models in (("Rigs19B", "DevModels19B", "dev/models19b"), ("Rigs19C", "DevModels19C", "dev/models19c")):
            rigs = (ROOT / ("src/shared/data/%s.luau" % rigfile)).read_text()
            self.assertIn('Folder = "%s"' % folder, rigs)
            for species_id in SPECIES.values():
                self.assertIn(species_id, rigs)
                model = ROOT / models / (species_id + ".rbxmx")
                self.assertTrue(model.exists(), species_id)
                text = model.read_text()
                self.assertNotIn("MeshPart", text)  # plain Parts only: nothing here needs an upload
                self.assertIn("EyeR", text)
                # shadow cost: at most a handful of casters; glass (Glass 1568) and Neon (288) never cast
                for part in re.findall(r'<Item class="Part".*?</Item>', text, re.S):
                    if "<token name=\"Material\">1568</token>" in part or "<token name=\"Material\">288</token>" in part:
                        self.assertIn('<bool name="CastShadow">false</bool>', part)
                self.assertLessEqual(text.count('<bool name="CastShadow">true</bool>'), MAX_CASTERS, (models, species_id))

    def test_otis_glass_is_semi_transparent_glass(self):
        text = (ROOT / "dev/models19c/Otis.rbxmx").read_text()
        glass = [p for p in re.findall(r'<Item class="Part".*?</Item>', text, re.S) if '<token name="Material">1568</token>' in p]
        self.assertGreaterEqual(len(glass), 3)
        for part in glass:
            t = float(re.search(r'<float name="Transparency">([0-9.]+)</float>', part).group(1))
            self.assertTrue(0.75 <= t <= 0.8, t)

    def test_19b_specs_kept_for_rollback(self):
        for name in SPECIES:
            old = load(name + "19b").build()
            self.assertEqual(old.id, SPECIES[name])

    def test_part_boxes_split_large_chamfers(self):
        spec = core.Spec("Test", 1.0)
        small = spec.block("A", (0, 0, 1), (1, 1, 1), "FFFFFF", bevel=0.05)
        big = spec.block("B", (0, 0, 3), (2, 2, 2), "FFFFFF", bevel=0.4)
        self.assertEqual(len(core.part_boxes(small)), 1)
        self.assertEqual(len(core.part_boxes(big)), 3)



class BuriedGeometry(unittest.TestCase):
    def box(self, spec, name, pos, dims, **kw):
        return spec.block(name, pos, dims, "FFFFFF", **kw)

    def test_face_between_touching_boxes_is_buried(self):
        spec = core.Spec("T", 1.0)
        a = self.box(spec, "A", (0, 0, 1), (2, 2, 2))
        b = self.box(spec, "B", (2, 0, 1), (2, 2, 2))  # shares the face x = 1
        dead = core.buried_faces(spec.blocks)
        faces = core.box_face_points(a)
        hit = [i for i in dead[id(a)] if faces[i][1][0] > 0.5]  # A's +x face
        self.assertEqual(len(hit), 1)  # A's +x face lies against B's -x face: both are hidden
        normals_b = [core.box_face_points(b)[i][1] for i in dead[id(b)]]
        self.assertTrue(any(n[0] < -0.5 for n in normals_b))

    def test_face_pushed_into_a_neighbour_is_buried(self):
        spec = core.Spec("T", 1.0)
        a = self.box(spec, "A", (0, 0, 1), (2, 2, 2))
        b = self.box(spec, "B", (1.6, 0, 1), (2, 2, 2))  # overlaps A by 0.4: A's +x face is inside B
        dead = core.buried_faces(spec.blocks)
        normals = [core.box_face_points(a)[i][1] for i in dead[id(a)]]
        self.assertTrue(any(n[0] > 0.5 for n in normals))
        normals_b = [core.box_face_points(b)[i][1] for i in dead[id(b)]]
        self.assertTrue(any(n[0] < -0.5 for n in normals_b))

    def test_exposed_faces_are_kept(self):
        spec = core.Spec("T", 1.0)
        a = self.box(spec, "A", (0, 0, 1), (2, 2, 2))
        self.box(spec, "B", (5, 0, 1), (2, 2, 2))
        self.assertEqual(core.buried_faces(spec.blocks)[id(a)], [])

    def test_fully_enclosed_box_is_dropped_but_glow_and_glass_stay(self):
        spec = core.Spec("T", 1.0)
        big = self.box(spec, "Big", (0, 0, 1), (4, 4, 4), bevel=0.3)
        small = self.box(spec, "Small", (0, 0, 1), (1, 1, 1))
        glow = self.box(spec, "Glow", (0.2, 0, 1), (0.5, 0.5, 0.5), glow=True)
        edge = self.box(spec, "Edge", (1.9, 0, 1), (0.5, 0.5, 0.5))  # pokes out of Big
        gone = core.fully_enclosed(spec.blocks)
        self.assertIn(id(small), gone)
        self.assertNotIn(id(big), gone)
        self.assertNotIn(id(glow), gone)
        self.assertNotIn(id(edge), gone)

    def test_chamfered_corner_is_not_treated_as_cover(self):
        spec = core.Spec("T", 1.0)
        self.box(spec, "Big", (0, 0, 1), (2, 2, 2), bevel=0.6)
        corner = self.box(spec, "Corner", (0.85, 0.85, 1.85), (0.3, 0.3, 0.3))  # in the plain box's corner, which the chamfer cuts away
        self.assertNotIn(id(corner), core.fully_enclosed(spec.blocks))

    def test_real_species_lose_no_visible_block(self):
        for name in SPECIES:
            spec = load(name).build()
            gone = core.fully_enclosed(spec.blocks)
            self.assertLessEqual(len(gone), 4, name)
            for b in spec.blocks:
                if id(b) in gone:
                    self.assertNotIn(b["name"], ("EyeR", "EyeL", "Iris", "Glint", "Beak"), name)


class ModelVersionSelection(unittest.TestCase):
    """data/AlienModelVersion flips a species between the 19B and 19C geometry; both must stay complete and animatable."""

    def test_selection_table_covers_every_species_with_known_values(self):
        text = (ROOT / "src/shared/data/AlienModelVersion.luau").read_text()
        rows = dict(re.findall(r'^\t\t(\w+) = "(\w+)",', text, re.M))
        self.assertEqual(set(rows), set(SPECIES.values()))
        for species, version in rows.items():
            self.assertIn(version, ("19B", "19C", "Original"), species)
        self.assertEqual(rows["Zapfinch"], "Original")  # owner 2026-12-28: the Zapfinch redesign is rejected (R-ASK-036)
        models = (ROOT / "src/server/Services/Models.luau").read_text()
        self.assertIn("AlienModelVersion.Original", models)  # the 19B install skips a species kept on its original model

    def test_both_geometries_have_the_groups_and_lids_the_behaviour_needs(self):
        for rigfile in ("Rigs19B", "Rigs19C"):
            text = (ROOT / ("src/shared/data/%s.luau" % rigfile)).read_text()
            moop = text[text.index("Mossbop = {"):]
            for group in ("leafL", "leafR", "legFL", "legBR"):
                self.assertIn('name = "%s"' % group, moop.split("\n\t},")[0], (rigfile, group))
            self.assertIn('part = "EyeR"', text)  # the eyelid host the curious blink uses
        for models in ("dev/models19b", "dev/models19c"):
            xml = (ROOT / models / "Mossbop.rbxmx").read_text()
            for group in ("leafL", "leafR"):
                self.assertIn('<string name="Name">%s</string>' % group, xml, (models, group))

    def test_runtime_reads_the_table(self):
        self.assertIn("AlienModelVersion", (ROOT / "src/server/Services/Models.luau").read_text())
        animator = (ROOT / "src/client/World/RigAnimator.luau").read_text()
        self.assertIn("MoopCurious.groundedIdle.enabled", animator)  # the grounded idle also applies to the 19B Moop geometry

    def test_zapfinch_mesh_candidate_file_matches_its_report(self):
        import json
        sys.path.insert(0, str(ROOT / "tools/alien3d"))
        import glb_report
        folder = ROOT / "media/models-v4/Zapfinch/mesh_candidate_19b"
        actual = glb_report.report(str(folder / "Zapfinch.glb"))
        saved = json.loads((folder / "mesh_report.json").read_text())
        self.assertEqual(actual["triangles_total"], saved["triangles_total"])
        self.assertEqual(actual["scene_extras"]["alien3d_module"], "zapfinch19b")
        self.assertEqual(sum(m["triangles"] for m in actual["meshes"]), actual["triangles_total"])
        self.assertEqual({m["node"] for m in actual["meshes"]}, {"Body", "legR", "legL", "wingR", "wingL", "tail"})


if __name__ == "__main__":
    unittest.main()
