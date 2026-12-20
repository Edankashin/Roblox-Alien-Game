#!/usr/bin/env python3
"""Sculpt pass prototype: one continuous skin per creature, built from the same recipe as species_bodies.py.

species_bodies.py joins the recipe's primitives, so every limb, ear and accessory sits on the body and the join shows. This builder
fuses them instead: the recipe's volumes become ONE mesh whose joins are blended (no seam), the face is part of the skin (shallow eye
sockets, the open mouth an indent, glossy eyes set into the sockets) and the seven material slots are assigned by face afterwards, so
materials.json, ModelAssets and the slot order are untouched. Plain Python with the bpy module, like species_bodies.py. It writes GLB,
FBX and notes.md like that script does, so point --models at a SCRATCH copy of the folders (it refuses assets/models).

  cp -r assets/models/Mossbop /scratch/models/Mossbop                                              # a copy of the folder first
  python3 tools/blender/species_sculpt.py --species Mossbop,Sparkfox,Gaiabloom,Flufflet --models /scratch/models --method hybrid
                                                                       # the hybrid: a fused core plus crisp parts (see below)
  python3 tools/blender/species_sculpt.py --species Mossbop --models /scratch/models               # metaballs (the first prototype)
  python3 tools/blender/species_sculpt.py --species Mossbop --models /scratch/models --method remesh   # the other candidate
  python3 tools/blender/species_sculpt.py --species Mossbop --models /scratch/models --set stiff=4 --set face.sink=0.3   # try a number
  python3 tools/blender/preview.py --lit --models /scratch/models --compare assets/models --species Mossbop --out /scratch/renders
  python3 tools/blender/preview.py --models /scratch/models --species Mossbop                      # the black shape (<Id>_grey.png)

How a species is built (every number is in DEFAULTS, a species overrides keys in SPECIES, and its `edit` function may change the recipe's
volumes without touching species_recipes.py):
  1. The recipe is expanded (species_recipes.expand). Spheres become ellipsoid metaball elements, calibrated so an element alone has the
     recipe's radii; rods, cones and cylinders become chains of balls and a torus a ring of them, each calibrated so the chain's surface
     is at the recipe's radius (a chain sums its fields); a cube is one rounded-box element. Overlapping elements ADD their fields, so the
     surface bulges into a fillet where two meet: a limb grows out of the body, the stiffness says how wide the blend is.
  2. The face is planned on the fused field (not on the host sphere): eyes and the mouth are snapped to the real skin, each eye gets a
     NEGATIVE element (a soft socket), the mouth a negative element (an indent), a lid is a positive Body element over the eye.
  3. Blender polygonizes the field (object.convert, 40,000 to 90,000 triangles), a COLLAPSE decimate takes it to the budget
     (a vertex group keeps more triangles round the face and on fine features), SMOOTH + SHRINKWRAP rounds relax the triangles back onto
     the polygonized surface, and the skin is cut along every slot contour so each colour boundary is a clean line.
  4. Each skin face gets the slot whose elements have the largest summed field there (the mouth outline gives Mouth); the skin is
     shaded with the field's own normals (smooth however coarse the triangles); the eyes (glossy spheres sunk into the sockets), any
     `separate` shell (a halo, flowers, tassels) and any `ribbons` band are joined; fitted to the height, smart-projected, gradient,
     texture tiling and export as species_bodies.py does.
--method remesh is the other candidate (join the primitives, boolean-carve the face, VOXEL remesh, SMOOTH, the same steps 3 and 4);
the note docs/vault/06-art-pipelines/Sculpt-Pass.md says why metaballs won.

--method hybrid (HYBRID, a species' own keys in SPECIES[sid]["hybrid"]) keeps the fused core and gives the thin parts back their shape:
  1. The parts are split into CORE (the body, head, limbs, cheeks, feet, a `sweep` tail) and CRISP (SPECIES[sid]["hybrid"]["crisp"], or
     the rule in crisp_names: Accessory and Trim, points, rings, bands, thin tubes, flat parts off the ground).
  2. The core is fused as above, with a COLLAR in the field at the root of each crisp part that meets it (the part's own elements at 0.8
     of its radius, only where the core's field reaches): the core swells round the root into a fillet. The decimate (face zones kept
     denser) takes the core to about 65 percent of the budget; the loop lowers it until the whole creature fits (`--set
     core_remesh=quadriflow` gives even quads instead, see HYBRID).
  3. Each crisp part is the recipe's primitive (species_bodies' builder) with more sides, a 3-segment Bevel on its sharp rims and smooth-
     by-angle normals, boolean-UNIONED into the core (EXACT solver). A crisp part clear of the core (a halo, a blossom on a tine) is joined
     as it is. The seam round a collared part is soft (its normals blend the field's and the part's); round a ring or a scarf it is a
     clean crease (sharp edges). The face: eyes 1.35x with their whites, pupils and glints as front halves, a 1.9x open mouth (a grin
     has a flat top edge), lids at face.lid_grow 0.5 (1.0 grows a brow that reads as a scowl; a species may carry its own, as the fierce
     ones do). `--set join=field` puts the crisp parts in the field at stiffness 9 instead; `--set collar=0 --set seam_bevel=0.05` is a
     plain union with a Bevel on the seam. Sculpt-Pass.md "Hybrid method" has why the collared union won.
  4. Facets (pass 2): a crisp part the recipe marks flat=True (a faceted rock, a shell, a crystal) keeps flat faces through the union
     (seam_pass keeps each face's own normal). A faceted BODY that hosts the face (Pebblet) stays in the core as a `flat_body`: its field
     hugs the recipe's own polyhedron, the polygonized skin is snapped onto it before the decimate (a ridge between two facets comes out
     as a line of vertices), the relax holds those vertices and the faces keep their face normal; the legs and the face stay one skin.
  5. Budget (pass 2): the decimate gives fine features (collars, thin chains) extra triangles; inside a crisp part the union cuts the
     core away, so that weight stops there (`fine_swallowed` 0: Flapsicle's four blades lie along its body and 70 percent of its core
     was swallowed, 1,284 triangles). A creature still over the hard cap at the core's floor may go below it (`core_hard_min`).
SCULPT_DEBUG=1 prints the crisp parts' triangles and each round of the budget loop.

Moods (2026-10-15, docs/vault/06-art-pipelines/Sculpt-Pass.md "Temperament moods"): `face.mood` picks a preset from MOODS, the face that
goes with a tier on the temperament ladder of docs/vault/01-game-design/Roster-Redesign.md (cute, cool, fierce, spectacular). A preset is
numbers only, every one named in the table. It sets the recipe's own face dict before the parts are made (a floor under eye_tilt, a ceiling
over it for cool, a floor under lid so a recipe with no brow gets one; a round "o" mouth becomes a half-moon) and the face keys the build reads (lid size, brow
thickness, the eye's width and height and slant, the socket's shape, the mouth's size, flatness, roll and offset, teeth). Angled brows
and narrow sockets are geometry on the skin: the lid is a Body element in the field, tilted and thick; the socket is the negative element
squashed wider than tall; the eye is an ellipse turned with the brow. spectacular grows the crest or glow parts (`crest`, else the
Accessory slot) and builds as much taller (crest_height), so the body keeps its size. No mood = today's face for the method (a species may name `cute` to get the pass 2 numbers under any method):
  python3 tools/blender/species_sculpt.py --species Thunderhog --models /scratch/models --method hybrid --set face.mood=fierce
"""
import argparse
import datetime
import json
import math
import os
import pathlib
import re
import sys
import time

import bpy  # first: with the bpy module, bmesh and mathutils only import after it
import bmesh
import numpy as np
from mathutils import Matrix

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import species_recipes as SR  # noqa: E402
import species_bodies as SB  # noqa: E402
import luau_tables  # noqa: E402

TOOL = "tools/blender/species_sculpt.py"
THR = 0.6  # Blender's default metaball threshold; the calibration below assumes it

# ------------------------------------------------------------------------------------------------ the numbers
# Everything tunable lives here. A species overrides any key in SPECIES[sid].
DEFAULTS = {
    "stiff": 3.0,        # metaball stiffness of a body volume: low = a wide soft blend, high = a tight one (the reach is a / K(stiff))
    "stiff_thin": 3.0,   # stiffness of the chains (rods, cones, rings)
    "res": 0.04,         # metaball polygonizer cell size in studs (the smallest feature is about two cells)
    "tris": 2400,        # the target for the whole mesh; the cap is SR.TRI_BUDGET
    "fine": 0.2,         # a chain or band thinner than this (studs of radius) is a fine feature: the decimate keeps it more triangles
    "fine_detail": 0.4,  # the decimate weight on fine features (smaller keeps more)
    "chain_gap": 0.5,    # chain spacing as a fraction of the local tube radius
    "tube_grow": 1.0,    # scales every chain's radius (a chain sums fields, so a thin one reads fatter than its rod)
    "core_remesh": "decimate",  # see HYBRID
    "voxel": 0.032,      # remesh: voxel size as a fraction of the height
    "smooth_iter": 12,   # remesh: SMOOTH modifier iterations
    "smooth_fac": 0.55,
    "field_normals": True,  # shade the skin with the field's own normals (smooth however coarse the triangles are)
    "budget_check": True,  # False (--set budget_check=false) lets a debug build go over the cap
    "relax": 5,          # rounds of SMOOTH + SHRINKWRAP after the decimate
    "cut": True,         # cut the skin along the slot contours (a clean colour boundary) after the decimate
    "cut_share": 0.8,    # the decimate aims for this share of the budget; the cuts add the rest
    "separate": (),      # step names built as their own smooth shells (thin floating rings); their base still sinks into the body
    "face_recipe": None, # {key: value} merged into the recipe's face dict (eye_scale, lid, ...) for this build only
    "ribbons": (),       # [{"slot", "name", "pts", "widths", "thick"}]: continuous bands built as shells (see ribbon_object)
    "edit": None,        # a function(parts) -> parts: the sculpt's own changes to the recipe's volumes (the recipe file stays as it is)
    "crest": None,       # what the spectacular mood grows (face.crest_scale): None = every Accessory-slot step (the glow slot); a list of
                         # step names, each grown from its own base; or {name: (x, y, z) | None}: that name's parts grow about the point
                         # (a fan of reeds about its hub, a sun disk and its rays; a mirrored pair about the point mirrored), None = in place
    "mood_recipe": {},   # the preset's floors on the recipe's own face dict (filled by cfg_of from MOODS)
    "face": {
        "eye_segments": 12,    # eyeball sphere segments
        "sink": 0.4,           # how far the eyeball is moved into the head, in eye radii
        "socket_reach": (1.55, 1.25, 1.55),   # socket negative element reach in eye radii (x, depth, z)
        "socket_stiff": 1.5,  # its strength (the dent depth is about stiff / field gradient)
        "socket_back": 0.1,    # socket centre behind the skin, in eye radii
        "lid_grow": 1.0,       # lid ellipsoid scale
        "mouth_reach": (1.5, 1.4, 1.5),   # mouth negative element reach as a multiple of the mouth ellipsoid radii
        "mouth_stiff": 1.1,
        "mouth_scale": 1.3,    # extra scale on the mouth ellipsoid (the Mouth slot area and the dent)
        "eye_boost": 1.2,      # the recipe's eye_scale times this (a sunk eye reads smaller than one that sits on the skin)
        "detail": 0.45,        # decimate weight in the face zones (smaller keeps more triangles there)
        "zone": 0.9,           # zone radius as a multiple of the element's largest reach
        "half_eyes": False,    # hybrid: build the eye whites, pupils and glints as front halves (see front_half)
        "grin": False,         # hybrid: a half-moon mouth's Mouth slot is a flat-topped grin, not the whole ellipse
        # the moods (MOODS below fills these; the values here change nothing)
        "mood": None,          # a key of MOODS, or None for the method's own face
        "brow_thick": 1.0,     # the lid element's depth (y) times this: a ridge that overhangs the eye
        "brow_long": 1.0,      # its length (x) times this
        "eye_wide": 1.0,       # the eye's width times this
        "eye_squash": 1.0,     # the eye's height times this (below 1 = a narrowed eye)
        "eye_slant": 0.0,      # the eye turned by this share of the recipe's eye_tilt, so the narrowed eye follows the brow
        "pupil_scale": 1.0,    # the pupil's size times this (smaller reads angrier: more white)
        "mouth_flat": 1.0,     # the mouth ellipsoid's height times this
        "mouth_roll": 0.0,     # the mouth turned about the face normal, degrees (a smirk: one corner higher)
        "mouth_shift": 0.0,    # the mouth moved along its width, in half-widths (a smirk sits off centre)
        "teeth": False,        # build the recipe's mouth teeth (a zigzag mouth has four; the hybrid used to drop them)
        "tooth_scale": 1.0,    # the teeth's size times this
        "tooth_out": 0.0,      # the teeth moved out of the skin along the face normal, in tooth lengths
        "jaw_scale": None,     # teeth on but the recipe's mouth has none: the set jaw's mouth_scale (None = mouth_scale)
        "jaw_flat": None,      # ... and its mouth_flat
        "crest_scale": 1.0,    # spectacular: the crest or glow parts grow by this
    },
}

