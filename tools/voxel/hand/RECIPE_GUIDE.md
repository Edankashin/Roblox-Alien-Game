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
- The board's side views sometimes disagree with each other (three legs, a tail on the wrong side). Follow the hero picture.
- Things that stand proud of a surface (eyes, cheeks, gems, belts): `RELIEF = [{"view": "front", "box": (...), "test": lambda r, g, b: ..., "amount": 2}]`
  raises the cells in the box whose colour passes the test; `"flat": True` makes one flat disc; `"part": "FacePlate"` on the eye
  item makes it the blink part.
- `BLOCKS_TALL` must stay even. Doubling it gives finer detail; then every box doubles too (see `S` in pebblet/recipe.py).
  Only do that when the 40 to 60 row map visibly loses the face.

## Rules

- Change only `tools/voxel/hand/<alien>/recipe.py` (and its outputs under `media/models-v3/<Alien>/`). Do not edit the
  generator, other aliens or anything under `media/alien-production-v4/` or `media/models-v2/`. No git commands.
- Do not invent features the board does not show, and do not drop ones it shows.
