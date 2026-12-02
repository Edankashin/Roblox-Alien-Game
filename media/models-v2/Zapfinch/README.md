# Zapfinch, the B63 pilot rebuild (round 4, 2026-12-02)

Built part by part by five Sonnet builders (body and legs, head and beak, crest, tail fan, wings) from `spec.json`, assembled by `tools/voxel/assemble.py`, checked by three Sonnet checkers (colour, silhouette, size) with `tools/voxel/checks.py`. Not in the game: `assets/models/Zapfinch` is untouched until Ethan approves.

- 13,026 cells at 0.0625 studs, 10,858 triangles, 3.44 studs tall, 12 colours from the reference palette.
- Silhouette overlap with the reference (IoU): front 0.70, back 0.70, side 0.60; colours within delta E 6 of the reference.
- Rounds: 1 everything too big and too yellow, wings splayed, fan a flat plank; 2 sizes and colours fixed; 3 fan moved onto the back, body deepened; 4 the fan a deep plume, antennae sweeping back.
- Still open: finer feather tips and trim plates, a larger body under the fan, the rig rows for `Rigs.luau` (movers crest, tail, wingL, wingR), the face blink (the eyes are cells now, not the face plate), and the field model (2x2x2 merge) for wild spawns.

`src/` holds the builders' scripts (re-run any of them, then `$BPY tools/voxel/assemble.py --work <dir>`).