# ------------------------------------------------------------------------------------------------ the moods
# The temperament ladder (Roster-Redesign.md section 1) as face presets. "recipe" lays floors on the recipe's own face dict before the
# parts are made: tilt_min and tilt_max (degrees, the recipe's eye_tilt is raised to the first and held under the second: a cool brow is
# slight, whatever the recipe's), lid_min (the recipe's lid fraction is raised to it, so a recipe without a brow gets one), mouth_o (the
# half-moon that replaces the recipe's round "o" mouth, None = keep it).
# "face" is merged into DEFAULTS["face"] (after the method's own numbers, before a species' own face keys and --set). `cute` is the
# hybrid's pass 2 face, so naming it changes nothing under --method hybrid. A preset holds literals only (tools/tests/test_sculpt_moods.py).
MOODS = {
    # cute: big round eyes, an open mouth, soft shapes (Common and Uncommon; a joke Rare)
    "cute": {
        "recipe": {"tilt_min": None, "tilt_max": None, "lid_min": 0.0, "mouth_o": None},
        "face": {"lid_grow": 0.5, "brow_thick": 1.0, "brow_long": 1.0, "eye_boost": 1.35, "eye_wide": 1.0, "eye_squash": 1.0,
                 "eye_slant": 0.0, "pupil_scale": 1.0, "sink": 0.4, "socket_reach": (1.55, 1.25, 1.55), "socket_stiff": 1.5,
                 "mouth_scale": 1.9, "mouth_flat": 1.0, "mouth_roll": 0.0, "mouth_shift": 0.0, "teeth": False, "tooth_scale": 1.0,
                 "tooth_out": 0.0, "jaw_scale": None, "jaw_flat": None, "crest_scale": 1.0},
    },
    # cool: a narrower eye under a small angled brow, a closed smirk off centre (Epic; Rare by species)
    "cool": {
        "recipe": {"tilt_min": 4.0, "tilt_max": 7.0, "lid_min": 0.25, "mouth_o": "smile"},
        "face": {"lid_grow": 0.7, "brow_thick": 1.1, "brow_long": 1.0, "eye_boost": 1.2, "eye_wide": 1.05, "eye_squash": 0.85,
                 "eye_slant": 0.4, "pupil_scale": 0.95, "sink": 0.4, "socket_reach": (1.6, 1.25, 1.4), "socket_stiff": 1.6,
                 "mouth_scale": 1.5, "mouth_flat": 0.5, "mouth_roll": 9.0, "mouth_shift": 0.18, "teeth": False, "tooth_scale": 1.0,
                 "tooth_out": 0.0, "jaw_scale": None, "jaw_flat": None, "crest_scale": 1.0},
    },
    # fierce: a thick angled brow over a deep, narrow eye, a wide grin with the recipe's teeth or a set jaw (Legendary; a predator Epic)
    "fierce": {
        "recipe": {"tilt_min": 18.0, "tilt_max": None, "lid_min": 0.3, "mouth_o": "smile"},
        "face": {"lid_grow": 0.95, "brow_thick": 1.5, "brow_long": 1.1, "eye_boost": 1.1, "eye_wide": 1.15, "eye_squash": 0.76,
                 "eye_slant": 0.7, "pupil_scale": 0.85, "sink": 0.45, "socket_reach": (1.8, 1.3, 1.1), "socket_stiff": 1.9,
                 "mouth_scale": 2.2, "mouth_flat": 1.0, "mouth_roll": 0.0, "mouth_shift": 0.0, "teeth": True, "tooth_scale": 1.5,
                 "tooth_out": 0.0, "jaw_scale": 2.0, "jaw_flat": 0.6, "crest_scale": 1.0},
    },
    # spectacular: fierce with a bigger, brighter eye (1.4 where fierce is 1.1: awe, not a squint) and a brow tilted 14 degrees at the least
    # (fierce 18: a regal glare, not a snarl), and the crest or glow parts 30 percent
    # larger (Cosmic and Secret; a Legendary or an Epic whose crest is the point)
    "spectacular": {
        "recipe": {"tilt_min": 14.0, "tilt_max": None, "lid_min": 0.3, "mouth_o": "smile"},
        "face": {"lid_grow": 0.95, "brow_thick": 1.5, "brow_long": 1.1, "eye_boost": 1.4, "eye_wide": 1.15, "eye_squash": 0.82,
                 "eye_slant": 0.7, "pupil_scale": 0.85, "sink": 0.45, "socket_reach": (1.8, 1.3, 1.25), "socket_stiff": 1.9,
                 "mouth_scale": 2.2, "mouth_flat": 1.0, "mouth_roll": 0.0, "mouth_shift": 0.0, "teeth": True, "tooth_scale": 1.5,
                 "tooth_out": 0.0, "jaw_scale": 2.0, "jaw_flat": 0.6, "crest_scale": 1.3},
    },
}

# --method hybrid: the fused core plus crisp parts. Laid over DEFAULTS and the species' own keys; a species overrides these in
# SPECIES[sid]["hybrid"] (its metaball `edit` and `separate` do not carry over: the hybrid has its own).
HYBRID = {
    "core_share": 0.65,   # the core skin (after its colour cuts) aims at this share of `tris`; the crisp parts and the eyes take the rest
    "crisp": None,        # step names built as crisp parts; None = the rule in crisp_names (Accessory and Trim, points, rings, thin parts)
    "join": "union",      # union: crisp meshes boolean-unioned into the core | field: crisp parts in the metaball field, stiff
    "crisp_stiff": 9.0,   # join=field: stiffness of the crisp elements (a tight blend keeps their shape)
    "bevel": 0.04,        # crisp parts: bevel width as a fraction of the height (clamped to a quarter of the part's thickness)
    "bevel_segments": 3,
    "bevel_angle": 65.0,  # only edges sharper than this (cone and cylinder rims, cube corners; not the sides of a 6-sided cone)
    "crisp_detail": 1.5,  # segment multiplier on the crisp primitives (they get the triangles the core gave up)
    "crisp_small": 0.2,   # a crisp part no bigger than this (studs of radius) keeps the recipe's segments
    "flat_body": (),      # core parts that keep the recipe's facets (a faceted stone): the skin over them is snapped onto the recipe's own
                          # polyhedron before the decimate, the relax leaves it alone and its faces keep their face normal (see snap_to_facets)
    "flat_shrink": 0.965, # the field's ellipsoid for a flat_body part, as a share of the recipe's (the polyhedron's faces lie 0 to 7 percent inside it)
    "flat_lo": 0.85,      # the snap fades out where the flat_body part's share of the field falls below 1 (a limb's fillet): 0 at this share
    "flat_eps": 0.004,    # a core vertex this close to the polyhedron is on a facet (studs)
    "crisp_flat": True,   # a crisp part the recipe marks flat=True (a faceted rock, a crystal, a shell) keeps flat faces, as the recipe's own bodies do
    "bevel_min": 0.2,     # no bevel on a part thinner than this (studs across): a tine's rim is not seen, its triangles are
    "ring_sides": 6,      # at least this many sides round a ring's tube (no bevel on a ring: more sides read rounder for less)
    "collar": 0.8,        # join=union: the root of each crisp part that meets the core joins the field at this share of its radius, so
                          # the core grows a fillet round it and the seam meets at a shallow angle (0 = no collar, a plain crease)
    "collar_zone": 0.02,  # a collar element is kept where the core's field at its centre is above this (the root, not the whole part)
    "fine_swallowed": 0.0,  # the decimate's extra weight on fine features, kept inside a crisp part (the union cuts the core away there): 0 = none
    "collar_stiff": None, # blend width of the collar (None = stiff_thin)
    "no_fillet": (),      # crisp parts that meet the body with a clean line and no collar (a scarf, a knot: clothing sits on the skin)
    "shell": (),          # crisp parts joined as shells even where they touch the core (no union, no seam triangles)
    "union_also": (),     # crisp parts unioned although they do not reach into the core
    "core_remesh": "decimate",  # the core's triangles: decimate (as --method metaball: the face zones keep more) or quadriflow (even
                          # quads, but uniform: the mouth outline turns jagged, thin legs fold, and its count drifts run to run)
    "qf_pre": 8000,       # QuadriFlow takes the skin decimated to this many triangles
    "qf_relax": 2,        # rounds of light smooth + shrinkwrap after QuadriFlow
    "qf_seed": 0,
    "qf_flipped": 2,      # a QuadriFlow core with more faces than this folded against the field is refused (the decimate is used)
    "core_min": 0.4,      # the loop never takes the core below this share of `tris` (the creature may then go over `tris`, never the cap)
    "core_hard_min": 0.3, # ... unless the creature is still over the hard cap (SR.TRI_BUDGET): then the core may go down to this share
    "seam_bevel": 0.0,    # join=union: width in studs of a Bevel on the seam's vertex group after the union (0 = off)
    "seam_segments": 2,
    "boolean": "EXACT",   # the union solver: EXACT (self-intersecting operands are fine) or MANIFOLD (faster, needs closed meshes)
    "separate": (),
    "edit": None,
    "collar_paint": False,  # False: a collar takes the skin's colour, so a colour line falls on the seam and not as a patch round it
    # lid_grow 0.5, half the metaball default: at 1.0 the lid grows into a heavy brow over the eye and 21 of 32 species scowled (the
    # roster run, Sculpt-Pass.md); a species' own face.lid_grow (Sparkfox, Gaiabloom) wins over this default, see cfg_of
    "face": {"eye_boost": 1.35, "mouth_scale": 1.9, "half_eyes": True, "grin": True, "lid_grow": 0.5},
}


# ------------------------------------------------------------------------------------------------ the four prototype species
def _steps(*steps):
    """Recipe step dicts (SR.sph, SR.rod ...) as parts, mirrored ones twice, the way species_recipes.expand does for the steps."""
    out = []
    for st in steps:
        R = SR.euler_matrix(st["rot"])
        out.append(SR._part(st, st["loc"], R))
        if st["mirror"] and abs(st["loc"][0]) > 1e-6:
            out.append(SR._part(st, (-st["loc"][0],) + tuple(st["loc"][1:]), SR.mirror_matrix(R)))
    return out


def _without(parts, *names):
    return [p for p in parts if p["name"] not in names]


def edit_mossbop(parts):
    """The sprout stands clear of the blend: a longer stalk and a higher bud (the fused moss swallowed the recipe's short one)."""
    return _without(parts, "stalk", "bud", "leaf") + _steps(
        SR.rod("BodyDark", (0.12, 0.05, 1.85), (0.24, 0.05, 2.4), 0.12, 0.095, segments=7, name="stalk"),
        SR.sph("Accessory", (0.25, 0.05, 2.5), (0.25, 0.25, 0.24), segments=10, name="bud"),
        SR.sph("BodyDark", (0.55, 0.05, 2.24), (0.27, 0.07, 0.13), rot=(0, -25, -10), segments=8, name="leaf"),
        SR.sph("BodyDark", (-0.1, 0.05, 2.22), (0.27, 0.07, 0.13), rot=(0, 25, 10), segments=8, name="leaf"))


def edit_sparkfox(parts):
    """Ears and cheek tufts as tapered tubes with a blunt tip (a point is thinner than the polygonizer's cell and is lost)."""
    return _without(parts, "ear", "innerear", "cheek") + _steps(
        SR.rod("Body", (0.48, -0.25, 1.8), (0.92, -0.1, 2.5), 0.4, 0.08, segments=8, mirror=True, name="ear"),
        SR.rod("BodyDark", (0.52, -0.45, 1.9), (0.86, -0.3, 2.36), 0.23, 0.06, segments=8, mirror=True, name="innerear"),
        SR.rod("BodyDark", (0.78, -0.38, 1.38), (1.32, -0.55, 1.26), 0.25, 0.07, segments=8, mirror=True, name="cheek"))


def edit_gaiabloom(parts):
    """Thicker legs (a stag on rods read as a table) that the body flows into."""
    return _without(parts, "leg") + _steps(
        SR.rod("Body", (0.55, -0.3, 1.5), (0.6, -0.4, 0.2), 0.3, 0.2, segments=6, mirror=True, name="leg"),
        SR.rod("Body", (0.55, 1.5, 1.45), (0.62, 1.55, 0.2), 0.3, 0.2, segments=6, mirror=True, name="leg"))


def edit_flufflet(parts):
    """The scarf's tail is one continuous band (ribbons below), not the recipe's chain of boxes."""
    return _without(parts, "streamer")


def sweep(slot, pts, radii, name):
    """A tube through the points (a Catmull-Rom curve) with a radius per point, as ONE chain of calibrated balls: a tail that tapers
    without the bulge a chain of separate spheres or rods leaves at every joint. Core only (see add_sweep)."""
    return {"prim": "sweep", "slot": slot, "name": name, "pts": [tuple(map(float, p)) for p in pts], "radii": [float(r) for r in radii],
            "loc": tuple(map(float, pts[0])), "scale": (max(radii),) * 3}


def hybrid_sparkfox(parts):
    """Forelegs a quarter of the body wide (0.17 read as sticks), and the tail one tapering sweep from inside the rump to the ferrule
    (three balls read as three bulges). The ears, cheek tufts and the brush stay the recipe's crisp spikes."""
    return _without(parts, "foreleg", "tail") + _steps(
        SR.rod("Body", (0.4, -0.33, 0.85), (0.42, -0.55, 0.12), 0.24, 0.2, segments=8, mirror=True, name="foreleg")) + [
        sweep("Body", [(0.15, 0.95, 0.62), (0.55, 1.3, 0.72), (1.15, 1.2, 1.0), (1.58, 0.93, 1.4), (1.72, 0.7, 1.76)],
              [0.36, 0.38, 0.33, 0.27, 0.22], "tail")]


