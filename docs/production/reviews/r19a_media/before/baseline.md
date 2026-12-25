# Round 19A baseline (Round 18 build `build/owner_r18_default.rbxl`, measured 2026-12-25 in the owner's running session)

Read-only measurements; nothing in the session was changed. Script: `tools/studio/map_metrics.luau`.

## Map
- Grid 200 x 200 cells of 2 studs: 400 x 400 studs, 160,000 studs².
- Reachable on foot from the camp (climb 1 stud a cell, wading shallow water): **104,332 studs² (65.2%)**. With jumps (climb 5): 131,408 studs² (82.1%).
- Walking from camp at 16 studs/s: shrine 10 s, Forest centre 11 s, Cave centre 11 s, east edge 10 s, south edge 9 s, west edge 10 s, north-east corner 14 s. The north edge and the south-west corner are not reachable on foot.
- Farthest foot-reachable cell: 795 studs of path, 50 s (a terrace reached the long way round).
- Pictures: `01_map_top.jpg` (from above), `02_turned_from_spawn.jpg`, `03_west_field.jpg`, `04_south_field.jpg` (player height, looking away from the opening view).

## Wild aliens (24 in the session)
- Species: 10 Moop, 5 Pip, 3 Vixa (Sparkfox), 3 Gloop (Glimmo), 3 Puck (Panpipe). All on open lawn.
- 21 stood on foot-reachable cells, 2 needed a jump (Moop at (93,-27) and (93,-40) on ledges 9 and 14 studs up), 1 was unreachable (Pip at (39,112)).
- Gap between the lowest visible part and the ground, sampled 3 s on the client:
  Moop 0 to 0.5-0.85 studs on all ten (constant bobbing); Pip 0 to 0.6 on all five; Gloop 1.0 to 1.7 (hover, with shadow);
  Vixa 0 to 0.2; Puck -0.17 to 0.08 (sinks).

## Session observation
- After 40 minutes of session time the Scrap counter read 0, the objective still read "Catch your first alien." and the
  tutorial's reserved Moop still stood at its point. (Observation only: the owner may have restarted Play.)
- The objective tile overlaps the plate's lower-left edge (visible in every capture).

## Performance
- Not taken here: four build workers were using the CPU. The before/after comparison is run in one place with
  `Round19A` off and on.
