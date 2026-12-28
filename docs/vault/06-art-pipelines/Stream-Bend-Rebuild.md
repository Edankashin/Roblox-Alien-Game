---
tags: [art, world-1, waterfall, round-19c]
---
# Stream Bend rebuild (Round 19C closeout)

Source: the supplied study `Stream-Bend-19C` (Lean, 75 parts), fitted to the real opening by `tools/blocky/worlds/pieces/w1_r19c.py` (`bend_*` functions). Part of [[Verdant-Environment-Art-System]]. Props only; terrain untouched.

- **Real numbers:** sheet at (176, -192), 12 wide (x 170..182), pool surface y 3.75, lip y 27.75, bed 2 or 3 (0.75 or 1.75 under the surface). Cliffs stand at x 166 (left, beyond a 2-wide shelf) and x 182 (right, directly against the sheet), so the opening cannot take side buttresses.
- **Water:** the terrain's own sheet (animated tile). The first pass's opaque blue panels are gone. Rills slide and wrap, foam bobs, the crystal on the first stone pulses: `data/FallFlow`, driven in `World/WorldFx`, tagged by `Services/Meadow` only under Flags.Round19C, still under Reduced Motion. Mist and spray: `data/WorldFx StreamBendSpray` replaces FallMist at (176, -186) in the 19C ground (no extra emitter).
- **Route:** east lawn -> first stone (180.9, -177.4, crystal glint) -> eight stones, one level (top 0.48 over the pool), overlaps of 1 stud or more -> plunge pool. Markers at (167.6, -181.0) and (184.6, -177.2) stay outside the sheet's silhouette from the lane.
- **Rollback:** `FALL_STYLE = "stacked"` in the piece file selects the first-pass frame again (functions kept); git HEAD has the first-pass generated data.
- **Not taken from the prototype:** the basalt towers and headwall (the real cliffs are there), the opaque sheets and pool slab (terrain water), 3 of 4 wet pebbles, canopies and ivy of the Full study (parts budget), the 18-stud spread (compressed to 12).
- **Checks:** `tools/tests/test_world_gen.py` (`test_bend_*`: joins, lane, floating, markers, budgets, animation wiring).
