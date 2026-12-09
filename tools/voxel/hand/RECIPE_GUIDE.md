# Writing a recipe for one alien (hullpaint route)

One alien = one file, `tools/voxel/hand/<alien>/recipe.py`. The generator (`hullpaint.py`) turns it into a model whose
straight-on views repeat the board cell for cell. Your job in a recipe is only the third dimension: say which part of the
creature is how wide or how deep. Colours come from the board by themselves.

## Commands (run from the repo root)

- `python3 -I tools/voxel/hand/hullpaint.py <Alien> --cells front right` prints the board as cells with row and column rulers.
  Every box in a recipe is measured on these maps: `(row0, row1, col0, col1)`, inclusive. Row 0 is the top.
  Front view: column 0 is the viewer's left. Right view: column 0 is the alien's front (its face side).
- `tools/voxel/hand/iterate.sh <Alien> <tag>` builds, renders and exports (about 20 seconds). Then look at:
  - `media/models-v3/<Alien>/<tag>_sheet.jpg`: board on top, model below; columns are three-quarter, front, right, back, left.
  - `media/models-v3/<Alien>/export/preview.png` and `preview_left.png`: the game file from both front quarters. Judge the
    3D form here; compare with the board's three-quarter picture `media/models-v2/<Alien>/board1/hero.png`.
- Worked examples: `twiglet/recipe.py` (four legs, parts as volumes), `pebblet/recipe.py` (round body, relief, moving parts),
  `zapfinch/recipe.py` (bird with a fan), `moop/recipe.py`.

## Two kinds of creature

1. **One round body** (a blob with small feet, like Pebblet or Moop). Keep the base: the generator fills every row as a rounded
   box, front width by side depth. Use `ROUND` (2 = ball, 4 = box), `CHUNK = 2`, `SMOOTH`, then RELIEF for what stands proud.
