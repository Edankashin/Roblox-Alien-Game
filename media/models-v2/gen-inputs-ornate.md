# Generator inputs, ornate batch (ten aliens)

Made with a flood cut (scratch script, not committed): flood from the crop border on the panel colour (max channel difference `tol`, default 30), 1 px fringe trim, low-saturation ground shadow removed where it touches the removed background, small detached components dropped (dilate-and-label, keep parts at least `minfrac` of the largest), listed rectangles erased (box-local coordinates), then Lanczos resize (premultiplied alpha): hero 2x, views 4x. No pixels painted or invented. All files in `<Folder>/board1/`: `hero.png`, `gen_front.png`, `gen_right.png`, `gen_back.png`, `gen_left.png`. Contact sheet: `media/models-v2/gen_inputs_ornate.jpg` (columns hero, front, right, back, left).

Naming (as Zapfinch): `gen_right` = the figure that faces image-left, `gen_left` = faces image-right. Where the board has no true left figure, `gen_left` is the mirrored right figure (Gloomoth, Radish, Panpipe, Wisplet, Shimmerlynx, Fenripup, Yuki). Real left figures: Frostfang, Nobody, Sora.

View boxes (board px x0,y0,x1,y1) are the ones from board-builds-c.md and board-builds-d.md. Same erased strips as there (Gloomoth top 6 rows, Panpipe top 5 rows, Fenripup moon halos, Sora floating clouds); Nobody views use minfrac 0.15.

## Per alien

| Alien (board) | Hero box | Removed | Remaining unwanted bits |
|---|---|---|---|
| Gloomoth (Iris) | 10,5,580,535 | label pill below, panel edges | faint grey floor shadow under feet |
| Radish (Ra) | 232,15,720,800 | title text (erase 0,0,113,150), the neighbouring ortho figure and panel line (erase x from 390, y<330 in box) | the right orbit bead is lost with it (sat inside the ortho panel); a gold bead-chain scrap at the right edge; no pedestal on board |
| Panpipe (Puck) | 5,85,615,615 | music swirl and notes mostly (rect erase plus pale-lilac colour kill), sparkles, left pink note; tol 14 so the cream face survives | tiny swirl scraps right of the horn, soft pink glow haze at left of the head, ground shadow; the back arch (music stand) is kept because it is a component of the figure and floats above |
| Wisplet (Wick) | 60,175,490,800 | info panel text (erase 0,0,112,293), "Hero 3/4 View" label (erase 0,560,170,618), enclosed white inside the handle loop (holes 3000) | side wisps kept (design element, detached but large); view images (front/back) still have white inside the handle loop |
| Frostfang (Tundra) | 150,10,636,475 | spec text beside the head (erase 0,0,15,310), most detached shards | a few small ice shards near the mane and at the right; green crystals are attached and kept; faint ground shadow |
| Shimmerlynx (Vesper) | 5,80,478,555 | floating magenta shards, panel edges; x1 widened to 478 so the tail tip is whole | grey leg ticks and a little floor shadow at the feet |
| Fenripup (Fenrir) | 0,100,475,510 | both moon halos (erase 293,5,430,150 and 0,190,105,335), halo remnant line, small diamonds | purple crystal spike at the right and the leg crystal remain (part of the figure); front/back views keep a tiny shard above the head |
| Nobody (Nobody) | 10,85,610,675 | floor disc and lower shards (row cut at 490), white inside the orbit ring (holes 300), small shards (minfrac 0.1) | two or three small cubes left of the body near the ring; ring is open where it passes behind the shell |
| Yuki (Yuki) | 20,80,590,540 | panel line, white background (tol 9 so the white fur is not eaten) | white fur edge on the far side of the face is slightly bitten; faint ground shadow |
| Sora (Sora) | 10,75,478,480 | top-right floating cloud (erase 310,25,445,95), panel line (erase top 7 rows), panel edge | low clouds at the base kept (attached); white inside the whisker loop kept (hole removal ate the pearl, so not used) |

## View boxes used
- Gloomoth front 600,165,895,388, right 920,165,1065,388, back 1100,165,1440,388
- Radish front 625,45,815,312, right 850,45,985,312, back 1005,45,1190,312
- Panpipe front 635,480,775,668, right 825,480,1040,668, back 1090,480,1225,668
- Wisplet front 440,58,590,298, right 745,58,830,298, back 865,58,965,298
- Frostfang front 660,70,790,236, right 815,70,1030,236, back 1060,70,1180,236, left 1205,70,1425,236
- Shimmerlynx front 465,516,660,726, right 700,516,935,726, back 975,516,1185,726
- Fenripup front 424,506,550,661, right 590,506,795,672, back 829,506,972,661
- Nobody front 592,500,798,672, right 812,500,958,672, back 972,500,1145,672, left 1162,500,1310,672
- Yuki front 98,578,332,780, right 412,583,732,780, back 805,558,1068,775
- Sora front 512,42,643,224, right 668,46,931,218, back 965,38,1090,222, left 1127,46,1418,222

Known weak spots in the views: Wisplet front/back show white inside the handle loop; Nobody views keep small shard cubes; Panpipe side and Radish front views include the full ornament (music stand, orbit bead trail), the Radish front also keeps a stray bead at lower left.
