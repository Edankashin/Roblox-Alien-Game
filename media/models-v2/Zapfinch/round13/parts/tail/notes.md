# Zapfinch round 13, part `tail`

Region: everything left of the gold arch (screen x < 436 in the 1024 reference frame, y 300 to 722), plus the arm, the two bolts and the lowest feathers out to x 488. Selected base cubes: `selected.npy` (20,726 indices into `round12/Zapfinch_r12_cubes.npz`; chosen by projecting cube centres through `pose_r13.json` into the region, j >= 55).

## Reference study (4x crops, cell about 7 to 8 px; model cell 6.8 to 7.4 px depending on depth)
- Light-cyan upper-left fan (spiky, stepped edges, pointed ends) with a diamond ring panel: gold diamond (L1 radius 2), cyan ring, gold ring (about 9 cells wide).
- Square ring panel (11 cells): dark-cyan field, gold octagon ring, cyan ring, gold centre (8-cell octagon, drawn on a half-cell centre).
- Middle cyan fan: a pile of tilted flat blades pointing left, each at its own depth.
- Gold left blade with a disc panel: pale-yellow and gold octagon rings, cyan plus, one slate centre cell.
- Diamond-outlined panel E (gold border, cyan core, mint cells), hollow gold frame F, tilted frame G with a slate slot, long gold feather H pointing lower left.
- Gold arm with two cyan windows; two white round bolts (white octagon, grey shade side, cyan ring 4x6 cells, gold core 2x4).
- Lowest feathers: gold band with a cyan disc ring and slate centre cell; two cyan blades pointing down.
- Palette (reference lit): cyans 5AE7E6 46D6EA 35C1DF 35B7C4; golds F8C935 F8DF4E; white ECE9EE; slate 4F6A78.
- Palette added to the 14 base colours (albedo): 14 FFF07E pale yellow, 15 4F6A78 slate centre, 16 57E0DD light cyan, 17 FFCF35 gold (lit F8C935). Total 18.

## Build (build.py, run by render.py; scripts in this folder)
Blades are `feather()` polygons (wide base, widest at 0.4, pointed end) filled as slabs 2 cells thick (`fill()`): each lattice cell (j, k) at the slab's depth i is kept if its projected centre lies in the polygon and inside the reference silhouette, so edges step by whole cells. Fans: upper-left 10 blades at depth i 54 to 70, middle 8 blades at i 20 to 30, gold left 5 at i 32 to 38, lower-left 6, lowest feathers 6 and the gold feather H 4, each at its own depth so they fan in depth. Panels (3 cells thick) sit in front: B at i 28, E 19, disc D 28, diamond plate 15, F 20, G 9, bolts 12, arm 12 to 17. Patterns are functions of whole-cell offsets from a centre cell (octagon and diamond rings, plus, art tables), no sampling. Gap fill (screen space) and a connector pass tie every slab to the rest of the model (one face-connected piece). `boxes.npz`: 689 boxes (677 bigger than one cell), expanded to exactly the 7,220 cells (verified).

## Rounds (compare_rN.jpg, checks_rN.json; r1 to r9)
r1 first slabs, r2 patterns and arm windows, r3 narrow fanned blades, r4 diamond plate, r5 gold and light-cyan palette, r6 bolt faces, r7 backing slab removed (it showed as a flat plate from behind), r8 screen-space gap fill and connectors, r9 gold albedo fixed (colour 9.8 -> 7.5). `views_final.jpg`: from behind, from above, from the side, and the tail alone from behind: stacked slabs fanned in depth, solid, joined to the body.

## Checks (checks_final.json, box x 134..436, y 300..722)
Silhouette overlap 0.954 (target 0.9). Width, height and centre within 0.3 percent. Worst top-4 colour delta E 7.5 (target 8). Cell size on screen 6.8 to 7.4 px against about 7.6 px measured on the reference panels: 7 to 10 percent smaller (target 15). The automatic cell-period estimate in the json is unreliable on these flat panels; the sizes above are from the camera.

## Still different
- Reference blades have darker seams and many small stacked cubes inside; ours are flat slabs with shading only at depth steps.
- Arm, frame F and bolts are simpler: no cube holes, bolt gear notches missing, G and E patterns approximated.
- Selection also removed hidden base cubes behind the fan; a stray cube island above the tail tip stays in the base.
