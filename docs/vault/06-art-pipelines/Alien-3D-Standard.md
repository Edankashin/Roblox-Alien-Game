# Alien 3D Standard (Round 19B)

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
