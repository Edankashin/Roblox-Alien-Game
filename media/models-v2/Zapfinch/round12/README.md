# Zapfinch round 12 (2026-12-03): the generated model rebuilt as cubes, painted from the reference

Not in the game. `assets/` and `src/` untouched, nothing uploaded, nothing committed. Scripts are in `tools/voxel/gen/` (`zap_*.py`, `zap_round.sh`).

## Result
- `Zapfinch_r12.glb`: 61,435 quads = 122,870 triangles (coplanar same-colour faces merged; the 20k target was not reached, see below), 14-colour palette atlas (`Zapfinch_r12_atlas.png`, nearest sampling), bird turned back to face -Y, centred, feet on y = 0, 0.89 x 0.96 x 0.90 units.
- `Zapfinch_r12_cubes.npz` / `Zapfinch_r12_cubes.json`: the cube source (60,033 cubes: i, j, k, palette index; cube edge 0.00842 model units; origin; grid yaw -36 degrees; albedo palette).
- `compare_final.jpg` (= `compare_r13.jpg`): reference cut-out left, model render right, same frame, white background. `contact_sheet_all_rounds.jpg`: every round. `checks_final.json` (= `checks_r13.json`): the three checks. Every round's `compare_rN.jpg`, `checks_rN.json`, `rN_*` files are kept (rounds 1 to 13; round 1's first picture is `compare_r1_first.jpg`).

## Pose (fitted on silhouette overlap with the bird-only reference mask, `ref_mask.png`)
- Orthographic best: az 298, el 7, roll -2, overlap 0.865 (the old 15-degree grid gave 0.78 with the base in). Perspective is better: **az 300, el 15, roll -1, camera distance 3.0 model heights (lens about 83 mm on 36 mm sensor), overlap 0.887** (distance 1.0: 0.81, 1.5: 0.865, 2.0: 0.883, 5.0: 0.881). Azimuth was searched in 2-degree and elevation in 2-degree steps from 270 to 360 and 8 to 46 (the whole circle gave a mirror-image answer that shows the back of the fan; the reference shows its face). Framing: 786 px per model unit, centre (553, 486) in the 1024 reference frame (`pose_full.json`).
- Cube grid yaw: -36 degrees about the vertical axis (`zap_gridfit.py` finds the yaw where cube borders sit on the reference's colour borders; the within-cube colour variance drops 8 percent at -36 and is flat elsewhere). So the reference's cube grid faces the camera at about az 264.

## Cube size
Reference cubes are not one size: head and beak about 11 to 12 px, tail discs about 8 px, body feathers 5 to 6 px. I used one size: **108 cubes tall = 6.6 px on the reference frame** (84 and 96 tall were tried: chunkier look but the silhouette falls to 0.935 and the eye is 2 cubes wide). Head and beak still show smaller cubes than the reference's.

## Palette
Albedo palette (14, what the cubes carry): 5FF0EF 4ADCED 37C4DE 2AADD2 52ACA5 9AE0D0 (cyans, teal, mint), FBE93F FED93C F3C133 (yellows), F4F3F4 E1E7EE (whites), 6FCB5A 8FD67C (iris), 1B1C1B (lashes, pupil). Taken from the reference de-shaded by the render's own face shading, then lit by the render; the reference's lit palette (kmeans over flat-colour pixels) is F7F3F3 E2AF2C 2BB0D9 ECD54F 3DC6D3 DCDCE3 F8C936 1E8EA7 F8E73F 43D2EB FAD938 2FB4CE 58E5E8. **60.6 percent of the model's flat-colour pixels lie within delta E 6 of a reference palette colour, 84.2 percent within 10 (median 5.1).** The 6 target was not met for every cube.
- Light: Cycles, Standard view transform (not Filmic/AgX), warm key (1.0, 0.90, 0.72) from upper left front, cool soft fill, cool-white ambient (gives the ambient occlusion between cubes), gain 1.2.

## Method (what each round fixed)
Mesh to points (`zap_export.py`, `zap_sample.py`, 2M textured surface samples) -> grass base removed by colour (grass green, yellow-green, dirt brown) plus a feet-footprint test, not a flat cut (`zap_clean.py`; the toes stay) -> camera fit (`zap_fitcam.py`, `zap_pose.py`) -> screen-space flow warp of the point cloud onto the reference (colour-class maps, 5 passes, `zap_warp.py`: overlap 0.889 -> 0.982) -> voxelise (`zap_cubes.py`) -> carve and fill at the reference camera (`zap_paint.py`) -> white shade pass in Blender -> paint every cube the camera sees from the reference pixels (de-shaded, snapped to the palette, majority per cube) -> lit render -> three checks (`zap_checks.py`).
1. First paint from the generated texture alone: overlap 0.95 after the warp but muddy colours.
2. Ring of pale cubes around the outline: reference edge pixels excluded from painting.
3. Holes and gaps: carve cubes seen only outside the outline, add cubes where the reference has figure and the model none.
4. Cube grid turned -36 degrees to the reference's.
5 to 8. 84, 96, 108 tall tried; palette fixed to clean albedo colours; stray dark cubes removed except at the eye; hidden-side colours smoothed (fewer faces).
9. New reference mask that keeps the far foot's toes.
10 to 13. Cavities (black specks) filled; carve threshold 0.5 trims the cube halo; gain 1.2. Round 13 is final.

## Final numbers (round 13, `checks_r13.json`)
- SHAPE: whole-figure overlap 0.964 (frame-exact), 0.960 normalised (checks.py way); target 0.92 met. Per-part box overlap: head 0.98, beak 0.92, eyes 1.00, body 0.99, legs **0.83 (below 0.85)**, crest 0.98, tail 0.97, wing 0.99, trim 1.00.
- SIZE: every part's width, height and centre within 0.5 percent of the whole figure (target 4); target met.
- COLOUR: worst top-4 delta E 9.7 (target 8). Parts over 8: legs 9.1 (the shaded yellow), crest 8.5 (white), trim 9.7 (the lit white). Head 7.8, beak 4.6, eyes 5.5, body 6.8, tail 7.4, wing 7.2.
- Checks measure flat-colour pixels only (3x3 Lab range under 7), so cube-edge blends do not count against either picture.

## Remaining differences (plain words)
- Cube relief: the reference fan is a stack of clean flat planes with crisp stepped edges and bold ring panels; ours has the right colours and pattern places but the surface behind the paint is the generated mesh bent by the warp, so the rings are softer and the fan face is busier. The head is a rounded wedge, not the reference's flat-topped box.
- Cube size is one value; the reference's head and beak use bigger cubes than its body.
- Legs are thicker than the reference's (silhouette 0.83).
- Seen from other angles the back and far side come from the generated texture and the warped mesh, not from a reference picture; they look right but were not checked against one.
- Triangles: 123k, not under 20k. The painted pattern is irregular, so same-colour faces rarely merge into big rectangles; a 20k mesh needs about 60 cubes tall or hand-built flat planes for the fan.
- The three checks are not all green (colour 9.7 vs 8, legs 0.83 vs 0.85); I can still name visible differences at a glance (fan ring panels, head box, leg thickness), so by the owner's rule this is not finished.
