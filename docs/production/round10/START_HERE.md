# Catch an Alien • Round 10 model studies

Start with **Frostfang-and-Otis.png** for a six-view comparison. The two new assets are independent 3D interpretations of the project art. Each row is rendered from a single Blender scene at constant orthographic scale. The game build and the Round 9 candidate were unavailable for this study. Model acceptance remains open.

**For Claude Code** read **CLAUDE_TASK.md** alongside the current repository instructions. Keep the project’s model IDs, approvals, assets, tests and other work intact. The local GLBs can be evaluated immediately without a Roblox upload.

## What to open

| Asset | Purpose | Triangles | Objects | Materials |
| --- | --- | ---: | ---: | ---: |
| Frostfang/Frostfang_head.blend and Frostfang_head.glb | Editable head and original exchange mesh | 1,984 | 14 | 42 |
| Frostfang/Frostfang_head_palette.glb | Head import trial with shared color texture | 1,984 | 14 | 1 |
| Otis/Otis.blend and Otis.glb | Whole static character and original exchange mesh | 3,938 | 26 | 27 |
| Otis/Otis_palette.glb | Whole character import trial with shared color texture and three glass materials | 3,938 | 26 | 4 |

Choose **one** GLB per alien. Overlaying both versions will cause surface flicker. The palette versions preserve triangle positions and use small UV color tables. Each GLB embeds its textures. The matching albedo and emission PNGs are provided for tools needing separate maps. The emission map uses a strength of 3. Individual specular variations are simplified in the palette versions. Transparency, double-sided details and glow need inspection in the destination renderer. Lower material counts alone do not establish frame rate.

Each renders folder contains lossless 1,280 × 1,280 front, three-quarter and side PNGs plus full-size JPEG previews of the hero, opposite three-quarter, rear and overhead views. There are separate detail views. See parts.json for mesh names and triangle counts. Main views are orthographic. Front is 0°, three_quarter +45°, opposite −45°, side +90° and back 180°. The hero cameras are raised slightly. Component close-ups are independently framed. No effects or game animation were applied.

## How to judge the reconstruction

**Frostfang, also labeled Tundra in the archive.** The source thumbnail is only 256 × 206 with one tusk clipped. The larger V4 board informed the white cheeks, pink ears, dark angled brows, long cream sabres and blue crystal transition. The muzzle depth, ear backs, tusk sweep and hidden skull were inferred. The board's text and dimensions are provisional. No exact 3D original was recovered. The body, primary mane and tail must come from the existing local candidate. The optional IceCollar is a transition at the neck. Omitting it leaves 1,728 triangles. Under a 4,000 whole-character goal, the remaining allowance is 2,016 with the collar or 2,272 without. Recount after joining and cleanup.

**Otis.** The 1,536 × 1,024 V4 original is the primary direction. It shows a purple pilot under cracked glass, cream and orange framing, a small lamp, a dish, star badges, cyan reactor tanks and eight walking arms. The helmet in this study is relatively clear, the arms use a regular radial layout and the small parts are simplified. Check that the glass reads in profile, the mouth is visible at play scale and all eight contacts work in motion. The crack and highlights are separate thin surface details. The pilot's little purple hands inside the dome are distinct from the eight external arms.

**Coordinate systems.** The Blender scenes use +Z up and −Y forward. The GLBs use +Y up and +Z forward. Use the project's existing transform once. If a character faces backward after import, verify the importer and target forward axis before rotating it. The authoring units are relative. Use uniform scale. Otis's feet reach Z = 0 in Blender. Align Frostfang to neck and eye landmarks. The ears, tusks, dish and arms have useful local origins. These assemblies remain unrigged and contain overlapping solids for editing. Check exposed joins, occluded geometry, glass sorting, collisions, attachment transforms and runtime cost before acceptance.

## Reproducibility and checks

The original scenes were generated in Blender 4.3.2 with authored polygon meshes. Each build script starts a fresh scene and writes files beside itself. Use a working copy and a new background Blender process. The ZIP already includes the results. No script is needed to see the models.

From that copy, the following commands optionally regenerate the files. Rebuilding writes PNGs, including for secondary previews distributed as JPEGs. The last command runs a structural check on the two versions of each mesh.

```sh
blender -b --python-exit-code 1 --python Frostfang/build_head.py -- final
blender -b --python-exit-code 1 --python Otis/build_otis.py -- final
blender -b --python-exit-code 1 --python pack_palette.py
python3 check_glb.py .
```

Delivery checks covered all four GLBs, valid triangle indices, finite vertex coordinates, per-object counts and nonzero triangle areas. Both palette GLBs were imported back into Blender. In each case all triangle positions matched the original scene by named part, rounded to four decimal places. This check compares the exports to the new scenes. It does not measure fidelity to the artwork, game performance or integration into Roblox. The archive includes SHA256SUMS for checking the initial files before any rebuild.
