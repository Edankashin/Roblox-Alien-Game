# Thunderhog: generated-mesh test (2026-12-03)

`compare_generated.jpg`: the sheet's hero picture, then two views of the generated mesh.

- **Route used:** Roblox Studio's built-in mesh generator (text prompt only), because every 3D generator in the Blender add-on was off. This is not the image-to-3D test Ethan approved; it is a free stand-in to learn something while that waits.
- **Result:** one mesh, about 3.2 x 5 x 4.9 studs, in the old scratch Studio window (`world1.rbxl`, never saved) as `Workspace.Thunderhog_gen`. Studio stored it as mesh asset 106354882195689 on the account.
- **Verdict:** a clean, cute, readable block boar (square yellow snout, tusks, pink ears, a shield disc, a swept mane, yellow hooves). It is far simpler than the sheet: no white armour, no lightning bolts on the mane or the shields, a plain dark face without the angry eye, and the mane is smooth blades, not stepped cells. It cannot see the picture, so it matches the idea, not the design.
- **What it shows:** a generator gives a coherent creature in two minutes where hand-built parts gave 0.64. Matching the sheet needs the image-to-3D route (the Blender add-on with a generator on), or accepting simpler designs.
- Nothing went into `assets/` or the game.

## Image-to-3D through a free hosted generator (same day)

- The Blender add-on's free Rodin trial answered `API_INSUFFICIENT_FUNDS`. TRELLIS.2 and Hunyuan3D-2.1 on Hugging Face refuse anonymous jobs of their length. **Hunyuan3D-2's shape-only stage ran** inside the anonymous quota and gave a real 3D Thunderhog from the sheet's hero picture: `hunyuan_shape_sheet.jpg` (spiked mane, four legs, snout; a stray slab from the sheet's panel edge).
- Turned into block cells and carved against the hero cut-out, the silhouette overlap is **0.86** (the hand-built trial was 0.64, Zapfinch 0.71 after seven rounds): `hunyuan_cells_vs_sheet.jpg`.
- **Colour is the gap.** The generator's own texture stage did not fit in the free quota, so the colours here are projected from the hero picture by `tools/voxel/gen/paint.py`; the regions are right (yellow mane, blue body, grey belly, snout, medallion) but the detail is noisy and not a match.
- A view-carving attempt from the sheet's small front, side and back views alone gave a blob and was dropped.
- Next: the generator's textured output (needs more quota than anonymous use gives: a Hugging Face token, or a Meshy or Tripo key), then block cells from that.