# The moods (face.mood) are the Temperament column of docs/vault/01-game-design/Roster-Redesign.md section 2: no entry = cute (the Common
# and Uncommon). Rare, a mix: fierce for the brawler Rocklobber, cool for Zapfinch, Sparkfox and Reindazzle, cute for the three jokes
# (Shellberg, Capybubble, Wisplet).
# Epic: cool for Gloomoth, Shimmerlynx and Spookum, fierce for the predators Thunderhog and Frostfang. Legendary: spectacular for
# Gaiabloom and Nebulyn, fierce for Skaddle. Cosmic and Secret: spectacular (Radish, Fenripup, Panpipe). The three Haunted Nebula
# species have no recipe yet, so their moods wait here for it.
SPECIES = {
    "Mossbop": {"stiff": 5.0, "stiff_thin": 4.0, "edit": edit_mossbop, "face": {"socket_stiff": 1.8, "sink": 0.45},
                "separate": ("stalk", "bud", "leaf"),  # the sprout: a stalk the fused moss would swallow, so a shell sunk into the head
                "hybrid": {"edit": edit_mossbop, "crisp": ("stalk", "bud", "leaf")}},
    # cool: the sly smirk over the grin that its own lid 0.8 and eye_tilt 4 used to make by hand is now the preset
    "Sparkfox": {"stiff": 4.5, "stiff_thin": 4.0, "edit": edit_sparkfox, "face": {"mood": "cool"},
                 "hybrid": {"edit": hybrid_sparkfox, "crisp": ("ear", "innerear", "cheek", "ferrule", "bristles", "bristletip"),
                            "no_fillet": ("innerear",)}},
    # spectacular: the antlers and their blossoms grow about the antler roots, the halo about its own centre
    "Gaiabloom": {"stiff": 4.0, "stiff_thin": 4.0, "separate": ("halo", "groundring", "flower"), "fine": 0.16, "edit": edit_gaiabloom,
                  "face_recipe": {"eye_scale": 1.3}, "face": {"mood": "spectacular"},
                  "crest": {"antler": (0.0, -1.5, 3.45), "blossom": (0.0, -1.5, 3.45), "halo": None},
                  "hybrid": {"edit": edit_gaiabloom, "crisp": ("ear", "antler", "blossom", "halo", "groundring", "flower"),
                             "bevel_segments": 0, "ring_sides": 4}},  # 27 crisp parts: no triangles to spare for rims nobody sees
    "Flufflet": {"res": 0.03, "separate": ("tassel",), "fine": 0.1, "stiff": 3.5, "edit": edit_flufflet,
                 "face": {"lid_grow": 0.55, "socket_stiff": 0.9, "socket_reach": (1.4, 1.2, 1.4), "sink": 0.35}, "face_recipe": {"eye_tilt": -2.0, "lid": 0.16},
                 "ribbons": [{"slot": "Accessory", "name": "streamer", "pts": SR._STREAMER, "thick": 0.065,
                              "widths": [0.3, 0.3, 0.29, 0.28, 0.27, 0.26, 0.25, 0.24, 0.23, 0.22]}],
                 "hybrid": {"edit": edit_flufflet, "crisp": ("scarf", "knot", "mitten", "thumb", "tassel"), "no_fillet": ("scarf", "knot"),
                            "face_recipe": {"lid": 0.0}}},  # round goofy eyes: the small lids wrinkled the snow round bigger eyes
    # The other species build with the defaults. The first eight failed a check on the roster run (Sculpt-Pass.md, "Hybrid across the roster"):
    # over the 2,500 cap, overlap under 0.85 at 64 px, or a feature lost. First, no crisp bevel (a bevelled cone is 140 to 188 triangles, 12 without).
    # Thunderhog's lid, Pebblet's flat_body, Rocklobber, Shellberg and Flapsicle are pass 2 (Sculpt-Pass.md, "Pass 2": lids, facets, Flapsicle).
    "Glimmo": {"hybrid": {"bevel_segments": 0}},
    # spectacular (Secret): the reed fan grows about its hub on the back, the horns about their roots
    "Panpipe": {"face": {"mood": "spectacular"}, "crest": {"reed": (0.0, 1.25, 2.1), "horn": (0.7, -0.11, 2.8)}, "hybrid": {"bevel_segments": 0}},
    # 38 quill cones and the collar ring: shells (no union, so no seam triangles; the union of 39 parts was 8,000 triangles) and no bevel;
    # fierce (a storm-charged predator; its recipe is already eye_tilt 12 with a zigzag mouth, whose four teeth the mood builds)
    "Thunderhog": {"face": {"mood": "fierce"}, "hybrid": {"bevel_segments": 0, "shell": ("collar", "cone")}},
    # a faceted stone: a tighter blend (stiff 5 as Mossbop) keeps the legs straight, and the moss cap, the bumps and the fists stay crisp;
    # the body is a flat_body: its skin is snapped onto the recipe's icosphere, so the facets stay and the legs still grow out of one skin
    "Pebblet": {"stiff": 5.0, "stiff_thin": 4.0, "hybrid": {"crisp": ("moss", "bump", "fist"), "flat_body": ("body",)}},
    # the boulder fists are faceted stone (the recipe's flat=True icospheres): crisp, so they keep their facets, with the crystals as before;
    # fierce: the brawler of the Rares (eye_tilt +10, a zigzag mouth whose four teeth the mood builds); it was lid 0.6 by hand in pass 2
    "Rocklobber": {"face": {"mood": "fierce"}, "hybrid": {"crisp": ("crystal", "fist")}},
    # the iceberg shell is faceted (flat=True icosphere): crisp, with a clean line where it meets the body, like the cuff and the vein;
    # cute on purpose: the joke is a tortoise whose iceberg is nine-tenths hidden, and the patient round face is the punchline
    "Shellberg": {"face": {"mood": "cute"}, "hybrid": {"crisp": ("shell", "peak", "vein", "cuff"), "no_fillet": ("shell",)}},
    # fierce: a sabre-tooth cub (its icicle fangs are recipe steps; the zigzag mouth's teeth come back with the mood). At lid 0.6 in pass 2
    # the brow already scowled and the eyes stayed goofy, so the fierce preset narrows the eye as well
    "Frostfang": {"face": {"mood": "fierce"}},
    # cool (a night moth): narrowed eyes and a smirk; its crystal wings are the show, so they stay at their size
    "Gloomoth": {"face": {"mood": "cool"}},
    # cool: a lynx's narrow eyes under the aurora crest (the crest keeps its size; the mood is the face)
    "Shimmerlynx": {"face": {"mood": "cool"}},
    # fierce: Skadi's owl, a hunter's glare under the brow; the eyes stay big, as an owl's are
    "Skaddle": {"face": {"mood": "fierce"}},
    # spectacular: the sun disk and its nine rays grow about the disk's centre; no crisp bevel (a larger ray is past bevel_min: 140 triangles
    # each instead of 10, 3,400 in all, over the cap). A sun god's brow is stern, not a snarl: the brow tilted 10 degrees (the preset's floor
    # is 14) and a lighter ridge (1.3 for 1.5), so the face reads regal; the first build was an angry man's.
    "Radish": {"face": {"mood": "spectacular", "brow_thick": 1.3}, "face_recipe": {"eye_tilt": 10.0},
               "crest": {"disk": (0.0, 0.85, 1.66), "ray": (0.0, 0.85, 1.66)}, "hybrid": {"bevel_segments": 0}},
    # spectacular, with menace (the myth): the moon crescent grows about its lowest point (up, off the eyes) and the four stars in place; the recipe's mouth is a
    # smile with no teeth, so it takes the zigzag's four (a species' face_recipe wins over the mood's floors)
    "Fenripup": {"face": {"mood": "spectacular"}, "face_recipe": {"mouth": "zigzag"}, "crest": {"moon": (0.0, -1.22, 3.34), "star": None}},
    # cool: the stately one of the Rares (a reindeer whose nose blinks red is the joke; the eyes are the cool). Its recipe's eyes are small
    # (eye_scale 1.0) beside the big nose, so the narrowed eye was lost: 1.3 as Gaiabloom's, to keep the eyes big against the head
    "Reindazzle": {"face": {"mood": "cool"}, "face_recipe": {"eye_scale": 1.3}},
    # cute on purpose: a capybara asleep under a tangerine, snoring bubbles, is the joke
    "Capybubble": {"face": {"mood": "cute"}},
    # the Haunted Nebula species have no recipe yet (TODO stubs): their moods wait for it. Wisplet is a shy flame (cute), Spookum a grinning
    # ghost (cool: the grin is the smirk), Nebulyn a small nebula with two bright eyes (spectacular: awe, its tail of stars the crest)
    "Wisplet": {"face": {"mood": "cute"}},
    "Spookum": {"face": {"mood": "cool"}},
    "Nebulyn": {"face": {"mood": "spectacular"}},
    # World 3 (round 8). Dot and Mags (Common, Uncommon) stay cute by default. Kevin, the floating eyeball: cool (the stare is the face; its
    # iris and scanning rings are the model's, not the sculpt's). Hephaestron, the forge-beast Warden: fierce (a low brow, a set jaw)
    "Kevin": {"face": {"mood": "cool"}},
    "Hephaestron": {"face": {"mood": "fierce"}},
    # R9: the other stubs. Nori, Benny, Lou, Otis and Voltwisp (Common to Rare) stay cute by default. Kenshi, the bowing samurai beetle: cool.
    # Atlas, the stone titan, and Gryph, the chrome griffin cub: fierce. Thothbyte, the celestial ibis (Cosmic): spectacular.
    "Kenshi": {"face": {"mood": "cool"}},
    "Atlas": {"face": {"mood": "fierce"}},
    "Gryph": {"face": {"mood": "fierce"}},
    "Thothbyte": {"face": {"mood": "spectacular"}},
    # six crisp parts (388 triangles) leave most of the budget to the body: the core may take 80 percent of it, not 65 (2,016 to 2,372)
    "Flapsicle": {"hybrid": {"core_share": 0.8}},
    # 0.84 overlap at the default cell: the thin legs of the 64 px shape (0.851 at 0.03)
    "Twiglet": {"res": 0.03},
    # the three tail feathers (0.1 studs thick) melted into one lump in the core: crisp again (overlap 0.898 to 0.933)
    # cool (a sharp little bird under its antenna crest); the antenna and the tail feathers are crisp again
    "Zapfinch": {"face": {"mood": "cool"}, "hybrid": {"crisp": ("crest", "tail")}},
    # the four flat feet (0.1 studs thick, on the ground, so core by the default rule) melted into the belly: crisp again (overlap 0.888 to 0.962)
    "Toastoad": {"hybrid": {"crisp": ("pebble", "ridge", "foot")}},
    # 40 wisps and 40 seeds are 1,300 crisp triangles: the seeds stay crisp, the wisps are thin chains in the core (0.045 studs of radius:
    # a 0.03 cell keeps them, the default 0.04 loses them)
    "Puffpuff": {"res": 0.03, "hybrid": {"crisp": ("seed",)}},
}


def cfg_of(sid, override=None, method="metaball"):
    out = json.loads(json.dumps(DEFAULTS, default=list))
    own = SPECIES.get(sid, {})
    override = override or {}
    # the mood: the last place that names one (the species' face keys, its hybrid face keys, --set face.mood=...)
    mood = None
    for source in (own.get("face", {}), own.get("hybrid", {}).get("face", {}) if method == "hybrid" else {}, override.get("face", {})):
        mood = source.get("mood", mood)
    if mood is not None and mood not in MOODS:
        raise ValueError("%s: unknown mood %r (one of %s)" % (sid, mood, ", ".join(MOODS)))
    preset = [{"face": MOODS[mood]["face"]}] if mood else []
    # hybrid: a species' own `face` keys come back after HYBRID's, so they beat the hybrid's face defaults; the mood sits between: the
    # method's numbers < the mood < the species' own face keys < --set
    layers = [own, HYBRID] + preset + [{"face": own.get("face", {})}, own.get("hybrid", {})] if method == "hybrid" else preset + [own]
    for source in layers + [override]:
        for k, v in source.items():
            if k == "hybrid":
                continue
            if isinstance(v, dict) and isinstance(out.get(k), dict):
                out[k].update(v)
            else:
                out[k] = v
    out["mood_recipe"] = dict(MOODS[mood]["recipe"]) if mood else {}
    return out


# ------------------------------------------------------------------------------------------------ the metaball field
def kfac(s):
    """An isolated element of stiffness s and reach 1 has its surface at radius K(s) (Blender: s * (1 - d^2 / reach^2)^3 = THR)."""
    return math.sqrt(1.0 - (THR / s) ** (1.0 / 3.0))


def calib_ball(rho, d, s):
    """Reach of the balls in an endless chain (spacing d, stiffness s) whose surface sits at radius rho."""
    lo, hi = rho * 1.0005, rho / kfac(s)

    def field(b):
        n = int(b / d) + 1
        z = np.arange(-n, n + 1) * d
        v = 1.0 - (rho * rho + z * z) / (b * b)
        return float((s * np.clip(v, 0.0, None) ** 3).sum())

    for _ in range(36):
        mid = 0.5 * (lo + hi)
        if field(mid) < THR:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


def cap_reach(rho, b, d, s):
    """How far past the last ball of a chain (spacing d, reach b, stiffness s) the surface sits on the axis."""
    lo, hi = 0.0, b

    def field(u):
        j = np.arange(0, int(b / d) + 2) * d
        v = 1.0 - ((u + j) ** 2) / (b * b)
        return float((s * np.clip(v, 0.0, None) ** 3).sum())

    if field(0.0) < THR:
        return 0.0
    for _ in range(36):
        mid = 0.5 * (lo + hi)
        if field(mid) > THR:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


