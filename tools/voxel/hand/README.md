# Hand-authored cube models (the Claude and Blender route, B77)

One Python script per alien places cubes part by part; nothing is carved from pictures. The result is clean cubes from
every angle, a few thousand faces, one mesh per moving part.

- `kit.py`: the grid (x right, y back, front faces -y, z up; one unit = one cube), masks (`ellipsoid`, `bell`, `box`, `cyl`,
  `capsule`), writers (`put`, `paint`, `cut`, `cubes`, `sprite` for pixel pictures such as eyes and emblems), `front_y`,
  `surface`, `begin(part)`, the merged-face mesher and `to_blender` (one object per part, one material per colour, a thin
  dark line at every cube edge so merged faces still read as cubes).
- `<alien>.py`: `PAL` (named hex colours, from the board's palette row), `GLOW`, `build()` returning the grid. `bob.py` is
  the worked example.
- `render_cli.py`: `/Applications/Blender.app/Contents/MacOS/Blender -b --python tools/voxel/hand/render_cli.py -- Bob r7`
  builds, renders hero, front, right, back, left, top and three-quarter-back views into `media/models-v3/<Alien>/`, writes
  `<tag>.glb` and `<tag>_stats.json`. About 20 s.
- `sheet.py`: `python3 -I tools/voxel/hand/sheet.py Bob r7` puts the board's figures (from `media/models-v2/<Alien>/board1/`)
  over the renders in `media/models-v3/<Alien>/<tag>_sheet.jpg`. Look at it, fix the worst part, render the next tag.

Method: count cubes on the board's front figure first and build at that cube size (Bob is about 26 across); block the big
masses, then belt and trim, then the face as sprites, then small parts; one part per moving piece (the board's "Major
Animation Pivots"). Leave out pedestals, grass, aura and effect geometry. Keep at least three empty cubes of margin on
every side of the grid (the kit raises if a sprite leaves it).

## Lessons from the Moop and Zapfinch pilots (2026-12-07)

- Measure first. Zoom the board's front and right figures, find the block pitch in pixels from the stepped outline, and write each
  mass down in blocks (width of every body row, bottom to top) before placing anything. Two workers who built by eye ended 40 percent
  too fine and with the wrong masses.
- The boards draw big blocks with details at half a block (eyes, nose, flowers). Build the grid in half-blocks, make every body block
  2x2x2 cubes with its own tone, set `g.line_every = 2` so the edge lines fall on blocks, and keep the margins even so they line up.
  `moop.py` is the worked example; `bob.py` is the example for a smooth body at one cube per block.
- A detail laid on a curved surface goes on row by row: each row flat at that row's outermost cube, backed at most three cubes deep.
  Projecting every cell on its own breaks the picture on lumps; one flat plate floats or grows long slabs where the body curves away.
- Thin parts (legs, antennae) drawn with a thin capsule lose every other cube. Check that the model is one connected piece.


## Part-by-part pipeline (2026-12-07, owner's direction)

Builders and checkers are separate agents, one per part, so no single worker has to hold a whole alien.

- `measure.py <Alien> <N>`: the board cut into N rows of blocks: row widths and colour maps per view, with a hex legend. Nobody
  measures by eye.
- `assembly.py`: a model as a package `tools/voxel/hand/<alien>/` with `shared.py` (grid, order, measured tables) and one
  `p_<part>.py` per part, so builders work at the same time on separate files. A part that raises is skipped, not fatal.
- `partsheet.py <Alien> <tag>`: per part, the board crop beside the model crop in every view where the part shows; plus
  `<tag>_whole.jpg` with the outline difference, and `<tag>_cmp.json` (outline IoU per view, colour distance per part, connected
  pieces).
- Order of work: one blockout builder (measure, split into parts, rough masses until the outline IoU is at least 0.88 in all four
  views); then rounds of one builder per open part, one combined render, one checker per part and one whole-model checker; a part
  leaves the loop when its checker passes it and the whole-model checker has nothing against it. The coordinator looks at the last
  sheet before anything is called done.
- Gate (after two ungated pilots got worse between rounds): `score.py <Alien>` compares the model with the board's cell maps in a
  fixed frame (`frame.json`, from `score.py <Alien> --fit`) and gives one number, lower is better; `--part <part>` adds the error
  map and wrong-cell list around a part. `gate.py <Alien> init | try <part> | finish <part>` keeps a builder's change only when
  the score improves and the model is one piece, and puts every other file back. Builders run one at a time. `shared.py` needs
  `BLOCKS_TALL`.

## Outline-and-cell route (`hullpaint.py`, 2026-12-07): the current best

`python3 -I tools/voxel/hand/hullpaint.py <Alien>` builds the model from the board itself and a short hand recipe
(`<alien>/recipe.py`): the base solid is each row's width (front figure) and depth (right figure) filled as a rounded box; hand
RELIEF items raise chosen cells (eye, tongue, pebbles, moss) by a few cubes; every surface cube takes the colour of the board
cell it faces; PIXELS corrects single cells the grid blurred (a brow arch, a mouth). It writes `<alien>/grid.npz`, which the
package's `build()` loads, so `render_cli.py`, `sheet.py`, `partsheet.py` and `score.py` work as before. `pebblet/` is the worked
example (four short iterations to tag H4); `pebblet_agents/` keeps the agent-built version for comparison. One part ("body") for
now: splitting into moving parts for the rig is still to do.
- Block size: the boards draw detail at half the size of the big blocks, so `BLOCKS_TALL` must be the fine count (Pebblet 62, not
  31; at 31 the model looked out of focus). `pitch.py <Alien>` guesses the big-block pitch from edge spacing; use twice its rows.
- Limits found on Moop and Zapfinch first passes: the rounded-row solid suits blob bodies with painted faces. It turns a boxy
  body into stacked rings (raise ROUND to 4), fattens thin leaves, and fails outright on a fan tail or wings; those need real part
  volumes in the recipe. Opaque near-white pixels under a figure (Moop's feet) are read as cubes: clear them with PIXELS.

### Big-block bodies (`CHUNK`)
The boards build bodies from big blocks and draw detail at half that size. `CHUNK = 2` in a recipe snaps the base solid to
blocks 2 cubes a side before relief, so the outline steps like the board's. Keep `TWO_SCALE` near 55: at 95 it erased
Pebblet's back emblem and tongue.

### Creatures with thin parts (Zapfinch)
When the front and right outlines include a fan or wings, TRIM the base down to the body and give each thin part a VOLUME
from the view that shows it flat (the tail fan from the back view, wing plates and beak from the right view).
