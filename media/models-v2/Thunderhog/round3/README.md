# Thunderhog visual-hull cube model (round 3)

Built by `tools/voxel/gen/hull_build.py` (numpy/scipy/cv2/PIL only) from the five turnaround cut-outs plus the hero cut-out. No generated mesh.

Final = `cubes.npz` (copy of tag e0): grid 110 x 102 x 124 (96 cubes tall body + headroom), 305,384 solid cubes, one component, holes filled, 14-colour palette from the hero. Arrays: ijk (int16), col (uint8 palette index), palette (hex), size, origin (x, y, z of the grid centre/ground in cube units). Creature faces +z, y up, ground y=0.

Method: views at half of the 4x cut-outs; azimuth convention camera at (sin a, cos a), side view = +90 (snout left, left flank), 3/4 right = -35, 3/4 left = +35, back 180 (each refined within +-8 deg). Visual hull with 1 px dilated masks; 3 rounds of per-view offset/scale/azimuth refinement against the hull of the other views (front and side offsets fixed as gauge, scale bounded +-7 percent so the hull cannot shrink the grid). Hero fitted by silhouette overlap (az -33, el 5 at H96) and used to carve (dilated mask). Colour: each shell cube samples the face that best faces each view that sees it (z-buffer), then takes the consensus sample (weighted medoid in Lab over views, hero included), snapped to palette.

Rounds kept (turn_compare_r*.jpg, fits_*.json): r1 H96 el5; re0 H96 el0 (chosen); re10 H96 el10; rh112 H112 el0; rh80 H80 el0. Earlier unrecorded rounds: 3/4 azimuth 45 vs 35 vs 25 (35 best for silhouettes: side overlap 0.85 to 0.93), hero-priority vs consensus colouring, photo-consistency carving (removed ~4k cubes per pass, did not converge, dropped).

## Numbers (final, H96 el0)
Silhouette overlap (IoU): front 0.924, 3/4 right 0.913, side 0.938, back 0.933, 3/4 left 0.926 (target 0.9 met), hero 0.882 (target 0.88 met).
Colour error, mean delta E76 after 3 px blur (flat palette render): front 33.4, 3/4 right 40.4, side 18.1, back 13.6, 3/4 left 42.5, hero 25.7. Target under 12 NOT met. Floor from palette snapping alone is about 9; colouring a single view from itself gives 14 to 16.
Elevation 0/5/10 and H 80/96/112 changed these by only a few points.

## What still differs (honest)
- The hull is fat: five silhouettes cannot see concavities (between legs, under the chin, spike gaps), and the creature looks heavier and rounder than the sheet, especially in the 3/4 views where the corners between front and side faces are chamfered.
- Views disagree on the same cube (hull cubes are not on the true surface), so the colour consensus smears: the front face/badge pattern and 3/4 views are blotchy, with fine vertical streaks on flanks seen by grazing views. Delta E is dominated by this, not by palette snapping.
- Hero vs turnaround designs differ slightly (badge, ear, mane), so hero colours conflict with front colours where both see a cube.
- About 43 percent of shell cubes are seen by no view well enough (w < 0.35) and take their nearest seen colour.
- 3/4 azimuth settled near 35 degrees, not 45; the sheet's "3/4" figures are less turned than nominal.
- Next step: depth carving driven by photo-consistency with a proper surface constraint, and per-part (head, tusks, badges) repaint.

---
# Round 3b (supersedes the numbers above): `hull_patch.py`, final = tag bH

cubes.npz now stores only the SURFACE cubes (ijk int16, col uint8 palette index, palette hex, size, origin, solid_fill=True: fill the enclosed interior to get the solid model; checked equal to the solid hull). Solid cubes 243,773; stored surface cubes 37,807. Grid 110x102x124.

Steps done (rounds bA to bH, each looked at: turn_compare_b*.jpg, face_compare_b*.jpg, fits_b*.json):
1. Landmarks read by eye on the cut-outs (snout face centre, both eyes, both shoulder discs, ground line), solved in 3D (snout 0,49,50; eyes +-9.5,57,34; discs +-23,33,1 cubes) with per-view offsets/azimuths (3/4 views +-10 deg, hero az/scale +-8 deg/7 percent) plus a soft prior toward the silhouette fit. Residuals (full-res px) in fits.json: snout 2.6 to 11.7, eyes 3.6 to 16.8, discs 1.3 to 8.6. 3/4 azimuths settled at +-28, hero at -47.
2. Smoothed surface normals (gaussian sigma 2) give the view weight n.v; each shell cube gets ONE view label (max weight x bias front 1.5, side 1.2, q3 1.3; hero only where n.v >= 0.5), labels smoothed by 3 majority-vote passes over a 5-cube neighbourhood; a face override forces the Front label inside a 24-cube sphere around the snout/eyes. Colours are never averaged.
3. Colour-agreement carving (6 sweeps, outside in, delta E over 35 after palette snap between views seeing the cube at n.v >= 0.4, removal only if every silhouette stays covered): removed about 40k cubes, 285k to 244k, opens gaps under chin/between legs.
Numbers (own figure only): overlap front 0.924, 3/4R 0.867, side 0.923, back 0.932, 3/4L 0.922, hero 0.872. Delta E front 35.9, 3/4R 30.6, side 19.2, back 13.9, 3/4L 37.1, hero 32.1 (target 12 still NOT met; best earlier face-readable runs: bF front 28.9 with 3/4R overlap 0.852).
Honest differences: 3/4R overlap and the hero are below target because landmark alignment fights the silhouette fit; front face now shows brow, tusks, snout with two nostrils, but the eyes are only a dark/brown smudge (yellow iris lost to palette snap and hull depth); crown and pink ears are weak; 3/4 views and the hero still speckled where labels switch; legs and flanks seen only by grazing views are noisy.

---
# Round 3c: `hull_flat.py`, final = tag cM (hull of bH carve, recoloured)
Rounds cK (block 14 px: face lost its detail, rejected), cL (block 8 px, raw colours kept inside the face sphere, shoulder-disc spheres and the three chest/flank bolts), cM (final). Steps: sheet figures reduced to flat palette blocks (turnaround 8 px, hero 6 px; the sheet has no true fixed block grid, block purity only 0.57 to 0.68), labels as in 3b, mode filter over the 26-neighbourhood (3 passes at 60 percent, then 3 passes at 45 percent, then isolated-cube cleanup, skipping the face sphere, discs and bolts), explicit features placed on the front-most cube column from the Front figure: 3x3 yellow iris, 1 dark pupil toward the snout, 5-wide navy brow sloping down toward the snout, pink 2x3 ears, gold diamond with cyan plus-shaped centre.
Isolated surface cubes (fewer than 2 same-colour neighbours): 3545 of 37,807 (9.4 percent) before, 789 (2.1 percent) after.
Overlap / delta E (own figure): front 0.924 / 38.2, 3/4R 0.867 / 35.5, side 0.923 / 24.4, back 0.932 / 22.0, 3/4L 0.922 / 40.8, hero 0.872 / 34.5. Delta E rose versus 3b (flat patches cost per-pixel accuracy); target 12 not met.
By eye: front face, eyes, tusks, snout, ears, crown read; flanks and 3/4 views are now flat patches but the patches do not follow the sheet's shapes (spikes, bolts and armour edges are lost or displaced); hero view and 3/4R overlap below target; the hull is still fat.