class Field:
    """The element list, and Blender's metaball field in numpy (checked against converted single elements)."""

    def __init__(self):
        self.items = []

    def add(self, co, R, size, s, slot, name, neg=False, kind="ELLIPSOID", radius=1.0, fine=False):
        """kind ELLIPSOID: `size` is the reach on each local axis (radius 1). kind CUBE: `size` is the box half extents and `radius` the
        reach beyond the box (Blender measures the distance to the box and divides by the radius)."""
        self.items.append({"co": np.array(co, float), "R": np.array(R, float).reshape(3, 3), "size": np.array(size, float),
                           "s": float(s), "neg": bool(neg), "slot": slot, "name": name, "kind": kind, "radius": float(radius), "fine": bool(fine)})

    def contribution(self, item, P):
        q = (P - item["co"]) @ item["R"]
        if item["kind"] == "CUBE":
            q = np.maximum(np.abs(q) - item["size"], 0.0) / item["radius"]
        else:
            q = q / item["size"]
        v = 1.0 - (q * q).sum(axis=1)
        return item["s"] * np.clip(v, 0.0, None) ** 3

    def total(self, P, negatives=True):
        out = np.zeros(len(P))
        for it in self.items:
            if it["neg"] and not negatives:
                continue
            out += (-1.0 if it["neg"] else 1.0) * self.contribution(it, P)
        return out

    def surface_t(self, P, N, lo=-0.7, hi=0.9):
        """Distance t along N from P at which the positive field falls to the threshold (the skin before the face is carved)."""
        for _ in range(40):
            mid = 0.5 * (lo + hi)
            if self.total((P + N * mid)[None, :], negatives=False)[0] > THR:
                lo = mid
            else:
                hi = mid
        return 0.5 * (lo + hi)

    def slot_totals(self, P):
        """{slot: summed positive field} at the points P: the slot with the largest total owns the point (a sum, like the field itself,
        so a ring of balls owns its band evenly and not scallop by scallop)."""
        out = {}
        for it in self.items:
            if it["neg"] or it.get("slotless"):
                continue  # a hybrid collar takes the colour of the skin it grows from (see add_collars)
            c = self.contribution(it, P)
            out[it["slot"]] = out[it["slot"]] + c if it["slot"] in out else c
        return out

    def dominant_slot(self, P):
        totals = self.slot_totals(P)
        names = list(totals)
        stack = np.stack([totals[n] for n in names])
        best = stack.argmax(axis=0)
        return np.array(names, dtype=object)[best]

    def flat_share(self, P):
        """Fraction of the positive field that comes from flat_body elements at each point (1 on the body, less where a limb joins it)."""
        flat = np.zeros(len(P))
        total = np.zeros(len(P))
        for it in self.items:
            if it["neg"]:
                continue
            c = self.contribution(it, P)
            total += c
            if it.get("flat"):
                flat += c
        return flat / np.maximum(total, 1e-9)

    def fine_share(self, P):
        """Fraction of the positive field that comes from fine elements (thin chains) at each point."""
        fine = np.zeros(len(P))
        total = np.zeros(len(P))
        for it in self.items:
            if it["neg"]:
                continue
            c = self.contribution(it, P)
            total += c
            if it["fine"]:
                fine += c
        return fine / np.maximum(total, 1e-9)


def add_sphere(field, p, stiff):
    k = kfac(stiff)
    field.add(p["loc"], p["rot"], tuple(v / k for v in p["scale"]), stiff, p["slot"], p["name"])


def add_chain(field, p, stiff, gap, grow, res, fine_below):
    """A rod, cone or cylinder as a chain of ellipsoid elements along its z axis, each calibrated so the chain's surface sits at the
    primitive's radius (a chain sums its fields, so a single ball per radius would read much fatter)."""
    R = np.array(p["rot"], float)
    c = np.array(p["loc"], float)
    sx, sy, sz = p["scale"]
    tip = p["tip"] if p["prim"] == "cone" else 1.0
    floor = 0.5 * res

    def radii(z):  # local z in [-sz, sz]
        f = (z + sz) / (2.0 * sz)
        t = 1.0 - (1.0 - tip) * f
        return max(sx * t * grow, floor), max(sy * t * grow, floor)

    r0, r1 = radii(-sz), radii(sz)
    rho0, rho1 = math.sqrt(r0[0] * r0[1]), math.sqrt(r1[0] * r1[1])
    mean = 0.5 * (rho0 + rho1)
    d = max(gap * mean, 0.5 * res)
    # the caps: the surface should end where the primitive ends
    b0, b1 = calib_ball(rho0, d, stiff), calib_ball(rho1, d, stiff)
    u0, u1 = cap_reach(rho0, b0, d, stiff), cap_reach(rho1, b1, d, stiff)
    za, zb = -sz + u0, sz - u1
    if zb < za:
        za = zb = 0.0
    n = max(1, int(math.ceil((zb - za) / d))) + 1 if zb > za else 1
    for i in range(n):
        z = za + (zb - za) * (i / (n - 1) if n > 1 else 0.5)
        rx, ry = radii(z)
        rho = math.sqrt(rx * ry)
        dd = (zb - za) / (n - 1) if n > 1 else d
        b = calib_ball(rho, max(dd, 0.5 * res), stiff)
        field.add(c + R @ np.array([0.0, 0.0, z]), R, (b * rx / rho, b * ry / rho, b), stiff, p["slot"], p["name"], fine=rho < fine_below)


def add_ring(field, p, stiff, gap, grow, res, fine_below):
    """A torus as a ring of calibrated balls."""
    R = np.array(p["rot"], float)
    c = np.array(p["loc"], float)
    sx, sy, sz = p["scale"]
    rho = max(p["minor"] * 0.5 * (sx + sy) * grow, 0.5 * res)
    squash = sz / (0.5 * (sx + sy))
    circ = 2.0 * math.pi * 0.5 * (sx + sy)
    n = max(8, int(math.ceil(circ / max(gap * rho, 0.5 * res))))
    d = circ / n
    b = calib_ball(rho, d, stiff)
    for i in range(n):
        a = 2.0 * math.pi * i / n
        pos = np.array([sx * math.cos(a), sy * math.sin(a), 0.0])
        field.add(c + R @ pos, R, (b, b, b * squash), stiff, p["slot"], p["name"], fine=rho < fine_below)


def add_box(field, p, stiff, res, fine_below):
    """A cube (a flat knitted band, a plank) as ONE rounded-box element: the thinnest half extent becomes the rounding radius, so a
    band 0.12 thick stays a band (an ellipsoid per piece would read as a string of beads)."""
    R = np.array(p["rot"], float)
    half = np.array(p["scale"], float)
    rho = max(float(half.min()), 0.5 * res)
    box = np.maximum(half - rho, 0.0)
    field.add(p["loc"], R, box, stiff, p["slot"], p["name"], kind="CUBE", radius=rho / kfac(stiff), fine=rho < fine_below)


def add_sweep(field, p, stiff, gap, res, fine_below):
    """A sweep (see sweep()): balls along a Catmull-Rom curve through p["pts"], each calibrated (like a chain) so the surface sits at
    the radius interpolated from p["radii"], the end balls set back so the surface ends at the first and last points."""
    pts, rad = np.array(p["pts"], float), np.array(p["radii"], float)
    dense, drad = [], []
    n = len(pts)
    for i in range(n - 1):
        p0, p1, p2, p3 = pts[max(i - 1, 0)], pts[i], pts[i + 1], pts[min(i + 2, n - 1)]
        for t in np.linspace(0.0, 1.0, 16, endpoint=False):
            dense.append(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
            drad.append(rad[i] + (rad[i + 1] - rad[i]) * t)
    dense.append(pts[-1])
    drad.append(rad[-1])
    dense, drad = np.array(dense), np.array(drad)
    s = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(dense, axis=0), axis=1))])
    d = max(gap * float(drad.mean()), 0.5 * res)
    u0 = cap_reach(drad[0], calib_ball(drad[0], d, stiff), d, stiff)
    u1 = cap_reach(drad[-1], calib_ball(drad[-1], d, stiff), d, stiff)
    a, b = u0, s[-1] - u1
    m = max(1, int(math.ceil((b - a) / d))) + 1
    dd = (b - a) / (m - 1)
    for i in range(m):
        si = a + dd * i
        pos = np.array([np.interp(si, s, dense[:, k]) for k in range(3)])
        r = float(np.interp(si, s, drad))
        reach = calib_ball(r, max(dd, 0.5 * res), stiff)
        field.add(pos, np.eye(3), (reach, reach, reach), stiff, p["slot"], p["name"], fine=r < fine_below)


def build_field(body_parts, cfg):
    field = Field()
    for p in body_parts:
        if p["name"] in cfg["separate"]:
            continue
        first = len(field.items)
        if p["name"] in cfg.get("flat_body", ()):
            p = dict(p, scale=tuple(v * cfg["flat_shrink"] for v in p["scale"]))  # the field hugs the polyhedron (snap_to_facets)
        if p["prim"] == "sweep":
            add_sweep(field, p, cfg["stiff_thin"], cfg["chain_gap"], cfg["res"], cfg["fine"])
        elif p["prim"] in ("sphere", "icosphere"):
            add_sphere(field, p, cfg["stiff"])
        elif p["prim"] in ("cylinder", "cone"):
            add_chain(field, p, cfg["stiff_thin"], cfg["chain_gap"], cfg["tube_grow"], cfg["res"], cfg["fine"])
        elif p["prim"] == "torus":
            add_ring(field, p, cfg["stiff_thin"], cfg["chain_gap"], cfg["tube_grow"], cfg["res"], cfg["fine"])
        elif p["prim"] == "cube":
            add_box(field, p, cfg["stiff_thin"], cfg["res"], cfg["fine"])
        else:
            raise NotImplementedError("%s step %r: build it as a separate shell" % (p["prim"], p["name"]))
        if p["name"] in cfg.get("flat_body", ()):
            for it in field.items[first:]:
                it["flat"] = True
    return field


# ------------------------------------------------------------------------------------------------ the face
def face_plan(rec, face_parts, field, fc):
    """Split the recipe's face parts into eyes, the mouth and lids; snap each onto the real fused skin; return what to build:
    (eye meshes [part dicts], negative elements to add to the field, positive lids, the mouth region (centre, R, radii) or None).
    The mood's keys (fc, see MOODS) shape all of it: the eye is an ellipse turned with the brow, the socket is squashed to match, the lid
    is a thicker, longer element, the mouth is flattened, rolled or moved off centre, and the recipe's teeth come back as parts."""
    eyes, mouth, cur, teeth = [], None, None, []
    for p in face_parts:
        n = p["name"]
        if n == "eye":
            cur = {"eye": p}
            eyes.append(cur)
        elif n in ("pupil", "glint", "lid"):
            cur[n] = p
        elif n == "mouth":
            mouth = p
        elif n == "tooth":
            teeth.append(p)
    tilt = rec["face"].get("eye_tilt", 0.0)
    shaped = (fc["eye_wide"], fc["eye_squash"], fc["eye_slant"], fc["pupil_scale"]) != (1.0, 1.0, 0.0, 1.0)
    meshes, negatives, lids = [], [], []
    for g in eyes:
        e = g["eye"]
        Q = np.array(e["rot"], float)
        r = e["scale"][0]
        ey = Q[:, 1]
        N = -ey
        P = np.array(e["loc"], float) - 0.15 * r * ey
        t = field.surface_t(P, N)
        shift = N * t  # the host's analytic surface to the fused skin
        inward = ey * fc["sink"] * r
        # the mood's eye: wide and squashed in its own frame, then turned about the face normal with the brow (the inner end low)
        side = 1.0 if e["loc"][0] >= 0.0 else -1.0
        turn = np.array(SR._ry(-side * tilt * fc["eye_slant"]))
        shape = np.diag([fc["eye_wide"], 1.0, fc["eye_squash"]])
        for key in ("eye", "pupil", "glint"):
            part = dict(g[key])
            loc = np.array(part["loc"], float)
            if shaped:
                loc = np.array(e["loc"], float) + Q @ (turn @ shape @ (Q.T @ (loc - np.array(e["loc"], float))))
                part["rot"] = tuple(map(tuple, (Q @ turn).tolist()))
                k = fc["pupil_scale"] if key == "pupil" else 1.0
                part["scale"] = (part["scale"][0] * fc["eye_wide"] * k, part["scale"][1], part["scale"][2] * fc["eye_squash"] * k)
            part["loc"] = tuple(loc + shift + inward)
            part["segments"] = fc["eye_segments"] if key == "eye" else part["segments"]
            meshes.append(part)
        # the socket: a negative element centred a little behind the skin (turned with the eye)
        centre = P + shift + ey * fc["socket_back"] * r
        reach = (fc["socket_reach"][0] * r, fc["socket_reach"][1] * r, fc["socket_reach"][2] * r)
        negatives.append((centre, Q @ turn if shaped else Q, reach, fc["socket_stiff"], "socket"))
        if "lid" in g:
            # the recipe's lid is a half ellipsoid standing on its lower edge; as a metaball it is a whole ellipsoid filling that span
            lid = g["lid"]
            lr = np.array(lid["scale"], float)
            Rl = np.array(lid["rot"], float)
            brow = np.array([fc["brow_long"], fc["brow_thick"], 1.0])  # the brow's length and its depth: a ridge over the eye
            lids.append({"loc": np.array(lid["loc"], float) + shift + Rl[:, 2] * lr[2] * 0.5, "R": Rl,
                         "radii": np.array([lr[0], lr[1] * 1.15, lr[2] * 0.5]) * brow * fc["lid_grow"], "r": r, "shift": shift})
    region = None
    if mouth is not None:
        Q = np.array(mouth["rot"], float)
        sx, sy, sz = mouth["scale"]
        m = SR.MOUTHS[rec["face"].get("mouth", "o")]
        u = sx / m["scale"][0]
        ey = Q[:, 1]
        N = -ey
        P = np.array(mouth["loc"], float) - Q @ np.array([0.0, 0.1 * u, m["z"] * u])
        shift = N * field.surface_t(P, N)
        # teeth on and the recipe's mouth has none: a set jaw (wide and flat) instead of a grin
        jaw = bool(fc["teeth"]) and not m["teeth"] and fc["jaw_scale"] is not None
        scale = fc["jaw_scale"] if jaw else fc["mouth_scale"]
        flat = fc["jaw_flat"] if jaw and fc["jaw_flat"] is not None else fc["mouth_flat"]
        radii = np.array([sx, sy, sz * flat]) * scale
        centre = np.array(mouth["loc"], float) + shift
        edge = centre  # the top edge of a half-moon, where the teeth hang from
        Qm = Q @ np.array(SR._ry(fc["mouth_roll"])) if fc["mouth_roll"] else Q  # a smirk: turned about the face normal
        centre = centre + Qm[:, 0] * fc["mouth_shift"] * radii[0]
        top = None
        if m["half"] and fc["grin"]:
            # a grin: the Mouth slot is the lower half of the ellipsoid under a flat top edge (a "D" on its side), the dent sits in it
            top, dent = centre, centre + Qm @ np.array([0.0, 0.0, -0.4 * radii[2]])
            centre = top
        elif m["half"]:
            centre = dent = centre + Qm @ np.array([0.0, 0.0, -0.25 * radii[2]])  # the half-moon hangs below its top edge
        else:
            dent = centre
        reach = tuple(fc["mouth_reach"][i] * radii[i] for i in range(3))
        negatives.append((dent, Qm, reach, fc["mouth_stiff"], "mouth"))
        region = (centre, Qm, radii, None if top is None else 0.0)
        if fc["teeth"] and teeth and not jaw:
            # the recipe's teeth (cones, tip down) hang from the top edge across 55 percent of the half-width, as fangs
            flip = np.array(SR._rx(180.0))
            for i, tp in enumerate(teeth):
                f = (i - (len(teeth) - 1) / 2.0) / (max(len(teeth) - 1, 1) / 2.0) * 0.55
                s = np.array(tp["scale"], float) * fc["tooth_scale"]
                at = np.array([f * radii[0], -fc["tooth_out"] * 2.0 * s[2], -s[2]])
                meshes.append(dict(tp, loc=tuple(edge + Qm @ at), rot=tuple(map(tuple, (Qm @ flip).tolist())), scale=tuple(s)))
    return meshes, negatives, lids, region


