# Zapfinch round 7 (Mac, 2026-12-02): photo-to-3D base, voxelized and cleaned

The generated mesh (`../generated/Zapfinch_gen.glb`, TRELLIS) put through `tools/voxel/voxelize.py` at 60 cells tall (0.0625-stud cells, 3.8 studs), then `tools/voxel/clean.py`:

    blender -b --python tools/voxel/voxelize.py -- media/models-v2/Zapfinch/generated/Zapfinch_gen.glb WORK --height-cells 60 --palette WORK/spec.json --eye-box=-9,31,-26,9,37,-19 --lift 1.15
    python3 -I tools/voxel/clean.py WORK/parts/body.json --ground 2 --mirror neg --mode 2 --keep=-9,29,-26,9,35,-19
    blender -b --python tools/voxel/assemble.py -- --work WORK

- **Silhouette against the benchmark: IoU 0.818** (round 6, the component method: 0.64), missing 10.5%, extra 9.5%, width to height 1.10 against 1.12. The camera is the old `bench` view, not tuned.
- 46,232 cells, 26,012 triangles, 14 colours. The palette gained `steel`, `steel_dark` and `ink` for the machinery behind the neck. One piece (no movers split yet).
- What `clean.py` fixed: the generator's shadow disc under the feet, left-right asymmetry (mirrored), colour speckle.
- **Still short of the benchmark:** the ringed panels on the fan and the feather texture on the body are flat (one cyan, one yellow), the eye is small, the trims are soft. At 60 cells the texture's rings do not survive. Next: paint the detail part by part on this base (the builders), and bake colours into a texture so triangles stop growing with detail.
