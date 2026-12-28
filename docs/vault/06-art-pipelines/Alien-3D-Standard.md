# Alien 3D Standard (Round 19B, extended in 19C)

> **2026-12-28, owner decision (R-ASK-036):** the Zapfinch built to this standard (Rounds 19B and 19C) is rejected as a downgrade from the concept art and from the previous in-game model. Do not extend this standard to any other species, do not upload a mesh, and do not start another Zapfinch design until the owner gives the direction. Every version is kept; comparison in `docs/production/reviews/r19c_media/zapfinch_compare/`. The dev build shows the original cube model (`data/AlienModelVersion`, "Original").

The modelling standard set by the owner's Zapfinch study (`reference/round19b/Verdant19B/Zapfinch/`, git-ignored). It replaces the microcube shell look for species rebuilt under it. Related: [[Art-Pipelines]], [[Dev-Model-Override]], [[Blocky-Style]], [[Character-Pipeline]].

## What the standard asks

- Strong primary volumes (one real body block), a limited number of stepped accents, chamfered edges. No shell of small cubes.
- A readable rear: rump, tail or pack in at least three colours. Players follow aliens from behind.
- A readable face on the front: large dark eyes with a highlight, a mouth or beak, nothing that reads as a nose plate or goggles.
- Feet that sit on the ground, tucked under the body.
- Static geometry joined by animated group (Body, legs, wings, tail, leaves, antenna), pivots at the joints.
- Judged at 96 px (the Codex tile) as well as up close.

## Pipeline (`tools/alien3d/`)

1. `species/<name>.py`: one spec, a list of chamfered blocks in animated groups. Spec axes are Blender's: x is the viewer's right, -y is the face, z is up.
2. `blender -b -t 4 -P tools/alien3d/blender_build.py -- <name> media/models-v4/<Id>`: builds the meshes, removes faces buried inside another block, joins per group, sets origins at the pivots, exports `<Id>.glb`, renders front, turn, side, rear, rear three-quarter, top and a 96 px Codex view.
3. `python3 -I tools/alien3d/sheet.py media/models-v4/<Id> <Id> out.jpg`: a six-view sheet for review.
4. `python3 -I tools/alien3d/build.py`: writes `dev/models19b/<Id>.rbxmx` out of plain Parts (nothing uploaded) and the generated `src/shared/data/Rigs19B.luau` (rig rows, eyelids, heights).
5. In a dev build with `Flags.Round19B`, `Services/Models.installDev` puts those models in place of the species' model with the attribute `Model19B`; `World/RigAnimator` reads their rig rows from `Rigs19B`.
6. `tools/tests/test_alien3d.py` holds the limits (block budget, ground contact, pivots, eyes on -y, rear colours, Parts only).

## Review method

- Compare every view against the reference sheet, then give the sheet to an independent reviewer who has not seen the spec. Apply its box-level corrections and render again.
- Then look at the model in Studio (front and rear on a plain stage, and in the world at catch distance). A render is not gameplay.
- First round scores from the independent reviewer (front, rear, silhouette out of 10): Zapfinch 8, 7, 8; Moop 5, 5, 4; Otis 5, 8, 6. Its corrections were applied the same day (Moop: tapered leaves, stepped crown, smile, moss tufts, tucked feet; Otis: round dome frame, saturated octopus with glowing eyes, branching crack near the rim, star plate, strap frame, curled feet; Zapfinch: inner feather row, solid iris, bigger yellow feet, thicker antennae). The second-round sheets have not been scored by a reviewer yet.

## Limits found

- The GLB is a candidate only. Turning it into MeshParts needs an upload, which is not authorised, so Studio plays the Parts version (95 to 146 Parts a species). That is heavier than one MeshPart per group; do not spawn dozens until the mesh route is approved.
- A chamfer of 0.14 or more becomes three crossed boxes in the Parts version; smaller chamfers are dropped.
- Glass (Otis's dome) is a transparent Part; faces behind it are kept.
- An older candidate load could replace a 19B model after install; `Models.luau` now skips a species whose installed model carries `Model19B`.

## Roster status

Rebuilt: Zapfinch, Mossbop (Moop), Otis. Every other species is still the older model and is flagged unreviewed against this standard; the audit sheets are in `docs/production/reviews/r19b_media/aliens/`.

## Round 19C additions

- **Version switch.** The 19B specs stay as `species/*19b.py`; the revised ones are `species/zapfinch.py`, `moop.py`, `otis.py`. `build.py` writes `dev/models19b` + `Rigs19B.luau` and `dev/models19c` + `Rigs19C.luau`. With `Flags.Round19C` on, `Services/Models.installDev` puts `DevModels19C` over the 19B models (they carry `Model19B` and `Model19C`); `World/RigAnimator` reads `Rigs19C`. Flag off: 19B exactly.
- **Caster limit.** In the Parts export only the 6 largest opaque, non-glowing volumes per model cast a shadow (shadow cost; was 95 to 134 casters). Glass and Neon never cast. `test_alien3d.py` caps casters at 8.
- **Glass rule.** One big clear front pane so the face is seen through one window, Transparency 0.75 to 0.8 with a slight tint, seams only under frame ribs, a thin highlight sliver. Six stacked slabs at 0.5 to 0.6 smeared and hid the face (blind review 1, Otis lost to 19B). Never put seams across a face.
- **Mesh candidates.** `blender -b -P tools/alien3d/blender_build.py -- <module> media/models-v4/<Id>/mesh_candidate mesh` writes one GLB, meshes joined per animated group, pivots at joints, real chamfers kept, buried faces and fully enclosed blocks removed (`core.buried_faces`, `core.fully_enclosed`, tested), and `stats.json` with triangles before and after. Mode `game` renders the 25 stud, 1280 x 720 gameplay view. Still not uploaded.
- **Blind review method.** `tools/alien3d/blind_sheet.py` makes A/B sheets (19B against 19C, random sides, key in `key.txt`), with front, rear, side, three-quarter, gameplay distance and Codex size beside the approved art. A reviewer who has not seen the key writes `r19c_alien_blind_review_N.md`; its geometry instructions go into the next pass. Pass 2 sheets: `blind2_*.jpg`, `key2.txt`.
- **Moop curiosity.** `data/MoopCurious.luau`; see [[Alien-3D-Standard]] code in `WildBehavior` and `RigAnimator` (client only, cosmetic, Round19C).
