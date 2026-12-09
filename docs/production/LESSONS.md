# Lessons

Reusable recipes and failed approaches. Add a dated line when something is learned; do not delete failures.

## Models (2026-12-07)
- **Board block size.** The boards draw detail at half the size of the big blocks. A model built at the big-block size looks out of focus beside the board. Use `pitch.py` and build at twice its row count (Pebblet 62 rows, not 31).
- **Best route so far:** `hullpaint.py`. Shape from the front and right outlines row by row, colour from the board cell each surface cube faces, a short hand recipe for what sticks out and for single cells. Minutes per iteration, no agent cost. Pebblet reached "decently accurate" (owner) in seven iterations.
- **Where it fails:** thin or fanned parts (Moop's leaves, Zapfinch's fan and wings) and boxy bodies (rings appear; raise `ROUND`). Opaque near-white pixels under a figure are read as cubes.
- **Whole-alien Sonnet workers** build too fine or too coarse and stop early. Not at the bar on Moop or Zapfinch.
- **One Sonnet builder per part, in parallel, with checkers** (two pilots, 9.2 million tokens): every part present and placed, but rounds made the model worse; builders overwrite each other.
- **The same with a score gate, one builder at a time** (two runs, 4.2 million tokens): never gets worse and the four side views converge, but it stops at "the same creature, crude face". Checkers list real defects; builders cannot close them.
- **A score that sees only four side views** leaves the shape from an angle unguarded. Add the hero picture, and weight the face.
- **Silhouette IoU passes early** and says nothing about look. Never treat it as the bar.
- **Opus on Zapfinch by hand** (20 rounds): right masses, wrong look. Intricate aliens need a different approach from hand-placed cubes.
- **Cost:** a 62-row Pebblet is 71,000 cubes and about 9,700 faces, four times the 31-row version. Budget before import.

## Studio
- An alien off screen is not animated; point the camera at it before judging motion.
- Frame probes in Studio on this Mac read about 15 fps with Blender open, flags on or off. Not a performance number.

## 2026-12-08 generator lessons
- One colour a cube is the cause of speckle and stripes on stepped surfaces. Colour belongs to the face: a side face shows the board cell of the view it faces. After that the straight-on views repeat the board cell for cell.
- Top and bottom faces have no view. Do not give them the cube's side colour (it smears into streaks); use the median of the nearest side faces.
- Front width times side depth is right only for a creature that is one round body. A creature made of parts (legs, tail, wings, horns) needs each part's width given by hand (VOLUMES, SHAPES); the outlines then carve the exact form. Twiglet went from a slab to a creature with nine volumes and one shape.
- Triangle count is a property of the shape once colour lives in a texture: 700 to 4,100 triangles for the models so far, against 13,000 as coloured quads.
- A model can be seen in Studio without any upload: EditableMesh and EditableImage built from a localhost payload.
- A shell wait loop that greps for a script name matches itself; wait on a file or a pid instead.
- A headless Blender render left across a Mac sleep hung for seven hours; use `caffeinate -i` for batches and a time limit a render.
- Two Blender batches at once make each three to five times slower on this Mac.

