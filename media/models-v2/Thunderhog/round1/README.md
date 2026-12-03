# Thunderhog round 1

Reference: `benchmark_clean.png` (hero cut-out, grass removed by colour, 570x550). Target: `compare_final.jpg` (reference left, model right, same scale, white).

## Method (differs from the brief; read this)
The generated mesh (`generated-2026-12-03/Thunderhog`) was fitted with `fit_render.py` (best IoU 0.83, az 300, el 5, coarse 15 degree steps, ortho): its spike mane is scattered and its details are blurry, so it was NOT used as the shape source.
Instead the cubes are rebuilt from the reference picture itself (`scripts/build.py`): one cell = 6 reference px, cell colour = dominant palette colour of the cell (median-filtered, salient colours weighted in eye/snout/tusk), glow cells removed (the electric glow is an effect, not modelled), lone-cell noise smoothed within a colour family, then each cell is extruded in depth by a per-part profile (`bench_boxes.json`, z = [centre, half-depth, ell|flat], in 8px-cell units). Legs, ears, tusks, disc and bolt get mirrored slabs on the far side; gold trim gets +1 relief. Inner layers of thick slabs use a smoothed colour. So the picture matches by construction; the third dimension is invented (not from the reference).

## Pose, cube size, palette
- Pose: orthographic, azimuth 0 (+-2), elevation 2 to 4 (render uses 4). `pose_scan.json`: best ortho el 2 IoU 0.924, perspective best 0.922 (c=8 test cubes), so ortho kept. The model is built from the projected picture, so its own pose is by construction side-on.
- Cube size: the reference has no consistent lattice (perspective; edge-energy and colour-purity scans show no peak); visible blocks are about 8 to 10 px, face details 4 to 6 px. Built at 6 px (90x90 cells, 86k cubes, 28.7k shell cubes) to keep eye, tusk, nostrils and bolts readable. Cubes are sharp, no bevel.
- Palette (14): EFE9EA 132A6D 1B4DB3 F9D70D BFB3D1 308DE5 8691D1 6D6C90 131C3B F4B40A 62CEF6 CF830F 4C5ACD FDA5AA. From `checks.py palette --k 14` with two entries swapped for periwinkle (flank plate) and violet-blue (far ear). 35 percent of reference pixels are still more than dE 12 from the palette (the picture has shaded in-between blues); each cube takes the nearest entry, no dE-6 exception.

## Rounds (checks_rN.json, compare_rN.jpg, contact_sheet.jpg)
- r1 8px cells, no smoothing: IoU 0.898, noisy pixel look. r2 5px grid: 0.926 but 144k cubes. r3 glow removal, relief, edge lines.
- r4 family smoothing. r5 6px grid. r6 salient colours for eye/snout/tusk, el 3. r7 el 10 rejected (messy top faces, IoU 0.897).
- r8 median-filtered colours (less grain). r9 stricter colour check (top 4 share within 0.10). r10 nostril edits, inner-layer colours, GLB export.
- r11 8px cells tried and rejected (loses eye/tusk detail). r12 colour check groups the two navies. r13 palette swap (periwinkle, violet). r14 final: relief on gold only. r15 per-cube highlight strips tried and rejected (brick look).
- Alignment: model render is fitted to the reference by scale and shift search (scale 1.02, 4 px), the same for all rounds.

## Final numbers (checks_final.json = r14)
- SHAPE: whole IoU 0.929 (target 0.92, pass). Per part IoU >= 0.85: 15 of 16 (far_ear 0.745 fails; leg_front 0.86, leg_mid 0.88, leg_rear 0.89 are the next lowest).
- SIZE: width, height, centre of every part within 4 percent of the figure: 16 of 16 (worst 0.015). Note alignment is a fit, so this check is easy.
- COLOUR: per part, each of the reference's top 4 colours must appear in the model's top 6 within dE 8 and with share within 0.10: 14 of 16 pass. Fails: far_ear (violet share 0 vs 0.10; model has too much blue/yellow), emblem (gold share 0.42 vs 0.29). Pixel-level palette agreement in the overlap is only 0.57, because lit shading moves cubes between neighbouring palette entries.
- Triangles: 24,324 after merging same-colour coplanar faces (over the 20k target). Size 4.45 x 4.5 x 1.8 m at 0.05 m per cell; feet on y=0, centred in x and z; vertex colours (linear), no texture.

## Remaining differences (honest list)
1. The model reads as fine pixel art from the front; the reference has bigger-looking cubes with strong per-cube light and dark edges and a 3/4 view where cube tops show. Depth here is a few extruded slabs, so tops, bevel-like highlights and the crisp chunky relief of the reference are missing at the hero pose.
2. Tusks, eye, emblem and bolts are readable but coarser than the picture (6 px cells against 3 to 5 px details); the reference plate colour variation (periwinkle shades) is flattened.
3. The electric glow outline, white sparks and the thin blue lightning rim on the left were dropped on purpose; this costs about 2 points of IoU.
4. Far ear is wrong in colour and shape (violet cube not matched).
5. Side, back and 3/4 views (`glbview_*.png`) are only a plausible extrusion: column colours run through the depth, the far flank is a mirror of the near flank, the mane is a fan of slabs. Not checked against the turnaround panels beyond a glance.
6. The Blender look-render of the GLB (`glbview_front.png`) was not tuned against the reference; compare images come from the Python rasteriser (`scripts/raster.py`, warm key upper left front via face brightness, AO 10 percent, per-cube jitter 3 percent, thin seams).

## Files
`Thunderhog_r1.glb`, `Thunderhog_cubes_shell.csv` (shell cubes: i right, j up, k toward viewer, hex), `cubes.npz` (all cubes, cell colours, part map), `bench_boxes.json`, `edits.json`, `scripts/` (common, build, raster, render_r, checks_r, part_cmp, glb, blender_render, pose_scan), `compare_final.jpg`, `contact_sheet.jpg`, `checks_final.json`, `pose_scan.json`, `parts_r*/` side-by-side part crops, `overlay_rN.png` (green both, red reference only, blue model only), `fit_gen_lit.png` (generated mesh at its fitted pose).
Rebuild: `python3 -I scripts/build.py 6; EDGE=0.9 python3 -I scripts/render_r.py N 0 4; python3 -I scripts/checks_r.py N; python3 -I scripts/glb.py Thunderhog_r1.glb 0.05`.
