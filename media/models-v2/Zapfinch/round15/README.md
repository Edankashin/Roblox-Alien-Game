# Zapfinch round 15: unbent mesh, repainted (no vertex moved)

Mesh zf15.npz is round14/zf_unbent.npz byte for byte (29464 triangles). Texture zf15_tex.png is 2048 (round14 texture upscaled nearest, then painted). Scripts: tools/voxel/gen/unbent_*.py (run in order: prep, hero_fit, hero_fit2, turn_fit, back_refine, paint, views).

## Numbers
- Hero camera fitted to the unbent mesh (hero_pose.json): az 305.3, el 14.5, roll 0, dist 2.0, silhouette IoU 0.844; colour-class IoU teal 0.54, gold 0.47, white 0.29 (the model's own pattern is simply different from the picture's).
- Hero-visible texels 374188 (facing > 0.35); took the picture 266931 = 71.3% (agreeing colour class within a 5 px search, piecewise 32 px tile shift up to 6 px, interior pixels preferred so no antialiased fringe). The rest keep the model colour. Mask: paint_mask.png (texture space) and paint_mask_hero.png (seen from the hero camera). Colours: green picture, red feature, blue back figure, yellow mirror twin, pink mirrored feature, grey untouched.
- Features pasted scaled to the model's blobs: eye 4.7k texels, two bolts 28k, chest plate 25k (picture classes white/teal/black only), 83k mirrored to the far side (x -> -x).
- Back: Back figure silhouette overlap 0.747 after a finer fit (0.725 coarse), above 0.7, so the full back was painted: 269681 texels, palette snapped (11 colours from zf_tex.png), 3x3 mode filter, no black. Other fits (IoU): front 0.78, 3/4 right 0.80, side 0.64, 3/4 left 0.80.
- Far flank: 278k unseen texels took their mirror twin. 1.17M texels (56%, mostly hidden or underside) are unchanged.
- Plate colours were lifted 60% toward white (the picture shades them grey).

## What still differs by eye (honest)
- Hero pose reads as the picture at a glance (eye, bolts, gold arch, white plate), but the model's feather/gold layout differs, so the fan patterns (ring/diamond panels) are only partly there; the picture's panel rings are not reproduced because the model has no matching class shapes within 6 px.
- Chest plate in the front view is greyish/patchy, not the sheet's clean white with cyan cut-outs; streaks on stepped surfaces.
- Back shows gold spine and white flanks, but misregistered by the fan width (model fan is wider/shorter than the figure, scale fit hit its search limit), so flank plates are broken up and the feather gold ring discs are mostly missing.
- Light-teal speckle lines on the fan edges; tail longer than the sheet (shape left alone).