def grow_crest(parts, cfg):
    """The spectacular mood: the crest (cfg["crest"], else every Accessory-slot step, the glow slot) is face.crest_scale times larger.
    A cone or a cylinder grows from its own base, so a horn or a quill stays on the body, a sphere or a ring about its own centre; a
    name given with a point grows about that point (the parts' distances from it grow too, so a fan stays a fan)."""
    f = cfg["face"]["crest_scale"]
    if f == 1.0:
        return parts
    crest = cfg["crest"]
    pivots = {n: None for n in crest} if isinstance(crest, (list, tuple)) else crest
    out = []
    for p in parts:
        if pivots is None:
            glow, pivot = p["slot"] == "Accessory", None
        else:
            glow, pivot = p["name"] in pivots, pivots.get(p["name"])
        if not glow or p["prim"] == "sweep":
            out.append(p)
            continue
        loc, R, sz = np.array(p["loc"], float), np.array(p["rot"], float), p["scale"][2]
        if pivot is not None:
            at = np.array(pivot, float)
            if loc[0] < -1e-6:
                at[0] = -abs(at[0])  # a mirrored part grows about the mirrored point
            elif at[0] < 0.0:
                at[0] = -at[0]
            loc = at + f * (loc - at)
        elif p["prim"] in ("cone", "cylinder"):
            loc = loc + R[:, 2] * (f - 1.0) * sz
        out.append(dict(p, loc=tuple(loc), scale=tuple(v * f for v in p["scale"])))
    return out


def crest_height(before, after, height):
    """The height to build to: the recipe's, times how much taller the grown crest makes the parts (the primitives' own estimate, as the recipe's
    height is). A larger crest has to add height; fitting it into the recipe's would shrink the body, and the face with it."""
    if after is before:
        return height
    lo0, hi0 = SR.estimate(before)[1]
    lo1, hi1 = SR.estimate(after)[1]
    return height * (hi1[2] - lo1[2]) / (hi0[2] - lo0[2])


def mood_face(face, floors):
    """The mood's floors on the recipe's own face dict (a copy): the eye tilt is raised to the mood's floor and held under its ceiling, the lid
    is raised to the mood's, never lowered, and the round "o" mouth becomes the mood's half-moon."""
    if floors.get("tilt_min") is not None:
        face["eye_tilt"] = max(face.get("eye_tilt", 0.0), floors["tilt_min"])
    if floors.get("tilt_max") is not None:
        face["eye_tilt"] = min(face.get("eye_tilt", 0.0), floors["tilt_max"])
    if floors.get("lid_min"):
        face["lid"] = max(face.get("lid", 0.0), floors["lid_min"])
    if floors.get("mouth_o") and face.get("mouth", "o") == "o":
        face["mouth"] = floors["mouth_o"]
    return face


# ------------------------------------------------------------------------------------------------ building
def ribbon_object(name, pts, halfw, thick):
    """One continuous band along a path (a scarf tail, a banner): a thin box lofted through the points, `halfw` the half height at each
    point (the broad face stands upright, like species_recipes._ribbon) and `thick` the half thickness. A single smooth strip and not
    a chain of separate boxes, so it reads as one knitted piece."""
    pts = [np.array(p, float) for p in pts]
    verts, faces = [], []
    n = len(pts)
    for i, p in enumerate(pts):
        f = pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]
        f = f / np.linalg.norm(f)
        u = np.array([0.0, 0.0, 1.0]) - f * f[2]
        u = u / np.linalg.norm(u)
        sd = np.cross(u, f)
        for su, ss in ((1, 1), (1, -1), (-1, -1), (-1, 1)):
            verts.append(tuple(p + su * halfw[i] * u + ss * thick * sd))
    for i in range(n - 1):
        a, b = 4 * i, 4 * (i + 1)
        for k in range(4):
            faces.append((a + k, a + (k + 1) % 4, b + (k + 1) % 4, b + k))
    faces.append((0, 3, 2, 1))
    faces.append((4 * (n - 1), 4 * (n - 1) + 1, 4 * (n - 1) + 2, 4 * (n - 1) + 3))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    for poly in mesh.polygons:
        poly.use_smooth = True
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    bmesh_tri = bmesh.new()
    bmesh_tri.from_mesh(mesh)
    bmesh.ops.triangulate(bmesh_tri, faces=bmesh_tri.faces)
    bmesh_tri.to_mesh(mesh)
    bmesh_tri.free()
    SB.shade_by_angle(mesh, math.radians(55.0))
    return obj


def face_zones(negatives, fc):
    """(centre, radius) of each eye socket and the mouth, where the decimate keeps more triangles."""
    out = []
    for centre, Q, reach, st, kind in negatives:
        out.append((np.array(centre), max(reach) * fc["zone"]))
    return out


def import_materials(folder, sid):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(folder / ("%s.glb" % sid)))
    old = next(o for o in bpy.data.objects if o.type == "MESH")
    mats = [(s.material.name, s.material) for s in old.material_slots]
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    return mats


def add_lids(field, lids, cfg):
    """A lid is a positive Body element over the top of the eye: it grows out of the head like a brow."""
    k = kfac(cfg["stiff"])
    for lid in lids:
        field.add(lid["loc"], lid["R"], lid["radii"] / k, cfg["stiff"], "Body", "lid")


def mesh_from_metaball(field, cfg):
    """All elements into one metaball object, polygonized by object.convert. Returns the new mesh object."""
    mb = bpy.data.metaballs.new("skin")
    mb.threshold = THR
    mb.resolution = mb.render_resolution = cfg["res"]
    mb.update_method = "UPDATE_ALWAYS"

    def put(co, R, size, s, neg, kind="ELLIPSOID", radius=1.0):
        el = mb.elements.new(type=kind)
        el.co = tuple(co)
        el.rotation = Matrix(np.array(R).reshape(3, 3).tolist()).to_quaternion()
        el.radius = radius
        el.size_x, el.size_y, el.size_z = (min(20.0, float(v)) for v in size)
        el.stiffness = min(10.0, s)
        el.use_negative = bool(neg)

    for it in field.items:  # the carving (negative) elements are in the field too, see build()
        put(it["co"], it["R"], it["size"], it["s"], it["neg"], it["kind"], it["radius"])
    obj = bpy.data.objects.new("skin", mb)
    bpy.context.scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    return bpy.context.view_layer.objects.active


def clean_mesh(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-6)
    loose = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=loose, context="VERTS")
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def tri_count(obj):
    return sum(len(p.vertices) - 2 for p in obj.data.polygons)


def decimate(obj, target, symmetric=False, zones=(), detail=1.0, fine=None, fine_detail=1.0):
    """COLLAPSE decimate to about `target` triangles. Symmetry about x is available but off: it leaves flipped slivers on the mirror plane
    (thin dark lines down the back). `zones` are (centre, radius) spheres (the eyes and the mouth) where the vertex-group weight falls to
    `detail` (a SMALLER weight collapses less: 0 locks a vertex), so the dents keep triangles; `fine` gives the share of fine features."""
    n = tri_count(obj)
    if n <= target:
        return n
    mod = obj.modifiers.new("Decimate", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = target / float(n)
    mod.use_collapse_triangulate = True
    if symmetric:
        mod.use_symmetry = True
        mod.symmetry_axis = "X"
    if (zones and detail < 1.0) or (fine is not None and fine_detail < 1.0):
        co = np.array([v.co[:] for v in obj.data.vertices])
        w = np.ones(len(co))
        if fine is not None and fine_detail < 1.0:
            share = np.clip(fine(co), 0.0, 1.0)
            w = np.minimum(w, 1.0 - (1.0 - fine_detail) * share)
        for centre, radius in (zones if detail < 1.0 else ()):
            t = np.clip(np.linalg.norm(co - centre, axis=1) / radius, 0.0, 1.0)
            fall = t * t * (3.0 - 2.0 * t)  # 0 at the centre, 1 at the rim
            w = np.minimum(w, detail + (1.0 - detail) * fall)
        vg = obj.vertex_groups.new(name="detail")
        for i in range(len(co)):
            vg.add([i], float(w[i]), "REPLACE")
        mod.vertex_group = "detail"
        mod.vertex_group_factor = 1.0
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    for g in list(obj.vertex_groups):
        obj.vertex_groups.remove(g)
    return tri_count(obj)


def relax(obj, target_obj, rounds, smooth_iter=2, factor=0.5, keep=None):
    """Even the triangles out (SMOOTH) and put the vertices back on the fused surface (SHRINKWRAP to the polygonized mesh), a few times.
    `keep` (a function of the vertex positions, True = leave this vertex alone) holds the vertices on a flat_body's facets where they are:
    the smoothing would round the ridge between two facets."""
    bpy.context.view_layer.objects.active = obj
    group = None
    if keep is not None:
        co = np.array([v.co[:] for v in obj.data.vertices])
        held = keep(co)
        vg = obj.vertex_groups.new(name="free")
        vg.add([int(i) for i in np.nonzero(~held)[0]], 1.0, "REPLACE")
        group = vg.name
    for _ in range(rounds):
        mod = obj.modifiers.new("Relax", "SMOOTH")
        mod.iterations = smooth_iter
        mod.factor = factor
        if group:
            mod.vertex_group = group
        bpy.ops.object.modifier_apply(modifier=mod.name)
        sw = obj.modifiers.new("Wrap", "SHRINKWRAP")
        sw.target = target_obj
        sw.wrap_method = "NEAREST_SURFACEPOINT"
        if group:
            sw.vertex_group = group
        bpy.ops.object.modifier_apply(modifier=sw.name)
    if group:
        obj.vertex_groups.remove(obj.vertex_groups[group])


def facet_object(parts, mats):
    """The recipe's own primitives for the flat_body parts (an icosphere with the recipe's subdivisions: the faceted stone), joined into one
    mesh in world space. It is the target the core's skin is snapped onto and the reference for 'this vertex is on a facet'; it never
    reaches the export (build removes it)."""
    kit = SB.Kit(mats, None)
    for p in parts:
        kit.add(p)
    if len(kit.parts) == 1:  # object.join needs two
        bpy.ops.object.select_all(action="DESELECT")
        kit.parts[0].select_set(True)
        bpy.context.view_layer.objects.active = kit.parts[0]
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        kit.parts[0].name = "facets"
        return kit.parts[0]
    return kit.join("facets")


def smoothstep01(t):
    t = np.clip(t, 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def snap_to_facets(skin, facets, field, zones, cfg):
    """flat_body: snap the polygonized skin onto the recipe's polyhedron (SHRINKWRAP, nearest surface point; the skin is outside a convex
    polyhedron, so a vertex whose nearest point is past a facet's edge lands ON the edge and the ridge between two facets comes out as a
    line of vertices, which the decimate keeps because a collapse across it costs the most). The weight is 1 on the body and fades to 0
    where another element takes over (a limb's fillet: the flat part's share of the field below `flat_lo`) and inside the face zones
    (the sockets and the mouth stay the field's soft dents)."""
    co = np.array([v.co[:] for v in skin.data.vertices])
    lo = cfg["flat_lo"]
    w = smoothstep01((field.flat_share(co) - lo) / (1.0 - lo))
    for centre, radius in zones:
        w = np.minimum(w, smoothstep01(np.linalg.norm(co - centre, axis=1) / radius))
    vg = skin.vertex_groups.new(name="snap")
    for i in np.nonzero(w > 1e-3)[0]:
        vg.add([int(i)], float(w[i]), "REPLACE")
    mod = skin.modifiers.new("Snap", "SHRINKWRAP")
    mod.target = facets
    mod.wrap_method = "NEAREST_SURFACEPOINT"
    mod.vertex_group = vg.name
    bpy.context.view_layer.objects.active = skin
    bpy.ops.object.modifier_apply(modifier=mod.name)
    skin.vertex_groups.remove(skin.vertex_groups[vg.name])


def quadriflow(obj, raw_obj, want, cfg, field):
    """Even quads instead of the collapse decimate's scatter: decimate to `qf_pre` triangles (QuadriFlow refuses the raw polygonized
    skin and a voxel remesh of it, but takes a decimated one), QuadriFlow to want/2 quads, then `qf_relax` rounds of smooth + shrinkwrap
    onto the polygonized surface. Returns False (the caller falls back to the plain decimate) when QuadriFlow cancels."""
    decimate(obj, cfg["qf_pre"])
    # QuadriFlow's own check refuses an edge shorter than 1e-4 on every axis (a decimate leaves a few): weld them first
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=3e-4)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=3e-4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    try:
        result = bpy.ops.object.quadriflow_remesh(
            target_faces=max(100, int(want / 2)), use_mesh_symmetry=False, use_preserve_sharp=False, use_preserve_boundary=False,
            preserve_attributes=False, smooth_normals=False, mode="FACES", seed=cfg["qf_seed"])
    except RuntimeError:
        result = {"CANCELLED"}
    if "FINISHED" not in result:
        return False
    relax(obj, raw_obj, cfg["qf_relax"], smooth_iter=1, factor=0.3)
    triangulate(obj)
    # QuadriFlow can leave a pinched fan or a fold where a thin part meets a thick one (a hoof under a leg): refuse that result
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bad_edges = sum(1 for e in bm.edges if not e.is_manifold)
    bad_verts = sum(1 for v in bm.verts if not v.is_manifold)
    bm.free()
    C = face_centres(obj.data)
    N = np.empty(len(obj.data.polygons) * 3)
    obj.data.polygons.foreach_get("normal", N)
    flipped = int(((field_normals(field, C) * N.reshape(-1, 3)).sum(axis=1) < -0.5).sum())  # a fold, not a socket rim
    if os.environ.get("SCULPT_DEBUG"):
        print("  quadriflow: %d faces, %d non-manifold edges, %d verts, %d faces folded against the field" % (
            len(obj.data.polygons), bad_edges, bad_verts, flipped))
    return bad_edges == 0 and bad_verts == 0 and flipped <= cfg["qf_flipped"]


def smooth_all(obj):
    for p in obj.data.polygons:
        p.use_smooth = True


def carve_remesh(kit_obj, negatives, region):
    """remesh method: boolean-subtract an ellipsoid per negative element (cut at the element's visible size, not its reach)."""
    for centre, Q, reach, s, kind in negatives:
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=1.0, location=tuple(centre))
        cut = bpy.context.active_object
        cut.rotation_euler = Matrix(np.array(Q).tolist()).to_euler()
        # the reach is the soft falloff; the cut is a bit under half of it so the dent is shallow
        cut.scale = tuple(0.62 * v for v in reach)
        bpy.ops.object.select_all(action="DESELECT")
        kit_obj.select_set(True)
        bpy.context.view_layer.objects.active = kit_obj
        mod = kit_obj.modifiers.new("Carve", "BOOLEAN")
        mod.operation = "DIFFERENCE"
        mod.solver = "EXACT"
        mod.object = cut
        mod.use_self = True
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cut)


