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
