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