def skin_by_remesh(body_parts, mats, negatives, cfg, height):
    kit = SB.Kit(mats, None)
    for p in body_parts:
        q = dict(p)
        if q["prim"] == "sphere":
            q["segments"] = max(16, q["segments"] * 2)
        elif q["prim"] in ("cylinder", "cone", "torus"):
            q["segments"] = max(10, q["segments"] * 2)
        kit.add(q)
    obj = kit.join("skin")
    carve_remesh(obj, negatives, None)
    mod = obj.modifiers.new("Remesh", "REMESH")
    mod.mode = "VOXEL"
    mod.voxel_size = cfg["voxel"] * height
    mod.adaptivity = 0.0
    mod.use_smooth_shade = True
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    if cfg["smooth_iter"]:
        mod = obj.modifiers.new("Smooth", "SMOOTH")
        mod.iterations = cfg["smooth_iter"]
        mod.factor = cfg["smooth_fac"]
        bpy.ops.object.modifier_apply(modifier=mod.name)
    obj.data.materials.clear()
    return obj


def face_centres(mesh):
    n = len(mesh.polygons)
    out = np.empty(n * 3)
    mesh.polygons.foreach_get("center", out)
    return out.reshape(n, 3)


def mouth_value(region, P):
    """Positive inside the mouth region (centre, R, radii, top): an ellipsoid, cut flat at local z = top (in radii) for a grin."""
    centre, Q, radii, top = region
    q = (P - centre) @ Q / radii
    v = 1.0 - (q * q).sum(axis=1)
    if top is not None:
        v = np.minimum(v, 2.0 * (top - q[:, 2]))
    return v


def assign_slots(obj, mats, field, region, index):
    mesh = obj.data
    mesh.materials.clear()
    for _, m in mats:
        mesh.materials.append(m)
    C = face_centres(mesh)
    slots = field.dominant_slot(C)
    idx = np.array([index[s] for s in slots], dtype=np.int32)
    if region is not None:
        idx[mouth_value(region, C) >= 0.0] = index["Mouth"]
    mesh.polygons.foreach_set("material_index", idx)
    mesh.update()
    return int((idx == index["Mouth"]).sum())


def cut_along(bm, value, iters=14, eps=2e-3):
    """Split the mesh along the zero contour of value(P) (an (N, 3) -> (N,) function): every edge whose end values differ in sign is
    split where the value crosses zero (bisected on the real function) and the faces are cut between the new vertices, so the colour
    boundary of a slot is a clean line and not a staircase of big triangles. Returns how many edges were split."""
    verts = list(bm.verts)
    for i, v in enumerate(verts):
        v.index = i
    P = np.array([v.co[:] for v in verts])
    g = value(P)
    # an end value within eps of zero counts as ON the contour (an earlier cut put it there): no second cut beside it
    crossing = [e for e in bm.edges if g[e.verts[0].index] * g[e.verts[1].index] < 0.0
                and min(abs(g[e.verts[0].index]), abs(g[e.verts[1].index])) > eps]
    if not crossing:
        return 0
    A = np.array([e.verts[0].co[:] for e in crossing])
    B = np.array([e.verts[1].co[:] for e in crossing])
    ga = np.array([g[e.verts[0].index] for e in crossing])
    lo, hi = np.zeros(len(crossing)), np.ones(len(crossing))
    for _ in range(iters):
        mid = 0.5 * (lo + hi)
        gm = value(A + (B - A) * mid[:, None])
        same = gm * ga > 0.0
        lo = np.where(same, mid, lo)
        hi = np.where(same, hi, mid)
    t = 0.5 * (lo + hi)
    new = set()
    for e, f in zip(crossing, t):
        v0 = e.verts[0]
        _, nv = bmesh.utils.edge_split(e, v0, float(f))
        new.add(nv)
    for face in list(bm.faces):
        nv = [v for v in face.verts if v in new]
        if len(nv) == 2:
            bmesh.utils.face_split(face, nv[0], nv[1])
    bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method="BEAUTY", ngon_method="BEAUTY")
    return len(crossing)


def cut_slots(obj, field, region):
    """Cut the skin along every slot contour (one per slot with a positive element) and along the mouth's outline."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    slots = []
    for it in field.items:
        if not it["neg"] and not it.get("slotless") and it["slot"] not in slots:  # a slotless collar owns no colour (slot_totals skips it)
            slots.append(it["slot"])
    cuts = 0
    if len(slots) > 1:
        for slot in slots[1:]:  # every boundary is the contour of at least two slots, so the first (Body) needs none of its own
            def value(P, slot=slot):
                totals = field.slot_totals(P)
                other = np.max([v for k, v in totals.items() if k != slot], axis=0)
                return totals[slot] - other

            cuts += cut_along(bm, value)
    if region is not None:
        cuts += cut_along(bm, lambda P: mouth_value(region, P))
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    return cuts


def field_normals(field, P, h=0.012):
    """Unit surface normals at the points P from the gradient of the fused field (central differences), carving included. They are
    exact for the smooth surface the decimated triangles only approximate, so the shading stays smooth however coarse the mesh is."""
    g = np.zeros_like(P)
    for axis in range(3):
        d = np.zeros(3)
        d[axis] = h
        g[:, axis] = (field.total(P + d) - field.total(P - d)) / (2.0 * h)
    n = -g
    length = np.linalg.norm(n, axis=1, keepdims=True)
    return n / np.maximum(length, 1e-9)


def set_field_normals(obj, field):
    mesh = obj.data
    P = np.array([v.co[:] for v in mesh.vertices])
    mesh.normals_split_custom_set_from_vertices([tuple(n) for n in field_normals(field, P)])


def smooth_slots(obj, passes=1):
    """A face whose neighbours across its edges are mostly one other slot takes that slot (removes single-face specks)."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.faces.ensure_lookup_table()
    for _ in range(passes):
        new = [f.material_index for f in bm.faces]
        for f in bm.faces:
            nb = [g.material_index for e in f.edges for g in e.link_faces if g is not f]
            if nb and f.material_index not in nb:
                new[f.index] = max(set(nb), key=nb.count)
        for f in bm.faces:
            f.material_index = new[f.index]
    bm.to_mesh(obj.data)
    bm.free()


def uv_project(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.01)
    bpy.ops.object.mode_set(mode="OBJECT")


# ------------------------------------------------------------------------------------------------ the hybrid (--method hybrid)
def is_thin(p, fine):
    """The default rule for a crisp part: a ring or a box, a point (a cone that ends thinner than half its base), a tube thinner than
    `fine`, or a flat ellipsoid off the ground (an ear, a leaf; a flat paw on the ground stays core)."""
    if p["prim"] == "sweep":
        return False
    sx, sy, sz = p["scale"]
    if p["prim"] in ("torus", "cube"):
        return True
    if p["prim"] == "cone" and p["tip"] < 0.5:
        return True
    if p["prim"] in ("cylinder", "cone"):
        return math.sqrt(sx * sy) < fine
    lowest = p["loc"][2] - SR._extent(p["rot"], p["scale"])[2]
    return min(sx, sy, sz) < 0.5 * fine and lowest > 0.15


def front_half(p):
    """An eye white, pupil or glint as its front half only (a half sphere facing out of the head): the back half is buried in the
    socket or in the eyeball, and the halves give the core about 190 triangles."""
    Q = np.array(p["rot"], float)
    R = np.column_stack([Q[:, 0], Q[:, 2], -Q[:, 1]])  # local z (the kept half) along the outward normal, local y up
    sx, sy, sz = p["scale"]
    return dict(p, rot=tuple(map(tuple, R.tolist())), scale=(sx, sz, sy), half="top")


def crisp_names(parts, cfg):
    """The names of the crisp parts: the species' own list, or Accessory and Trim plus everything is_thin calls thin."""
    if cfg["crisp"] is not None:
        return set(cfg["crisp"])
    return {p["name"] for p in parts if p["slot"] in ("Accessory", "Trim") or is_thin(p, cfg["fine"])}


def add_collars(field, crisp, cfg):
    """The root of every crisp part that meets the core, at `collar` of its radius, joins the core's field (flagged fine, so the
    decimate keeps it triangles). Fused with the core it swells into a fillet round the root, outside the crisp part, and further out it
    stays inside the crisp part, which the union then shows. Returns how many elements were added."""
    if not cfg["collar"]:
        return 0
    stiff = cfg["collar_stiff"] or cfg["stiff_thin"]
    k = cfg["collar"]
    tmp = Field()
    for p in crisp:
        if p["name"] in cfg["no_fillet"] or p["prim"] in ("torus", "cube"):
            continue  # rings and bands (a scarf, a collar) sit on the skin with a clean line
        sx, sy, sz = p["scale"]
        q = dict(p, scale=(sx * k, sy * k, sz if p["prim"] in ("cylinder", "cone") else sz * k))
        if p["prim"] in ("sphere", "icosphere"):
            add_sphere(tmp, q, stiff)
        else:
            add_chain(tmp, q, stiff, cfg["chain_gap"], 1.0, cfg["res"], 1e9)
    if not tmp.items:
        return 0
    near = field.total(np.array([it["co"] for it in tmp.items]), negatives=False) > cfg["collar_zone"]
    kept = [it for it, keep in zip(tmp.items, near) if keep]
    for it in kept:
        it["fine"] = True
        it["slotless"] = not cfg["collar_paint"]
        field.items.append(it)
    return len(kept)


def add_crisp_field(field, crisp, cfg):
    """join=field: the crisp parts as stiff metaball elements (a tight blend that keeps their shape), flagged fine."""
    s = cfg["crisp_stiff"]
    first = len(field.items)
    for p in crisp:
        if p["prim"] in ("sphere", "icosphere"):
            add_sphere(field, p, s)
        elif p["prim"] in ("cylinder", "cone"):
            add_chain(field, p, s, cfg["chain_gap"], cfg["tube_grow"], cfg["res"], 1e9)
        elif p["prim"] == "torus":
            add_ring(field, p, s, cfg["chain_gap"], cfg["tube_grow"], cfg["res"], 1e9)
        elif p["prim"] == "cube":
            add_box(field, p, s, cfg["res"], 1e9)
    for it in field.items[first:]:
        it["fine"] = True


