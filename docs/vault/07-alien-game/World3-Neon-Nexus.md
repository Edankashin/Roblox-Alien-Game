# World 3: Neon Nexus (game systems, R6 lane W3)

Links: [[Decisions]], [[World-Gen]], design in `docs/GAME_DESIGN.md` (worlds table, World signatures). Status: systems built and specced, world still `built=false`, `placeId=0`, no roster.

## Minute by minute (a player arriving from World 2)
- 0 to 2 min: launch from Frostbyte lands at the camp plaza (origin). The world is permanently neon night (`Worlds[3].fixedClock = 0`, the approved look): Night conditions are always on, the world is "busy" all the time (density x1.25).
- 2 to 15 min: walk the plaza, climb the podium stair, step on the cyan PodiumVent pad: a 0.64 s arc lands on the 18-stud tall roof. Field Notes 1 (catch 10). Data Shards (6 nodes, respawn 30 s) fill the first module key.
- 15 to 40 min: the roof chain. SkyboxVent (1.1 s arc to the 20-stud skybox roof), SkyZip (A at the skybox roof, B at the south-west tower), CrossZip (west tower to the mid roof), FarmZip (south-west tower down to the Server Farm path). Falling off never strands: below 14 studs under the camp ground you are set on the nearest respawn pad.
- Power Surge (30% of weather rolls): the Server Farm core room (flat disc, radius 11, centre -66, 0) lights magenta and gives x2 luck (on top of the spot's x2.5, 5x total, cap 8) and x2 wild density. Surge also opens every Power Node shortcut (existing B67).
- Field Notes step 2 pays the Jet Boost (24-stud burst, 6 s cooldown). Step 4 catch an Epic in a surge, step 5 sound the horn in a surge.
- Secret: the dim magenta grate in the Undercity pit floor (16, -40) drops you into the DuctOne platform 30 studs under the ground; three vents (DuctOne to Two to Three to the room); the arcade room at x 66, z -44. Exit disc returns you to the pit. First arrival sets Player attribute `FoundArcade` and fires `Traversal.OnHiddenSpot` hooks (no codex hidden-spot system exists to log into yet).

## What is built (all data driven)
- `tools/blocky/worlds/world3.json` block `traversal` (vents, zips, arcade, respawn pads, special area, kill plane) -> `tools/blocky/traversal_gen.py` -> `src/shared/data/Traversal3.luau` (checked by `tools/tests/test_traversal_gen.py`: horizontal speed under 55 studs/s, airtime under 3.2 s, zips downhill and under 140 studs).
- `data/Traversal.luau` (every number), `types/TraversalTypes.luau`, `Shared/WorldRuleMath.luau` (pure: arcs, zips, falls, multipliers), `data/WorldRules.luau` (generic rule rows keyed by `Worlds[id].rule`), spec `tests/WorldRuleMath.spec.luau`.
- `Services/WorldRules.luau` (Heaters-style rule: `LuckAt`, `DensityAt`, `Active`, marker discs under `Workspace.World.SpecialAreas`), `Services/Traversal.luau` (vents, zip prompts, Jet Boost remote `UseJetBoost`, arcade, falls; uses `MoveGuard.Allow` before every server move), `client/World/TraversalFx.luau` (applies the `VentLaunch` velocity to the local character).
- Mobile: vents need no button (walk on), zips use a ProximityPrompt (tap button), readable cyan pads and magenta landing rings. The `HudData.Action` button was not extended (needs init.client changes).
- Economy: `KeyMaterials` DataShard, SurgeCell, HephaestronCore (Quest). `Modules.Planned[3]`. `Quests.FieldNotes[3]`. Strings added.

## Numbers and reasons
- Pacing (coordinator rule): flat 6 to 7 h arriving to last module, not 1.57x. Income at World 2 end about 7,000 Scrap/min, so about 2.7 M plus growth: modules 200k / 400k / 600k / 800k / 1M (weights .10 .15 .20 .25 .30), 3.0 M total. First module is 3.3x World 2's first (60k) not 20x.
- Assembly 120 / 420 / 2,400 / 3,600 / 7,200 s: World 1's shape, short first, 2 h last.
- Key counts 5 / 4 / 6 / 8 / 1. No gating material is weather- or night-gated (Data Shard and Surge Cell `Any`, Ice Plate `Any`): a player is never idle on a window. The surge only enriches the core room.
- Vent trigger radius 3, cooldown 1.5 s; zip 50 studs/s (SkyZip 117 studs = 2.4 s), cooldown 3 s; Jet Boost rise 24 studs (launch speed 97, under MoveGuard's 130).
- Rule: luck x2.0 and density x2.0 in the core room during a surge; x1.25 density at night. PROVISIONAL.

## Waits on the owner or the coordinator
- Roster: `Spawns[3]` / `LiveBiomes[3]`; Hephaestron and Voltwisp species rows (Field Notes step 5 names Hephaestron).
- Tinker job: NOT added. `Jobs.Order` feeds `ProfileSchema` (station slots per job: a save migration), Camp Stations/Props, species job lists, UI. Design: Gadget Nook station, `Jobs.Tinker` row already exists; add `Tinker` to Order, `Camp.Stations.Tinker`, a profile migration, then move one planned module to job Tinker.
- Server Farm / Undercity as biomes need Layout Regions (which draw floor patches); nodes sit in the base biome Rooftops until then.

## Reusable for worlds 4 to 7
`WorldRules` rows (HeatMeter, Tides...), `Traversal.ForWorld`, the json `traversal` block + generator, `WorldRuleMath` arcs and respawn, the Planned-modules pacing rule (income x 6.5 h / weights).
