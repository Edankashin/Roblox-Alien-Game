# Dev model override (candidate models as plain Parts, no upload)

Owner decision, Round 8 section 1: local Studio builds show the five candidate models (Radish, Wisplet, Atlas, Frostfang, Otis) and the not-yet-uploaded Kevin and Kenshi. Nothing is uploaded, published or replaced; Bob and every other species keep their uploaded models. See [[Model-Toolchain]], [[Art-Pipelines]].

## Why Parts

Importing a GLB in Studio uploads its meshes, and Rojo cannot sync mesh data. So `tools/voxel/hand/devparts.py` rebuilds each model from the candidate GLB (the GLB is the truth, not `grid.npz`, so Wisplet round 1 matches what was kept): every quad splits into cube faces, each face takes its atlas texel colour, the cube behind it is a voxel, and each moving part's voxels are greedy-merged per colour into anchored box Parts. Result: `dev/models/<Alien>.rbxmx`, a Model with attribute `CubeModel`, WorldPivot at the origin, feet at y 0, facing +Z, one child Model per moving part (Body, legFR, ...) holding its Parts. The animator finds parts by the name of the part or any ancestor, so it animates them as the uploaded ones. Each Part carries the 180 degree turn about Y of an imported cube part (EffectsCube.PartYawDegrees). Parts are Anchored, CanCollide, CanQuery and CanTouch off.

## Build with the override

```
rojo serve dev.default.project.json        (or dev.world3.project.json, dev.home..., one per project file)
```

Models.Init (Studio only) clones every Model in `ReplicatedStorage.DevModels` into `ReplicatedStorage.Models`, scales it by `CubeAssets.Scale` like an uploaded cube model, and skips the asset load for those species. The Output shows one line: `Models: DEV MODELS (Parts, not uploaded) for N species: ...`.

Decision: the folder's existence is the switch (a dev project builds it, the shipping project does not). `Flags.DevModelOverride` (default false) only adds a warning when it is true and the folder is missing. Outside Studio nothing runs.

## Switch back

Serve or build `default.project.json` (or the plain `worldN.project.json`) instead. `DevModels` is not in any shipping project, so a normal build is untouched. If the place was saved while a dev build was connected, delete `ReplicatedStorage.DevModels` and `ReplicatedStorage.Models.<Species>` and restart.

## Add or remove a species

- Add: put the species in `DEV_SPECIES` in `devparts.py` (folder `r7_candidate` or `export`), run `python3 -I tools/voxel/hand/devparts.py <Alien>`, check the file in.
- Remove: delete `dev/models/<Alien>.rbxmx`; it then loads from its asset id.
- Regenerate all: `--all`. Regenerate the project files after a new `*.project.json`: `--projects`. Test: `python3 -I tools/tests/test_devparts.py`.

## Costs and limits

Part counts per model are in the 1000 to 4500 range (Kenshi and Otis highest); fine for a few aliens, heavy for a crowd. Colour only: no glow Neon, no per-face colour inside a merged box (a cube takes its most common face colour). If the facing or part axes look turned against the uploaded model in Studio, change `YAW_180` in `devparts.py` and rerun.

## Verified in Studio (coordinator, 2026-12-20)

- `dev/models/` is not committed (`.gitignore`): run `python3 -I tools/voxel/hand/devparts.py --all` before `rojo build dev.default.project.json -o build/X.rbxl`.
- Console prints `Models: DEV MODELS (Parts, not uploaded) for 7 species`. All seven stand on the ground in their real colours (no-VFX lineup; Radish, Wisplet, Frostfang spawned wild in World 1 with nameplates).
- Three bugs found in Studio and fixed: the attribute bool type byte (2 is string; bool is 3, which made Studio refuse the place); Color3uint8 needs the 0xFF alpha byte; Studio stores the pivot as `WorldPivotData` (an rbxmx `WorldPivot` is ignored, so the pivot fell to the box centre and sank every alien to its waist). Services/Models also sets `WorldPivot = CFrame.new()` on install.
- Open: Kenshi faces sideways (+X) in the lineup; the others face +Z. Leg swing not checked frame by frame. Part counts (1,089 to 4,416 per model) are for look checks only, not crowds.
- World lighting check: Neon Nexus/Verdant ambient is strongly teal (OutdoorAmbient 0.35, 0.55, 0.50; ColorShift_Top 0.27, 0.82, 0.63), which turns purple models blue. Judge model colours with neutral ambient; judge the world look with the world's own.