def crisp_segments(p, detail, small):
    """Segments of a crisp primitive: a cone or a cylinder `detail` times the recipe's, a sphere a little less (it is the costly one), a
    ring keeps its count round (and gets at least 6 round the tube, see crisp_objects); a part no bigger than `small` studs of radius
    (a tine, a blossom, a tassel) keeps the recipe's count: more sides on it are not seen."""
    n = p["segments"]
    if p["prim"] == "sweep" or max(p["scale"]) <= small:
        return n
    if p["prim"] == "sphere":
        return max(6, 2 * int(round(n * (1.0 + 0.5 * (detail - 1.0)) / 2.0)))
    if p["prim"] in ("cylinder", "cone"):
        return max(5, int(round(n * detail)))
    return n


def crisp_objects(crisp, ribbons, mats, cfg, height):
    """Each crisp part as the recipe's primitive (species_bodies' builder) with more segments, a Bevel on its sharp edges (3 segments,
    `bevel` of the height, at most a quarter of the part's thickness) and smooth-by-angle normals; transforms applied (world space)."""
    kit = SB.Kit(mats, None)
    objs = []
    for p in crisp:
        q = dict(p, segments=crisp_segments(p, cfg["crisp_detail"], cfg["crisp_small"]))
        if p["prim"] == "torus":
            q["mseg"] = max(cfg["ring_sides"], p["mseg"])
        kit.add(q)
        obj = kit.parts[-1]
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        sx, sy, sz = p["scale"]
        thin = 2.0 * (p["minor"] * min(sx, sy) if p["prim"] == "torus" else min(sx, sy, sz))
        width = min(cfg["bevel"] * height, 0.25 * thin)
        if cfg["bevel_segments"] and p["prim"] not in ("sphere", "icosphere", "torus") and thin >= cfg["bevel_min"]:
            mod = obj.modifiers.new("Bevel", "BEVEL")
            mod.width = width
            mod.segments = cfg["bevel_segments"]
            mod.limit_method = "ANGLE"
            mod.angle_limit = math.radians(cfg["bevel_angle"])
            mod.use_clamp_overlap = True
            bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=False)
        if p["flat"] and cfg["crisp_flat"]:
            obj["flat"] = True  # a faceted rock or crystal (the recipe's flat=True) keeps flat faces; seam_pass keeps them flat after the union
        else:
            SB.shade_by_angle(obj.data, math.radians(SR.SURFACE["smooth_angle"]))
        objs.append(obj)
    for slot, ob in ribbons:
        kit._take(ob, slot, True)
        objs.append(ob)
    return objs


def has_collar(name, crisp, cfg):
    """True when the crisp part of that name grew a collar (see add_collars): its seam is a soft one."""
    if not cfg["collar"] or name in cfg["no_fillet"]:
        return False
    return any(p["name"] == name and p["prim"] not in ("torus", "cube") for p in crisp)


def touching(objs, field, cfg):
    """Split the crisp objects into the ones the union takes (a vertex inside the core's skin, or a name in `union_also`) and the shells
    that are joined as they are (`shell` names, and parts clear of the core: a halo, a ground ring, a blossom on a tine). A shell
    costs no seam triangles; a part on another crisp part (a blossom on an antler) reads as one piece without the boolean."""
    joined, shells = [], []
    for o in objs:
        base = o.name.split(".")[0]
        P = np.array([v.co[:] for v in o.data.vertices])
        inside = bool((field.total(P, negatives=False) > THR).any()) if len(P) else False
        if base in cfg["shell"] or not (inside or base in cfg["union_also"]):
            shells.append(o)
        else:
            joined.append(o)
    return joined, shells


def crisp_inside(parts, margin=0.95):
    """A function P -> bool mask: the points inside one of the crisp parts' own shapes (the sphere or ellipsoid, the cone or cylinder with
    its taper, the box), shrunk to `margin` so a fillet round the root stays outside. The union cuts away the core there."""
    def inside(P):
        out = np.zeros(len(P), dtype=bool)
        for p in parts:
            sx, sy, sz = p["scale"]
            q = (P - np.array(p["loc"], float)) @ np.array(p["rot"], float)  # the part's local frame (as Field.contribution)
            if p["prim"] in ("sphere", "icosphere"):
                out |= ((q / (np.array([sx, sy, sz]) * margin)) ** 2).sum(axis=1) < 1.0
            elif p["prim"] in ("cylinder", "cone"):
                tip = p["tip"] if p["prim"] == "cone" else 1.0
                taper = 1.0 - (1.0 - tip) * (q[:, 2] + sz) / (2.0 * sz)
                out |= (np.abs(q[:, 2]) < sz * margin) & (np.hypot(q[:, 0] / sx, q[:, 1] / sy) < taper * margin)
            elif p["prim"] == "cube":
                out |= (np.abs(q) < np.array([sx, sy, sz]) * margin).all(axis=1)
        return out
    return inside


def triangulate(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.triangulate(bm, faces=bm.faces, quad_method="BEAUTY", ngon_method="BEAUTY")
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def union_into(skin, objs, solver):
    """Boolean UNION of the crisp meshes into the skin (one collection operand, material indices kept: every part carries the same
    slot list). The crisp objects are deleted afterwards."""
    coll = bpy.data.collections.new("crisp")
    bpy.context.scene.collection.children.link(coll)
    for o in objs:
        for c in list(o.users_collection):
            c.objects.unlink(o)
        coll.objects.link(o)
    mod = skin.modifiers.new("Union", "BOOLEAN")
    mod.operation = "UNION"
    mod.operand_type = "COLLECTION"
    mod.collection = coll
    mod.solver = solver
    mod.material_mode = "INDEX"
    if solver == "EXACT":
        mod.use_self = True
    bpy.ops.object.select_all(action="DESELECT")
    skin.select_set(True)
    bpy.context.view_layer.objects.active = skin
    bpy.ops.object.modifier_apply(modifier=mod.name)
    for o in list(coll.objects):
        bpy.data.objects.remove(o)
    bpy.data.collections.remove(coll)
    triangulate(skin)


def bvh_of(meshes):
    """One BVH tree over several (verts, polys) sets in world space."""
    from mathutils.bvhtree import BVHTree
    verts, polys = [], []
    for vs, ps in meshes:
        base = len(verts)
        verts += vs
        polys += [tuple(base + i for i in p) for p in ps]
    return BVHTree.FromPolygons(verts, polys)


def mesh_data(obj):
    m = obj.data
    return [tuple(v.co) for v in m.vertices], [tuple(p.vertices) for p in m.polygons]


def distances(tree, P):
    out = np.empty(len(P))
    for i, p in enumerate(P):
        hit = tree.find_nearest(tuple(p))
        out[i] = hit[3] if hit[0] is not None else 1e9
    return out


def seam_pass(skin, core_tree, soft_tree, hard_tree, field, cfg, flat_tree=None, facet_tree=None, eps=1e-3):
    """After the union: a seam vertex lies on both the core and a crisp part. A SOFT seam (a part with a collar: the core swells to
    meet it at a shallow angle) is hidden in the shading: its vertices take a blend of both normals. A HARD seam (a ring, a scarf, an
    inner ear: no collar) stays a clean crease: its edges are marked sharp. Optionally a Bevel limited to the seam's vertex group
    first (`seam_bevel` studs, `seam_segments`: the brief's fillet-by-bevel). Then the normals: the core takes the field's normal
    (pulled toward the mesh's own where the two disagree, a thin paw or a decimated crease), the crisp parts their own smooth-by-angle
    normal. A crisp part the recipe marks flat (`flat_tree`: a faceted rock, a shell) and a core face lying on the facets of a flat_body
    (`facet_tree`) keep their own face normal, so a facet stays one flat shade right up to its edge. Returns (soft seam vertices, hard
    seam vertices)."""
    mesh = skin.data
    P = np.array([v.co[:] for v in mesh.vertices])
    dc, ds, dh = distances(core_tree, P), distances(soft_tree, P), distances(hard_tree, P)
    if cfg["seam_bevel"] > 0.0 and ((dc < eps) & (np.minimum(ds, dh) < eps)).any():
        seam = (dc < eps) & (np.minimum(ds, dh) < eps)
        vg = skin.vertex_groups.new(name="seam")
        vg.add([int(i) for i in np.nonzero(seam)[0]], 1.0, "REPLACE")
        mod = skin.modifiers.new("SeamBevel", "BEVEL")
        mod.width = cfg["seam_bevel"]
        mod.segments = cfg["seam_segments"]
        mod.limit_method = "VGROUP"
        mod.vertex_group = "seam"
        mod.use_clamp_overlap = True
        bpy.context.view_layer.objects.active = skin
        bpy.ops.object.modifier_apply(modifier=mod.name)
        skin.vertex_groups.remove(skin.vertex_groups["seam"])
        triangulate(skin)
        mesh = skin.data
        P = np.array([v.co[:] for v in mesh.vertices])
        dc, ds, dh = distances(core_tree, P), distances(soft_tree, P), distances(hard_tree, P)
    soft = (dc < eps) & (ds < eps)
    hard = (dc < eps) & (dh < eps) & ~soft
    # which source each face came from (the nearest surface to its centre)
    C = face_centres(mesh)
    fc, fs, fh = distances(core_tree, C), distances(soft_tree, C), distances(hard_tree, C)
    crisp_face = np.minimum(fs, fh) < fc
    hard_face = crisp_face & (fh < fs)
    flat_face = np.zeros(len(C), dtype=bool)
    if flat_tree is not None:
        flat_face = crisp_face & (distances(flat_tree, C) <= np.minimum(fs, fh) + 1e-6)
    if facet_tree is not None:  # core faces whose three corners lie on the flat body's facets
        on = distances(facet_tree, P) < cfg["flat_eps"]
        flat_face |= np.array([(not crisp_face[poly.index]) and bool(on[list(poly.vertices)].all()) for poly in mesh.polygons])
    limit = math.cos(math.radians(SR.SURFACE["smooth_angle"]))
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bm.faces.ensure_lookup_table()
    for f in bm.faces:
        f.smooth = True
    for e in bm.edges:
        if len(e.link_faces) == 2:
            a, b = e.link_faces
            both = crisp_face[a.index] and crisp_face[b.index]
            sharp = (both and a.normal.dot(b.normal) < limit) or (hard_face[a.index] != hard_face[b.index] and not both)
            e.smooth = not sharp
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    corner = np.empty(len(mesh.loops) * 3)
    mesh.corner_normals.foreach_get("vector", corner)
    corner = corner.reshape(-1, 3)
    vidx = np.empty(len(mesh.loops), dtype=np.int64)
    mesh.loops.foreach_get("vertex_index", vidx)
    lface = np.empty(len(mesh.loops), dtype=np.int64)
    for poly in mesh.polygons:
        lface[poly.loop_start:poly.loop_start + poly.loop_total] = poly.index
    geo = np.empty(len(mesh.vertices) * 3)
    mesh.vertex_normals.foreach_get("vector", geo)
    geo = geo.reshape(-1, 3)
    fn = field_normals(field, P)
    t = (fn * geo).sum(axis=1)
    t = np.clip((t - 0.2) / 0.5, 0.0, 1.0)
    t = (t * t * (3.0 - 2.0 * t))[:, None]
    safe = t * fn + (1.0 - t) * geo
    safe /= np.maximum(np.linalg.norm(safe, axis=1, keepdims=True), 1e-9)
    w = crisp_face[lface].astype(float)
    w[soft[vidx]] = 0.5
    n = (1.0 - w)[:, None] * safe[vidx] + w[:, None] * corner
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)
    if flat_face.any():  # a facet is one flat shade: its own face normal on every corner
        face_n = np.array([poly.normal[:] for poly in mesh.polygons])
        pick = flat_face[lface]
        n[pick] = face_n[lface[pick]]
    mesh.normals_split_custom_set([tuple(v) for v in n])
    return int(soft.sum()), int(hard.sum())


