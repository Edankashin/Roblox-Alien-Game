# Zapfinch version comparison package (2026-12-28)

Built for the owner's request to compare every existing Zapfinch against the concept art. Nothing was designed, changed, moved, deleted or uploaded. All files are copies (or `git show` extracts of older commits). Triangle counts were measured by reading the GLB files themselves.

## Versions (date order)

| Id | Name | Date | Where it lived | In game | Triangles | Colour | Moving parts | Generator | Editable source here |
|---|---|---|---|---|---|---|---|---|---|
| 01_blocky | B46 blocky cells | 2026-10-28 (first 10-05) | assets/models/Zapfinch | yes from 2026-11-01, mesh id 99753085358407 (ModelAssets); replaced by cube model 2026-12-14 | 1,202 | atlas 512x1024 + face sheet | crestL, crestR, wingL, wingR, tail, arc, bolts, FacePlate blink | tools/blocky/export_models.py, bar_w1.py, tools/blender/species_recipes.py | Python recipes; GLB, FBX |
| 03a-03j | models-v2 experiments (10 GLBs) | 2026-12-02/03 | media/models-v2/Zapfinch | never | 10,136 to 122,870 | atlas or baked texture | none (one mesh; B63 has 5) | tools/voxel/*, tools/voxel/gen/zap_*.py | scripts; round 12 cube grid json; no .blend |
| 02b_cube_pilotP1 | hand cube pilot P1 | 2026-12-09 | media/models-v3/Zapfinch/P1.glb (untracked file) | never | 19,354 | none in the GLB (white) | body, legs, tail | tools/voxel/hand/render_cli.py | recipe |
| 02_cube_pre19b | cube model (the true pre-19B in-game model) | 2026-12-09, re-exported 12-20 | media/models-v3/Zapfinch/export | yes, id 110898542274739 since 2026-12-14 (Flags.CubeModels on, Round19B off) | 2,454 | atlas 1024x1024 | legR, legL, wingR, wingL, tail | tools/voxel/hand/export.py + zapfinch/recipe.py | recipe.py, grid.npz, pivots.json |
| 04a_r19b_first | Round 19B first commit | 2026-12-27 03:25 (b660b8b3) | git history only (recovered) | Parts model behind Round19B (flag off by default) | 3,316 | 12 flat colours | wings, legs, tail | tools/alien3d | spec .py at that commit, rbxmx |
| 04b_r19b | Round 19B r19b folder | 2026-12-27 (0eda3779) | media/models-v4/Zapfinch/r19b | Parts model behind Round19B | 3,002 | 12 flat colours | wingL/R, legL/R, tail | blender_build.py zapfinch19b | spec, rbxmx, native .blend |
| 05_r19c | Round 19C | 2026-12-27 (0eda3779) | media/models-v4/Zapfinch | Parts model behind Round19C | 3,138 | 14 flat colours | same | blender_build.py zapfinch | spec, rbxmx, native .blend |
| 06a_cand3002 | mesh candidate 19B | 2026-12-27 18:11 (de2d28d6) | mesh_candidate_19b | not uploaded | 3,002 | 12 flat colours | same | blender_build.py ... mesh | spec |
| 06b_cand3138 | mesh candidate 19C | 2026-12-27 | mesh_candidate | not uploaded | 3,138 (same bytes as 05) | 14 flat colours | same | same | spec |
| 00_study | owner study (reference) | 2026-12-26 | owner package | n/a | 3,988 | flat colours, 103 nodes | none | build.py (untrusted, not run) | GLB only |

The in-game 19B and 19C Zapfinch are the stepped-Part models (`Zapfinch.rbxmx`, 134 and 143 Parts), not the GLB meshes. The renders here show the GLBs (chamfered blocks); the repo's own `Zapfinch_game.png` renders (copied in 04 and 05) show the Parts versions.

Pre-19B model confirmation: Flags.CubeModels = true, Flags.Round19B = false; CubeAssets.luau holds the cube id; the 19B models load only when Round19B is on. The cube GLB is not byte-identical to any numbered tag in media/models-v3/Zapfinch (o, X, r, A, P, S tags); it is the export.py output of the recipe. The file uploaded on 2026-12-14 (c787f1df) is also kept; the 2026-12-20 re-export has the same triangle count and a different atlas.

## Not found

- No earlier .blend for Zapfinch anywhere (repo, ~/Downloads to depth 3; only Otis, Frostfang and ship .blend files exist).
- No layered source art (PSD etc.) for the concept sheets.
- The blocky model's FBX is included; Rigs.luau rows for the blocky rig are not in the current tree.
- Round 15 and 16 of models-v2 have no GLB (textures and view sheets only, left in the repo).
- Whether the asset behind id 110898542274739 was re-uploaded after the 2026-12-20 re-export is not recorded.
- Untracked or large working files of media/models-v2/Zapfinch (npz, bake folders, hull) and the 450 candidate files in media/models-v3/Zapfinch were left in the repo, not copied.

## .blend files (blend/)

- `native_zapfinch19b.blend`, `native_zapfinch.blend`: native scenes built from the specs by tools/alien3d/blender_build.py (mesh mode) via the wrapper tools/alien3d/save_native_blend.py. They rebuild to 3,002 and 3,138 triangles, matching the GLBs. No lights or cameras.
- `<id>_glb_import.blend` for every version: made by headless glTF import of the GLB, textures packed. These are imports, not original editable files.

## Renders (renders/)

`<id>_<view>.png`, views front, front34, side, rear34, rear; 768x768, orthographic scale 3.4, camera 10 degrees above the horizon, height normalised to 2 units, centred on the vertex bounding box, feet at Z=0, two sun lamps, mid-grey world, ground disc, Cycles 64 samples CPU with denoising, Standard colour management. Yaw: 180 for 01_blocky and 02_cube_pre19b (they face -Z in glTF); 0 for all others. Fronts and sides were checked by eye: the face or beak points at the front camera and to the right in the side view for every version except the white P1 (no colour or face detail, direction judged from its silhouette) and the heavy TRELLIS-derived meshes, where the face is partly hidden by the fan.
Observed in renders: P1 is white because the GLB has no colour data; generated-2026-12-03 includes a grass base; TRELLIS and v7 have loose cells or shadow artefacts under the model; round 12, 13, 14 fronts show the body behind a dense fan so the face is small.
Sheets: `zapfinch_all_versions_sheet.jpg` and `zapfinch_vs_concept.jpg`.

Commands (repo root):

    /opt/homebrew/bin/blender -b -P tools/alien3d/compare_render.py -- --glb <glb> --name <id> --out renders --yaw <0|180> --samples 64 --res 768 --save-blend blend/<id>_glb_import.blend
    /opt/homebrew/bin/blender -b -P tools/alien3d/save_native_blend.py -- zapfinch19b <scratch dir> blend/native_zapfinch19b.blend
    /opt/homebrew/bin/blender -b -P tools/alien3d/save_native_blend.py -- zapfinch <scratch dir> blend/native_zapfinch.blend
    python3 -I tools/alien3d/compare_sheet.py reference/zapfinch_comparison_2026-12-28

New repo files: tools/alien3d/compare_render.py, compare_sheet.py, save_native_blend.py.
Each version folder has a SOURCE.md. SHA256SUMS.txt lists every file.