2. **A creature made of parts** (head, torso, legs, tail, wings, ears, horns). Front width times side depth would make a slab as
   wide as the widest part along the whole body. So trim the base away and give every part its own volume:
   ```python
   TRIM = [("front", 0, N - 1, 0, FRONT_COLS - 1), ("right", 0, N - 1, 0, RIGHT_COLS - 1)]
   VOLUMES = [
       {"view": "right", "box": (r0, r1, c0, c1), "span": (x0, x1)},   # the side-view cells in the box, filled from front column x0 to x1
       {"view": "front", "box": (r0, r1, c0, c1), "span": (y0, y1)},   # the front-view cells in the box, filled from right column y0 to y1
   ]
   SHAPES = [{"c": (front_col, right_col, row), "r": (rx, ry, rz), "p": 2.3}]   # a rounded solid: p 2 = ellipsoid, 4 and up = box
   ```
   A volume is a slab: the same width over its whole box. Add `"inflate": 1` to pillow it: full width in the middle of the part,
   thinning to one cube at the part's outline, so a tail, an ear, a leg or a torso rounds and tapers by itself (0.5 = half
   way between slab and pillow). `"inflate_reach": 3` reaches full width 3 cells in from the outline (a flatter pillow).
   Use inflate on organic parts; leave it off for things the board draws as boxes.
   A part that leans, tapers or sweeps in depth: add `"span_to": (a, b)`. The part has `"span"` at the first row of its box and
   `"span_to"` at the last row, sliding evenly between (`"along": "cols"` slides along the box's columns instead). An ear that
   leans outward, a body narrowing to the hips, a tail that starts at the rump's side and ends at the centre: one volume each.
   A tail curling in depth: two or three such volumes end to end.
   Everything is cut to the four outlines afterwards, so a volume may be generous; the outlines carve the exact form.
   A mixed case is fine: keep the base for a round body (TRIM only the rows or columns of the limbs) and add volumes.

## How to work

1. Print the cells. Look at the board's hero picture and the four views. List the parts and, for each, its rows, its side
   columns and its width in front columns. Legs: the front view shows the left and right leg columns, the side view the front
   and back leg columns; a pair is two volumes with the same side box and two spans.
2. Write the recipe, run `iterate.sh`, read the sheet and both previews. Fix the worst thing. Repeat.
3. Stop when the previews read as the board's creature from three-quarters, or after eight runs.

## Things that go wrong

- A part missing in the model: its box does not cover its cells, or its span lies outside the other view's outline at those rows.
- A slab between the legs or under the belly: the board drew ground shadow there. `CLEAR = [(view, r0, r1, c0, c1)]` empties cells.
- Thin parts (antennae, whiskers) vanish with `CHUNK = 2`: leave CHUNK out when the creature has parts one or two cells thin.
- A flat round thing (leaf, hat brim, wing seen from above) as a volume comes out square from above: use a SHAPE.
- A branching part (antlers, coral, crystals) breaks into floating fragments: its outlines in two views disagree, so cutting by both leaves crumbs. Give that volume `"outside": True`; it is then built from its own view's cells alone, at the span you give, with no cutting.
- An orbit ring (the board shows it edge-on, cut or only as stubs): `RINGS = [{"c": (front col, right col, row), "r": (radius across, radius in depth), "tilt": 20, "t": 1.0, "colour": "#RRGGBB"}]` builds the whole band in one colour around that centre; `tilt` in degrees raises one side, `"dip"` in degrees lowers the front of the ring (so it passes under a face) and raises the back, `t` is half the thickness in cubes, `"arc": (a0, a1)` keeps part of it. Trim or clear the board's own ring cells so they do not also make a slab. The ring cannot leave the grid: if it is clipped in depth, make the depth radius smaller.
- **Detail lives in the texture: `FINE = 4`.** Every cube face that shows a board cell carries that cell's own 4 x 4 pixels in the export's texture. Eyes get pupils and shine, patterns get their borders, fur its shading, at no extra triangles. It only shows in the export previews (`export/preview.png`), not in the cube sheet. It is the default choice for every alien. Faces a recipe repainted (FILL, PIXELS, "paint") keep their flat colour; `PAINT = False` switches off the paint of all volumes so the board shows instead (rings and painted shapes keep theirs). Prefer FINE with no paint; paint only parts whose board cells are wrong for that surface. The export halves the detail by itself if the texture would pass 1024.
- **Calming a noisy surface under FINE: "mix".** A painted volume with `"mix": 0.4` blends the board's pixels (flat colour and the fine texture alike) toward the paint colour, so shading and pattern stay but confetti fades. `"keep"` may be combined with `"mix"`: kept cells (eyes, a badge, flowers) stay exactly as the board has them and the rest is blended.
- **Spikes, shards, horns: `SPIKES`.** `SPIKES = [{"a": (front_col, right_col, row), "b": (front_col, right_col, row), "r": 2.5, "r_tip": 0.5, "colour": "#7fd8ff"}]` builds a tapering bar from base `a` to tip `b` (same coordinates as SHAPES), outside the outlines if need be. Use it for every pointed thing the outlines turn into lumps or flat slabs: crystal shards, mane and back spikes, quills, horns, antlers (a few bars), claws, a curling tail (a chain of short bars). With "colour" it is painted; without, the board's cells show. Add `"square": True` for a square cross-section: blockier, closer to the references' voxel look, and far fewer triangles than a round bar, so prefer it when many spikes are needed. CHUNK leaves spikes intact. A diagonal bar costs 150 or more triangles (every stair step adds faces), so spikes are for a handful of bold features, never for a fan of dozens of feathers. `"step": 2` (or `SPIKE_STEP = 2` for all) builds a bar from blocks two cubes a side, a little cheaper and chunkier. Add "colour_to" for a gradient from base to tip (a crystal going cyan to pink, a flame going red to yellow). TRIM or CLEAR the board's lump first, then place the spikes where the reference has them, leaning the way it leans.
- **An accent changed hue or vanished (green moss gone yellow, a white highlight lost): raise `COLOURS`.** The palette step merges small accents into a neighbour; 160 keeps them where 72 does not. A model paler than its reference: `TONE = (0.9, 1.25)` (gain, saturation) and deeper paint colours.
- **Colour is free, shape is not.** Triangles come only from the surface's shape; the texture carries the colour. A painted SHAPE or SPIKE that lies inside a part already there (a ring mark on a tail, a stripe, a spot, a band on a leg) recolours cubes and adds no triangles, so add as many marks as the reference has. What costs triangles is bumpy surface: noise, thin protrusions, round bars. To get under the cap, smooth or remove noisy mass (TRIM, CLEAR, CHUNK, `"square": True` bars) before cutting features.
- **Wings, feather fans, tail plumes, fins: thin textured plates, not bars.** A VOLUME from the view that shows the fan face-on, with a depth span of 2 to 3 cubes and no paint, costs triangles only along its outline while FINE carries every feather, eye-spot and rim in the texture (Gloomoth's wings). Taper it with "inflate" or "span_to".
- **Clean colours for busy boards.** When a part comes out as colour noise, paint it: a VOLUME takes `"paint": "#RRGGBB"` and the whole part is that one colour, as a voxel artist would build it. `"keep": lambda r, g, b: ...` leaves the board's own cells that pass the test (dark eye cells, a white eye shine, a badge colour), so the face survives. Build a busy creature as painted parts: body colour, a second painted volume (colour `"test"` on the cells) for the belly or mane, then eyes and marks kept or put back with PIXELS. Later volumes paint over earlier ones where they overlap.
- A painted part that looks like flat plastic next to the board: add `"mix": 0.35` to the volume. That share of the board's own colour stays in the paint, so stone keeps its block pattern and fur its shading, without the confetti. 0.25 to 0.45 is the useful range. (Not together with "keep".)
- `iterate.sh` stops with the traceback if the recipe crashes the generator. A STAMP test must be a function or left out, never `None`.
- **The face on a painted head.** Painting wipes the face. Put it back with `STAMP = [("front", r0, r1, c0, c1, test)]`: after all painting, the board's own cells in that box (those passing the optional colour test) are laid onto whatever surface the view sees first, wherever it is in depth. Box the eyes, nose and mouth from the printed front cells; use a test to take only the dark, white and iris colours if the surrounding fur is noisy.
- The whole model is colour confetti (fur, flames, patterned wings drawn finer than a cube): `CALM = 12` reduces the board's cells to 12 colours and removes lone speckles before anything is painted. Try 10 to 16; eyes and other features two cells or larger survive. Lone single-cell details that matter go back with PIXELS.
- A SHAPE whose surface comes out as colour noise (a hat brim seen only edge-on): add `"paint": True` with `"colour"` and the whole shape takes that one colour.
- A SHAPE cut flat by a sparse outline (an eyeball on a stalk): add `"outside": True` to the shape and it is kept whole.
- Loose pieces under 8 cubes are dropped automatically (`CRUMBS = 8`; set a larger number to drop bigger debris, 0 to keep everything, for a creature with tiny floating parts).
- Floating crumbs anywhere else mean a volume's span reaches where another view has only a few stray cells: narrow the span or the box.
- Do not stop at the first run that is "recognisable". Look at the face: eyes, nose and mouth must be the board's size and all visible in the preview.
- The board's side views sometimes disagree with each other (three legs, a tail on the wrong side). Follow the hero picture.
- Things that stand proud of a surface (eyes, cheeks, gems, belts): `RELIEF = [{"view": "front", "box": (...), "test": lambda r, g, b: ..., "amount": 2}]`
  raises the cells in the box whose colour passes the test; `"flat": True` makes one flat disc; `"part": "FacePlate"` on the eye
  item makes it the blink part.
- A side view painted something onto a surface that is not there (the boards' side views are sometimes turned a little): `FILL = [(view, r0, r1, c0, c1, "#RRGGBB", test)]` recolours the occupied cells in the box whose colour passes the optional test.
- `BLOCKS_TALL` must stay even. Doubling it gives finer detail; then every box doubles too (see `S` in pebblet/recipe.py).
  Only do that when the 40 to 60 row map visibly loses the face.

## Rules

- Change only `tools/voxel/hand/<alien>/recipe.py` (and its outputs under `media/models-v3/<Alien>/`). Do not edit the
  generator, other aliens or anything under `media/alien-production-v4/` or `media/models-v2/`. No git commands.
- Do not invent features the board does not show, and do not drop ones it shows.

- `FINE_CALM = r`: a median over (2r+1) fine pixels of the board before the faces take them. Tried at 2 on Thunderhog, Fenripup and Sora (2026-12-09): the change is barely visible. Their noise is drawn into the generated side views as shapes, not speckle, so a filter does not remove it; repaint with a "mix" volume or redraw the view instead.
- `PARTS` boxes: choose and check them with `python3 -I tools/voxel/hand/partmap.py <Alien>` (rulers in recipe units, each part tinted). A box takes every solid cube inside it; later entries win overlaps; columns outside the frame go down to -5. See the parts posed with `preview_glb.py ... <azimuth> pose`.

- **"mix" is the share of the BOARD that stays** (colour = paint x (1 - mix) + board x mix). Low values (0.15 to 0.4) calm; high values (0.6 and up) change almost nothing. A brief on 2026-12-09 had this backwards.
- **Flat repaint loses to the board's texture.** Hand repaint round, 2026-12-09, ten weak aliens, blind A/B: the repaint was closer for 2 (Fenripup, Nobody: light calming, marks kept) and the earlier model for 8. The judge's reasons were the same each time: the repaint was "flat plastic" and had lost the pattern, glow, gradients or marks the reference has (Kevin, Levi, Nebulyn clearly; Sol, Sora, Sparkfox, Gloomoth, Radish slightly). Calm lightly and keep every mark, or leave the board alone. The rejected recipes are in `_round4_alternates/`.
- **Where the side figures come from.** `board1/gen_front|right|back|left.png` are the reference board's own small orthographic figures enlarged four times (about 150 to 210 pixels of real picture), so they are soft; `board1/hero.png` is the board's big sharp picture. Tried 2026-12-09 on Levi: taking the right view's fine texture from the hero, stretched onto the right figure's outline box. The outlines agree only 0.61 (the hero is a three-quarter view with the tail elsewhere), and the result is worse: sharp patches that do not line up with the cubes. Not kept, code removed. A hero-to-view match would need a per-part warp, not a box fit.
- **Flat-patch texture (reduce the fine texture to about 20 flat colours): tried on all 46, rejected.** A three-alien trial looked slightly better (2 of 3), but the blind A/B on all 46 gave new 0, old 27, same 19: the colour reduction adds speckles and blotches to models that were clean (Pengoo, Bob, Pebblet, Shellberg, Snailbyte, Moop, Kevin, Capybubble). Reverted, code removed. Lesson: a three-sample trial is not evidence; test on the whole set before believing a texture change.
- **Add, do not replace.** Five blind comparisons on 2026-12-09 agree: a fix wins when it ADDS a shape the model lacked (Sol's neck and tail feathers, Glimmo's curved lure, Kevin's whole ring) and leaves the board's own cells alone; it loses when it REPLACES what the board gave with paint, flat colour or hand-built substitutes (Frostfang's crystal mass replaced by spikes, twice; Radish's patterned halo replaced by a bigger flat disc; whole bodies repainted). Before removing or covering any board cells, expect to lose.
- **Judging a change.** One blind judge's "slight" verdict is not reliable (six of eight slight calls were reversed by a later judge on 2026-12-09). Use three independent blind judges and take the majority; trust a single judge only for "clear" or "large".
- **Previews fit the model.** `preview_glb.py` zooms out when a model is wider than the frame (until 2026-12-09 it cut 13 wide models off at the edge, and a review read that as a clipped claw). A wide model therefore looks smaller in its preview; that is the camera, not the model.
- **What an added part must be.** Over four add-only batches (29 tries, 13 kept), the winners were single bold parts the model plainly lacked (spout, continuous ring, hat band, mitten, tusks, thick horns). Small marks (veins, caps, toes), thin shards, and bars laid over detail the board already had (antlers, quills) lost or tied.
- **Streaks beside the eyes.** The side views carry the eye whites and pupils too, and paint them onto the head's flank as vertical light and dark streaks beside each eye (found on Twiglet, Chipmole, Buzzlebee, 2026-12-09; all three fixes won a three-judge blind comparison). A front STAMP does not help: the streaks are on side faces. Fix: `FILL` on the right and left views over the head-side box, with a colour test that takes only the bright and dark stray cells, to the skin tone. Check the eyes first in `preview.png`: if they are already clean (Flufflet, Lanternewt, Skaddle), leave them.
- **Keep the streak FILL narrow.** On Drippo and Puffpuff the side-view FILL box ran 14 columns deep and its bright/dark test also took the cheek blush and mouth, which faded; both lost the blind comparison although the streaks went (2026-12-09). Box only the two to eight columns nearest the face edge, and make the colour test spare the cheek and mouth colours.
- **Do not redraw a mark the board already shows, and match the reference's size.** Parts batches 5 to 7 (2026-12-09, three judges): wins were parts wholly absent before (Capybubble's round fruit, Gaiabloom's halo, Nobody's gems, Gloomoth's antennae and crystals). Losses: Shimmerlynx's flank rune repainted over the board's faint one (judges saw it as lost), Kenshi's tassels made bigger than the reference's thin ones, Rocklobber's straight spike legs and Fenripup's ruff tufts (read as stray wedges and wing blobs), Sol's extra tail hooks (no one saw a gain). A part that is present but faint is better left; a new part must be the reference's size, not bolder.
- **Whole-body rebuild pilot (2026-12-09, Fenripup and Levi).** VOLUMES can only widen or narrow a slab along the side figure's cells; the height and outline of every part come from `board1/gen_right.png` and `gen_front.png`. So a boxy head, a short snout or a squat body that is already wrong in those generated figures cannot be corrected in the recipe (Levi: tapered snout, deeper head and a jaw volume still read as a boxy wedge and cost two fins; restored). What a recipe can do: move legs under the body, taper a torso with `span_to`, narrow a head. The nine REDO aliens of review 5 need new side and front figures (redrawn from the hero) or hand-modelled heads, not more recipe work.
- **Measure the outline before judging by eye: `python3 -I tools/voxel/hand/silcheck.py <Alien>`.** It projects the built grid and compares it with the board's own front and right figures: `iou`, `miss` (share of the board's cells the model leaves empty) and `extra`; and writes `media/models-v3/<Alien>/silcheck.png` (red = board cells left empty, blue = model outside the outline). First run on all 46 (2026-12-09, `docs/production/reviews/2026-12-09_silcheck_all.txt`): clean models fill 93 to 95 percent (Pebblet, Puffpuff); the review's REDO list is the same list that leaves 25 to 45 percent of an outline empty (Yuki, Sol, Fenripup front 0.45, Sora, Gaiabloom, Levi, Radish, Nebulyn, Panpipe). So those bodies are wrong because volumes do not fill the outline, not because the outline is wrong. Fill the red with VOLUMES of sensible depth before anything else.
- **silcheck is a diagnostic, not a target.** Outline-fill round, 2026-12-09, six aliens brought from 55 to 75 percent filled up to 83 to 97, three blind judges: kept 2 (Panpipe, where the red cells were a real part, the curled horns built only as thin spikes; Fenripup, mane and chest width, 2 of 3), lost 4 (Gaiabloom and Nebulyn clearly: the body became a chunky slab and branching antlers a wall; Sol: a filled neck and thick tail bars read as stubby legs and lost the long thin tail; Sora: noisier lower half). The front and side outlines over-claim volume: a wide mane, cloak or wing seen from the front is thin in depth, and filling it over a body-deep span makes a block. Use the red map to find a missing PART (horn, ear, charm), fill that part thin, and leave the body alone.

## Eyes: rebuild only when small or broken, and keep every tone and the brow (2026-12-09)

Two blind rounds, ten aliens. Kept: Sparkfox (6x6 eyes with lid, cyan iris, pupil, shine; 3 of 3, two "large"), Atlas (3-cube glowing eyes under a dark brow; 3 of 3), Yuki (7x5 eyes with dark lid, red iris, gold ring, slit pupil, shine; 3 of 3), Fenripup (amber eyes under a dark brow row; 2 of 3). Lost or no difference: Panpipe (one-tone black 6x5 squares on a flat face plate, the slanted brow gone; 0 of 3), Thunderhog (2x2 eyes; judges saw nothing), Kevin (recolour of an eye that already read), Skaddle (relief change made the eyes read smaller). Rules: measure eye width over head width in the reference and the model first and leave the eye alone when they are within about a fifth of each other; a rebuilt eye needs at least three tones (outline or lid, iris, shine) and must keep or add the brow; a one-tone block reads as a sticker; a face plate must not flatten the brow.

Scouted round, same day: measuring first works. Of six aliens a scout found at 0.6 of the reference's eye size or less, or faded, four were kept (Kenshi 0.10 to 0.20, Otis 0.14 to 0.19, Levi 0.07 to 0.13, Nobody 0.07 to 0.11) and two lost: Wisplet (the new eyes were the right size but lost the reference's EXPRESSION, the drooping sad brows) and Radish (closed-eye lines: no visible difference). So also copy the eye's expression (brow slant, lid droop), not only its size and tones.

## Pivots: hinge sideways parts at the body (2026-12-09)

`pivots.json` beside the recipe sets where each moving part turns: `top`, `bottom`, `centre` (all at the middle of the part's width) or `inner`, the part's edge nearest the body's centre line at mid height. Use `inner` for wings, arms and claws that reach sideways: with a centre pivot a 30 degree flare swings the root of the part off the body (Skaddle, Gloomoth, Spookum, Rocklobber in the flourish review). Check any change with `motion_preview.py` (idle clips, and `flourish` for the celebration) before it is imported.
