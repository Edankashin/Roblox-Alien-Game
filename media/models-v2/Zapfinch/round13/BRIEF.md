# Zapfinch round 13: one part per worker

Rules: do NOT commit, upload, call outside services, or write under assets/ or src/. Write only inside your own folder
`media/models-v2/Zapfinch/round13/parts/<your part>/`. Other part workers run at the same time on an 8 GB Mac: one Blender at a
time per worker, renders 768 px or less, Workbench or Eevee while iterating. Python: `python3 -I` (PIL, numpy). Blender: `blender -b --python`.

Read first: `media/models-v2/Zapfinch/round12/README.md` (pose, grid, palette, scripts `tools/voxel/gen/zap_*.py`) and LOOK at
`media/models-v2/Zapfinch/round12/compare_final.jpg` (reference left, round 12 right).

Reference: `media/redesign-2026-12/alien/references/Zapfinch-approved-original.jpg`, cut-out `media/models-v2/Zapfinch/benchmark_cut.png`,
bird-only mask `round12/ref_mask.png`, part boxes `media/models-v2/Zapfinch/bench_boxes.json`.
Base model: `round12/Zapfinch_r12_cubes.npz` (ijk, col index, size, origin, palette; grid yaw -36; fitted camera in `round12/pose*.json`).

Why round 12 was refused: outline and colours match, the BUILD does not. One small cube size (6.6 px) painted per pixel gives a
speckled, noisy surface; the reference is clean flat planes and stepped edges made of bigger cubes (head and beak 11 to 12 px, tail
discs about 8 px, body feathers 5 to 6 px) with deliberate patterns.

Your job: rebuild YOUR part by construction, not by sampling noise.
1. Select the base cubes of your part (project cube centres through the fitted camera into your reference box; use depth to leave
   other parts alone). Save `selected.npy` (indices into the base cubes) so the assembler can remove them.
2. Study the reference crop of your part at 4x zoom: count its cubes, list its planes, steps, pattern cells and colours (hex from the
   reference). Write that down in `notes.md` before building.
3. Build the part as BOXES on the base grid: each box = min corner i,j,k, size di,dj,dk (cube multiples so big cubes are real big
   blocks), palette index (you may add palette colours taken from the reference; list them). Flat faces stay flat; patterns are
   whole cells of one colour; no speckle. Use the base cubes only as a guide for depth and position. The side away from the camera
   mirrors or continues the visible design sensibly.
4. Render base-minus-selected plus your boxes at the fitted camera with the round 12 lighting, crop to your box, put reference crop
   and model crop side by side at 4x (`compare_rN.jpg`), LOOK, list differences, fix. At least 5 rounds. Also render your part from
   the opposite side and from above once, to prove it is solid and sensible in 3D.
5. Checks each round into `checks_rN.json`: silhouette overlap inside your box (target 0.9), top-4 colours delta E (target 8),
   width/height/centre vs the reference (within 4%), and cube size on screen vs the reference's for your part (within 15%).
Deliver: `boxes.npz` (mins, sizes, col, palette), `selected.npy`, `compare_final.jpg`, `notes.md`.
Report under 120 words: numbers, what still differs, honestly.