def faceting(obj):
    """(mean, 95th percentile) dihedral angle in degrees over the shared edges of the triangulated mesh: lower = smoother."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    ang = []
    for e in bm.edges:
        if len(e.link_faces) == 2:
            a, b = e.link_faces
            ang.append(math.degrees(math.acos(max(-1.0, min(1.0, a.normal.dot(b.normal))))))
    bm.free()
    ang = np.array(ang) if ang else np.zeros(1)
    return float(ang.mean()), float(np.percentile(ang, 95))


def update_files(folder, sid, rec, tris, height, method, seconds, mood=None):
    notes = (folder / "notes.md").read_text()
    notes = re.sub(r"- Triangles: .*", "- Triangles: %d (sculpt pass, %s)" % (tris, TOOL), notes)
    notes = re.sub(r"- Height: [\d.]+ units", "- Height: %.2f units" % height, notes)
    if method == "hybrid":
        line = ("- Sculpt pass %s: a fused core with the crisp parts (ears, points, rings, accessories) unioned in on a filleted base "
                "(hybrid), built by %s from tools/blender/species_recipes.py in %.0f s; eyes sunk into carved sockets, an open mouth." % (
                    datetime.date.today().isoformat(), TOOL, seconds))
    else:
        line = ("- Sculpt pass %s: one fused skin (%s) built by %s from tools/blender/species_recipes.py in %.0f s; eyes sunk into carved "
                "sockets, the mouth an indent." % (datetime.date.today().isoformat(), method, TOOL, seconds))
    if mood:
        line += " Face mood: %s." % mood
    if "- Sculpt pass" in notes:
        notes = re.sub(r"- Sculpt pass.*", lambda m: line, notes)
    else:
        notes = notes.rstrip("\n") + "\n" + line + "\n"
    (folder / "notes.md").write_text(notes)


def build(sid, models, method, override=None):
    t0 = time.time()
    cfg = cfg_of(sid, override, method)
    rec = SR.RECIPES[sid]
    if rec["status"] != "recipe":
        raise RuntimeError("%s is a TODO stub" % sid)
    face = mood_face(dict(rec["face"]), cfg["mood_recipe"])  # the mood's floors, then the sculpt's own face tweaks (the recipe file stays as it is)
    face.update(cfg["face_recipe"] or {})
    face["eye_scale"] = face.get("eye_scale", 1.0) * cfg["face"]["eye_boost"]
    rec = dict(rec, face=face)
    folder = models / sid
    mats = import_materials(folder, sid)
    SB.apply_materials(mats, rec)
    index = {n: i for i, (n, _) in enumerate(mats)}
    parts = SR.expand(rec)
    nface = len(SR.face_parts(rec))
    body_parts, fparts = parts[:-nface], parts[-nface:]
    if cfg["edit"]:
        body_parts = cfg["edit"](body_parts)
    grown = grow_crest(body_parts, cfg)  # spectacular: the crest or glow parts, larger
    height = crest_height(body_parts, grown, rec["height"])  # ... and the build is as much taller: the body keeps its size, it does not shrink to fit
    body_parts = grown
    crisp, collars = [], 0
    if method == "hybrid":
        names = crisp_names(body_parts, cfg)
        crisp = [p for p in body_parts if p["name"] in names]
        body_parts = [p for p in body_parts if p["name"] not in names]
    field = build_field(body_parts, cfg)
    meshes, negatives, lids, region = face_plan(rec, fparts, field, cfg["face"])
    if method == "hybrid" and cfg["face"]["half_eyes"]:
        meshes = [front_half(p) if p["name"] in ("eye", "pupil", "glint") else p for p in meshes]
    add_lids(field, lids, cfg)
    if method == "hybrid" and cfg["join"] == "field":
        add_crisp_field(field, crisp, cfg)
    elif method == "hybrid":
        collars = add_collars(field, crisp, cfg)
    for centre, Q, reach, st, kind in negatives:
        field.add(centre, Q, reach, st, kind, kind, neg=True)
    t_field = time.time()
    facets = facet_tree = None  # flat_body: the polyhedron the core's skin is snapped onto, and its BVH tree

    sep_parts = [p for p in body_parts if p["name"] in cfg["separate"]]
    # eyes, pupils, glints and the separate shells are ordinary primitives
    kit = SB.Kit(mats, SR.SURFACE)  # the shells (and the eyes) get the surface pass's bevel and smoothing; the skin is shaded below
    if method in ("metaball", "hybrid"):
        skin = mesh_from_metaball(field, cfg)
        clean_mesh(skin)
        raw_tris = tri_count(skin)
        if method == "hybrid" and cfg["flat_body"]:
            facets = facet_object([p for p in body_parts if p["name"] in cfg["flat_body"]], mats)
            facet_tree = bvh_of([mesh_data(facets)])
            snap_to_facets(skin, facets, field, face_zones(negatives, cfg["face"]), cfg)
            raw_tris = tri_count(skin)
    else:
        lid_parts = [p for p in fparts if p["name"] == "lid"]  # the recipe's half-sphere lids join the union (the metaball path has soft ones)
        skin = skin_by_remesh([p for p in body_parts if p["name"] not in cfg["separate"]] + lid_parts, mats, negatives, cfg, height)
        clean_mesh(skin)
        raw_tris = tri_count(skin)
    t_poly = time.time()
    union = method == "hybrid" and cfg["join"] == "union"

    def make_ribbons():
        return [(r["slot"], ribbon_object(r["name"], r["pts"], r["widths"], r["thick"])) for r in cfg["ribbons"]]

    ribbons = [] if union else make_ribbons()  # the union path builds them with the crisp parts
    eye_tris = sum(SR.part_tris(p) for p in meshes)
    if union:
        # the crisp meshes once, to count them (the union then removes what is buried in the core); the core starts at `core_share` of
        # the budget and the loop below lowers it until the whole creature fits
        probe = crisp_objects(crisp, make_ribbons(), mats, cfg, height)
        crisp_tris = sum(tri_count(o) for o in probe)
        if os.environ.get("SCULPT_DEBUG"):
            print("  crisp: " + ", ".join("%s %d" % (o.name, tri_count(o)) for o in probe))
        probe_joined, _ = touching(probe, field, cfg)
        swallowing = [p for p, o in zip(crisp, probe) if o in probe_joined]  # the parts the union will cut into the core (not the shells)
        for o in probe:
            bpy.data.objects.remove(o)
        target = max(300, cfg["core_share"] * cfg["tris"])
        swallowed = crisp_inside(swallowing)
        # the fine features (collars, thin chains) get extra triangles in the decimate; inside a crisp part those triangles are cut away
        # by the union (Flapsicle: 70 percent of the core), so the extra weight stops there

        def fine_share(co):
            return field.fine_share(co) * np.where(swallowed(co), cfg["fine_swallowed"], 1.0)
    else:
        crisp_tris = 0
        fine_share = field.fine_share
        extra_tris = sum(SR.part_tris(p) for p in meshes + sep_parts) + sum(tri_count(o) for _, o in ribbons)
        target = max(300, cfg["tris"] - extra_tris)
    raw_mesh = skin.data
    raw_obj = bpy.data.objects.new("raw", raw_mesh.copy())
    bpy.context.scene.collection.objects.link(raw_obj)
    raw_obj.hide_set(True)
    want = target * cfg["cut_share"]
    zones = [(c, rad) for c, rad in face_zones(negatives, cfg["face"])]
    cuts, seam = 0, (0, 0)
    t_union = 0.0
    shells = []  # the union path: crisp parts that touch neither the core nor a part that does (a halo, a flower) join as they are
    best = None  # the union path: (total, mesh, seam, cuts, core) of the fullest build under the budget
    for _ in range(4 if union else 1):
        for _ in range(4):
            skin.data = raw_mesh.copy()
            if not (cfg["core_remesh"] == "quadriflow" and quadriflow(skin, raw_obj, want, cfg, field)):
                decimate(skin, want, zones=zones, detail=cfg["face"]["detail"], fine=fine_share, fine_detail=cfg["fine_detail"])
                skin.data.validate()
                if cfg["relax"]:
                    relax(skin, raw_obj, cfg["relax"],
                          keep=None if facet_tree is None else (lambda co: distances(facet_tree, co) < cfg["flat_eps"]))
            cuts = cut_slots(skin, field, region) if cfg["cut"] else 0
            final_skin = tri_count(skin)
            if final_skin <= target and (method != "hybrid" or final_skin >= 0.93 * target):
                break
            want *= 0.97 * target / final_skin  # down when over; up when QuadriFlow undershot (it counts loosely)
        if not union:
            break
        # the union: slots on the core first (the crisp parts carry their own), then the crisp meshes in, then the seam and the normals
        t_u = time.time()
        smooth_all(skin)
        assign_slots(skin, mats, field, region, index)
        core_tree = bvh_of([mesh_data(skin)])
        for o in shells:
            bpy.data.objects.remove(o)
        objs = crisp_objects(crisp, make_ribbons(), mats, cfg, height)
        joined, shells = touching(objs, field, cfg)
        hard = [o for o in joined if not has_collar(o.name.split(".")[0], crisp, cfg)]
        soft_tree = bvh_of([mesh_data(o) for o in joined if o not in hard] or [([], [])])
        hard_tree = bvh_of([mesh_data(o) for o in hard] or [([], [])])
        flat_joined = [mesh_data(o) for o in joined if o.get("flat")]
        flat_tree = bvh_of(flat_joined) if flat_joined else None
        unioned = [o.name for o in joined]
        union_into(skin, joined, cfg["boolean"])
        seam = seam_pass(skin, core_tree, soft_tree, hard_tree, field, cfg, flat_tree=flat_tree, facet_tree=facet_tree)
        t_union = time.time() - t_u
        total = tri_count(skin) + eye_tris + sum(tri_count(o) for o in shells)
        if os.environ.get("SCULPT_DEBUG"):
            print("  core %d (target %d) -> union %d (%s) + shells %d (%s) + eyes %d = %d" % (
                final_skin, target, tri_count(skin), " ".join(unioned), sum(tri_count(o) for o in shells),
                " ".join(o.name for o in shells), eye_tris, total))
        if total <= cfg["tris"] and (best is None or total > best[0]):
            best = (total, skin.data.copy(), seam, cuts, final_skin)
        gap = cfg["tris"] - total
        floor, cap = cfg["core_min"] * cfg["tris"], cfg["core_share"] * cfg["tris"]
        if total > SR.TRI_BUDGET:  # over the hard cap, not merely over `tris`: the core may go below its usual floor (a quill-heavy creature)
            floor = min(floor, cfg["core_hard_min"] * cfg["tris"])
        if not cfg["budget_check"] or 0 <= gap <= 0.05 * cfg["tris"] or (gap > 0 and target >= cap) or (gap < 0 and target <= floor):
            break
        # move the core toward what the budget leaves (QuadriFlow's count is not monotonic in its target, so keep the best fit)
        target = max(floor, min(cap, final_skin + gap - 10))
        want = target * cfg["cut_share"]
    if union and best is not None:
        last = tri_count(skin) + eye_tris + sum(tri_count(o) for o in shells)
        if last > cfg["tris"] or best[0] > last:  # the last round is over the budget, or an earlier one filled it better
            skin.data = best[1]
            seam, cuts, final_skin = best[2], best[3], best[4]
    bpy.data.objects.remove(raw_obj)
    if facets is not None:
        bpy.data.objects.remove(facets)
    if not union:
        smooth_all(skin)
        if cfg["field_normals"]:
            set_field_normals(skin, field)
        assign_slots(skin, mats, field, region, index)
    kit.parts.append(skin)
    kit.parts += shells
    for p in meshes + sep_parts:
        kit.add(p)
    for slot, ob in ribbons:
        kit._take(ob, slot, True)
    obj = kit.join(sid)
    used = {p.material_index for p in obj.data.polygons}
    if used != set(range(len(mats))):
        raise RuntimeError("unused slots: %s" % ", ".join(mats[i][0] for i in sorted(set(range(len(mats))) - used)))
    lo, hi, scale = SB.fit(obj, height)
    tris = tri_count(obj)
    if tris > SR.TRI_BUDGET and cfg["budget_check"]:
        raise SB.OverBudget("%d triangles is over the %d cap" % (tris, SR.TRI_BUDGET))
    uv_project(obj)
    shade = SB.paint_gradient(obj, mats, SR.SURFACE["gradient"])
    tiled = SB.tile_uvs(obj, mats, SB.textures_of(folder), luau_tables.load(str(SB.TEXTURES)))
    bpy.ops.export_scene.gltf(filepath=str(folder / ("%s.glb" % sid)), export_format="GLB", export_apply=True, export_animations=False,
                              export_yup=True, use_selection=False, export_materials="EXPORT", export_lights=False, export_cameras=False,
                              export_vertex_color="ACTIVE")
    bpy.ops.export_scene.fbx(filepath=str(folder / ("%s.fbx" % sid)), use_selection=False, apply_scale_options="FBX_SCALE_ALL",
                             mesh_smooth_type="FACE", bake_anim=False, add_leaf_bones=False, path_mode="AUTO")
    seconds = time.time() - t0
    update_files(folder, sid, rec, tris, hi - lo, method, seconds, cfg["face"]["mood"])
    info = {"tris": tris, "raw": raw_tris, "height": hi - lo, "fit": scale, "elements": len(field.items), "cuts": cuts, "seconds": seconds,
            "t_field": t_field - t0, "t_poly": t_poly - t_field, "gradient": shade, "tiled": tiled, "skin_tris": final_skin,
            "mood": cfg["face"]["mood"] or "-", "crisp": len(crisp), "crisp_tris": crisp_tris, "collars": collars, "seam": seam, "t_union": t_union, "facets": faceting(obj)}
    return info


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    ap = argparse.ArgumentParser(description="Build species as one fused skin (prototype)")
    ap.add_argument("--species", required=True, help="comma list of ids")
    ap.add_argument("--models", required=True, help="a SCRATCH copy of the model folders (written in place; never assets/models)")
    ap.add_argument("--method", default="metaball", choices=("metaball", "remesh", "hybrid"))
    ap.add_argument("--set", action="append", default=[], help="override a number: key=value (e.g. res=0.03 or face.sink=0.3)")
    return ap.parse_args(argv)


def parse_overrides(items):
    out = {}
    for it in items:
        key, val = it.split("=", 1)
        try:
            value = json.loads(val)
        except ValueError:
            value = val
        if "." in key:
            a, b = key.split(".", 1)
            out.setdefault(a, {})[b] = value
        else:
            out[key] = value
    return out


def main():
    args = parse_args()
    models = pathlib.Path(args.models).resolve()
    if models == (SB.ROOT / "assets/models").resolve():
        raise SystemExit("refusing to write into assets/models: pass a scratch copy with --models")
    override = parse_overrides(args.set)
    failed = []
    for sid in SR.ids_for(args.species):
        try:
            i = build(sid, models, args.method, override)
            extra = ""
            if args.method == "hybrid":
                extra = "  crisp=%d (%d tris before the union) collars=%d seam=%d soft, %d hard; union %.1f s" % (
                    i["crisp"], i["crisp_tris"], i["collars"], i["seam"][0], i["seam"][1], i["t_union"])
            print("%-10s %s mood=%s tris=%d (skin %d, raw %d) height=%.2f fit=x%.3f elements=%d cuts=%d facets=%.1f/%.1f  %.1f s (field %.1f, "
                  "polygonize %.1f)%s" % (sid, args.method, i["mood"], i["tris"], i["skin_tris"], i["raw"], i["height"], i["fit"], i["elements"],
                                         i["cuts"], i["facets"][0], i["facets"][1], i["seconds"], i["t_field"], i["t_poly"], extra),
                  flush=True)
        except Exception as exc:  # noqa: BLE001
            import traceback
            traceback.print_exc()
            failed.append(sid)
            print("%-10s FAILED: %s" % (sid, exc), flush=True)
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    main()
