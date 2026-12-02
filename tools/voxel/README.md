# tools/voxel: the B63 alien rebuild pipeline

Decision B63 ([[Decisions]] in the vault): every alien is rebuilt to the approved Zapfinch benchmark, part by part, then checked three ways.

1. **Plan** (coordinator): `work/<Id>/spec.json`: the cell size (0.0625 studs for the close model), the frame, the palette hexes, each part's anchor box and pivot; the references in `work/<Id>/ref/` (concept, sheet, turnaround crops) and their masks (`cutout.py`).
2. **Build** (one Sonnet agent per component): a script writes `work/<Id>/parts/<part>.json` with `vox.Part`; each builder checks its part alone with `assemble.py`.
3. **Assemble**: `$BPY tools/voxel/assemble.py --work work/<Id>`: GLB (Body, Glow, one object per mover on its pivot; Y up, facing -Z, origin at the bottom centre), the palette atlas, unlit `flat_<view>.png` renders with exact colours, a lit three-quarter, `report.json`.
4. **Check** (three Sonnet agents): colour (`checks.py palette`, `colours`: every hex against the reference palette), shape (`checks.py iou`: the silhouette over the reference mask per view, with an overlay picture), size (`checks.py parts`, `measure`: each part's proportions against the reference). Builders fix what the checkers report; repeat until it passes.

`$BPY` is a Python with the `bpy` module (cloud: a `uv` venv with `bpy` 5.0.1); `cutout.py` needs `rembg` and `onnxruntime` in the same venv. Nothing here writes under `assets/`: a model replaces the game's only after Ethan has seen it.
