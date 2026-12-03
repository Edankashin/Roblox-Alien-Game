# Gaiabloom (Alora) blueprint: Legendary bloom stag, World 1

Frame: integer cells of 0.0625 studs. x = the stag's right, y = up (hooves on y=0), z = toward its back. It faces -z (snout points to -z). Symmetric about x=-0.5 (cell x mirrors to -1-x) for legs, ears, antlers; use mirror_x. Total height 72 cells (antler/bloom tips at y 71). Under 16,000 cells.
Hero view: faces image-right, front-right three-quarter (we see its right side, +x), like Zapfinch (az ~118, el ~17).

Palette (spec.json): ivory fur, tan legs/back-of-neck/face markings, antler brown, leaf greens, pink blossoms, gold trim, eye green.

## Group core: body, neck, head, face
- BODY (torso): ellipsoid-ish barrel, centre (-0.5, 34, 1), radii x 8, y 9, z 14 (y 25..43, z -13..15). Ivory shell 2 cells thick; tan on the lower belly/flank back-half (rows). Chest: ivory fluffy fur tufts hanging below (y 22..28, z -13..-6) in ivory/ivory_shade rows of 3 cells.
- NECK: rises from chest up and forward: a 9-wide x 8-deep column from (y 36, z -14..-6) to (y 54, z -17..-9), slightly slanted forward (top at more -z). Ivory with a tan stripe down the back (z toward back side). Ivory chest fluff ruff in front (z -18 side) y 38..50.
- HEAD: deer head, box x -4..3, y 50..60, z -17..-8, rounded; snout tapers forward: muzzle box x -3..2, y 50..55, z -26..-17, ivory with tan upper face (y>=55 and a stripe over the nose). Nose: nose colour 3x2x2 at the very tip z -27..-26 y 53..54. Mouth: tiny ink line y 51 at z -26..-20 (gentle smile).
- EYES: on the side faces (x=4 and x=-5), centre y 56, z -14, 4 cells wide x 3 tall: ink outline, eye_green fill with white highlight cell and ink pupil. Eyes must be clearly readable (the first thing a child sees).
- EARS: big leaf-shaped ears at y 55..66, x +-5..+-10, z -11..-5, pointing up and out and slightly back, tan outside, ear_pink inside, ivory rim.
- Head leaves: small leaf clusters at cheeks and under the jaw (leaf, leaf_dark) y 47..53, z -14..-8, both sides.

## Group limbs: legs, mantle, tail
- LEGS: four slim legs, 4x4 cell columns, ivory upper (fluffy, ivory_shade rows) fading to tan lower, y 0..26. Front legs x +-5..+-2 (mirror), z -10..-7. Back legs x +-6..+-3, z 8..11. Back legs have a slight hock bend (cells shift 1 toward z+ at y 10..16). Hooves gold: y 0..3, 5 wide, with ivory fetlock above (y 4..5). Leaf guards: leaf+leaf_dark wrap at y 9..15 on every leg with a gold diamond (gold with white centre) 3 cells tall on the outside face (x=+-6 side).
- LEAFY MANTLE: layered leaf cloak over shoulders and back, sweeping down and BACK: from the neck base (y 44, z -10) over the back y 41..46, falling in scalloped leaf layers on each side of the torso down to y 28 at z 0..22, and trailing past the rump to z 34, y 26. Leaf green rows (leaf, leaf_dark, leaf_light) in scallops 3 cells, gold trim edge row along the lower edge, ivory feathers (ivory/ivory_shade layered strips) hanging below the leaf layer down to y 22 at z 6..30.
- TAIL: big leafy plume sweeping up and back from the rump (z 15, y 34): a fan of leaves reaching z 40, y 30..52, ivory feather tips at the end with a gold tip at z 40. Leaf green with pink blossoms. Width x -7..6.

## Group detail: antlers, blossoms, emblem, glow
- ANTLERS: two big branching tree antlers from the crown (x +-3, y 60, z -12) rising to y 71, spreading outward to x +-24 and back to z -2. Main beam 2x2 antler brown, with 4-5 tines (1-2 cells thick) branching up and sideways, antler_dark shading rows, gold trim stripes on inner edges. Hanging vines of 1-cell leaf strings down (y 52..62) at the outer left/right tines, with a glowing gold_light bulb at the end.
- BLOSSOMS: 5-petal flowers (plus shape 3x3 pink with flower_core centre, pink_light highlight) 3 on each antler, and flowers on the mantle (about 7) and tail (3), neck (2), plus leaf bunches. Buds: single pink cells.
- CHEST EMBLEM: gold four-point star/diamond 9x9 cells on the chest/right flank front (x 7..8 side, z -9..-3, y 28..37) with white-pink centre flower; a gold diamond 3x7 hanging below (y 20..27).
- HALO: thin gold_light ring/arc above the antlers (optional) plus a four-pointed sparkle star at (x 3, y 70). Keep small.
- BASE ornament: none (no ground block).
