# World roadmap, worlds 3 to 7 (2026-12-19, lane ECON, Round 6)

Status of this file: analysis from the repository on 2026-12-19. Nothing was built or run in Studio. Owner rules in force (R-ASK-015, V5): World 3 is built as a full playable world with no "More worlds coming" ending; Bob and the ten expansion aliens have no world, id or job yet and are not assigned here. Names in code differ from the design doc: Neon Nexus is "Neon Grid", Pearlreef is "Tidepool", The Eclipse is "The Void Hub" in `docs/GAME_DESIGN.md`; this file uses the code names.

## 1. The reusable pipeline (what a new world reuses)

| Piece | Where | State | Reuse for a new world |
|---|---|---|---|
| World description | `tools/blocky/worlds/world<N>.json` (hand-authored, seeded features) and `kit.json` (ground kinds, prop recipes, budgets) | worlds 0 to 7 exist; 3 is a pilot district (200 x 200 studs), 4 to 7 are full-size | edit the json, no code |
| Generator | `tools/blocky/world_gen.py` (also `--check`, `--report`) | working; output `WorldGen<N>.luau` (generated, never hand edited) and `WorldKit<Group>.luau` | reuse, no new code |
| Pieces | `tools/blocky/worlds/pieces/w<N>_*.py` (52 files) and the piece method with three checkers (R-WORLD-018) | pieces exist for worlds 0 to 7; middle score 6.5 to 8 against a target of 8.5 (PROJECT_STATE) | new pieces are Python files in this folder |
| WorldGen data | `src/shared/data/WorldGen0..7.luau`, `WorldKit*.luau`, read by `Services/Meadow.luau` and `Shared/WorldGrid` | WorldGen3 to 7 generated (3: 1,331 caps pilot; 4: 2,103; 5: 2,620; 6: 2,323; 7: 2,671) | reuse the builder as is |
| World data rows | `data/Worlds.luau` (row per world), `Layouts.luau` (preview-only for 3 to 7), per-world layout file `NeonNexus`, `Emberfall`, `Pearlreef`, `Dreamdrift`, `Eclipse` (90 lines each), `Lighting`, `Skies`, `WorldCards` | rows exist for all; `built = false`, `placeId = 0` for 3 to 7 | fill the data; flip `built` last |
| Rule hook | `Worlds[id].rule` string, read by a service: `Services/Heaters.luau` reads `rule == "Blizzard"`; `client/init.client.luau` and `WildRenderer` read the same string; `CatchVariants.luau` rows chosen by `Worlds[id].catchVariant` | the hook pattern works for World 2. The rules `PowerSurge`, `HeatMeter`, `Tides`, `GravityFlip`, `Endgame` have no code (grep: no reader) | one service per rule, same shape as Heaters |
| Catch variants | `data/CatchVariants.luau` (Standard, Reel, Chase), world field `catchVariant` | Reel and Chase built (milestone 26), set on worlds 5 and 3 | data only; a new variant is one row |
| Place project | `world<N>.project.json` (Rojo; sets the Workspace `WorldId` attribute and streaming), `Shared/Place.luau` reads it | `world3` to `world7.project.json` exist | reuse |
| Publish tool | `tools/publish.py`, `PROJECTS` lists only `world1`, `world2`, `home` | worlds 3 to 7 are not in the tuple; `tools/lint_data.py` STREAMING_PROJECTS already lists them | add a row per world; this is the one tool change for each launch |
| Launch and Star Chart | `Services/Launch.luau` (`NoNextWorld` when the next world is not `built`), `StarChartScreen`, `WorldCards` | works for worlds 1 to 2 | flipping `built = true` and a `placeId` opens the path |
| Economy rows | `Modules.luau` (per world), `KeyMaterials.luau`, `Quests.luau` Field Notes, `DailyQuests`, `Outposts`, `Habitats`/`HomeBuild`, `Spawns.luau`, `Species.luau`, `Music.luau`, `Weekly.luau` | worlds 1 and 2 only | data rows; no code unless a new rule or job |
| Station skins | `data/StationSkins.luau` | World 3 has three skins (vending table, charging bench, signal lamp) | data; Tinker job is a data row (`Jobs.luau`, `unlockWorld = 3`) with no 4th-station renderer yet |

Order of work per world: description json and pieces (art) -> generated WorldGen -> data rows (Worlds, Spawns, Species, KeyMaterials, Modules, Quests, Music) -> rule service and catch variant -> Star Chart card and place id -> publish row -> quality gate.

## 2. Per-world gap table

Legend: yes = built and wired, partial = preview or data only, no = absent. "Approved aliens" counts rows with `world` = N in `media/alien-production-v4/roster_audit.csv`: worlds 1 and 2 have 19 and 16 (every row is still `CANDIDATE_REVIEW_REQUIRED` until the reviews finish); worlds 3 to 7 have **0**; 11 rows are `TBD`.

| Item | W3 Neon Nexus | W4 Emberfall | W5 Pearlreef | W6 Dreamdrift | W7 The Eclipse |
|---|---|---|---|---|---|
| Layout file | partial (`NeonNexus.luau`, pilot only, camp deck at origin, shrine slot z 56, no biome patches or scatter) | partial (`Emberfall.luau`) | partial (`Pearlreef.luau`) | partial (`Dreamdrift.luau`) | partial (`Eclipse.luau`) |
| Generator description | partial: pilot district 200 x 200 | yes: full size, 2,103 caps | yes: 2,620 | yes: 2,323 | yes: 2,671 |
| Pieces (`pieces/`) | billboard, fountain, shop, spire, train, terrain | hut, ring, ruins, vent, volcano | camp, clam, coral, temple, terrain | hall, isle, lolly, moon, stair, terrain | arch, crystal, gate, islet |
| `Worlds.luau` row | yes (Warden Hephaestron, rule PowerSurge, catch Chase, fixedClock 0) | yes (Vulcanine, HeatMeter, dayClock 17.9) | yes (Poseidolphin, Tides, catch Reel) | yes (Morpheep, GravityFlip) | yes (Nyxling, Endgame, fixedClock 0) |
| `placeId` | 0 | 0 | 0 | 0 | 0 |
| `built` | false | false | false | false | false |
| Species | none (special-weather names Voltwisp and Hephaestron are placeholders, not in the roster audit) | none (Cinderling, Vulcanine placeholders) | none (Pearlback, Poseidolphin placeholders) | none (Floatling, Morpheep placeholders) | none (Shadeling, Nyxling placeholders) |
| Spawns (`Spawns.LiveBiomes`) | no | no | no | no | no |
| Modules, key materials | no (KeyMaterials stops at world 2) | no | no | no | no |
| Field Notes / quests | no (`Quests.FieldNotes` rows 1, 2 only; JetBoost gear unlocks on "World3FieldNotes", price 0) | no | no | no | no |
| Mechanic code (the rule) | no reader for `PowerSurge` | no reader for `HeatMeter` | no reader for `Tides` | no reader for `GravityFlip` | no reader for `Endgame` |
| Catch variant | Chase built (data) | Standard | Reel built (data) | Standard | Standard |
| Music | no (`Music.luau` bed table has 0 to 2) | no | no | no | no |
| Skies and Lighting | yes (preview rows) | yes | yes | yes | yes |
| Landmarks | no rows (the Shrine reuses World 1 text) | no | no | no | no |
| Props | pilot prop set (`WorldKitNexus`, `WorldKitTowers`) | `WorldKitEmber`, `WorldKitForge` | `WorldKitPearl`, `WorldKitReef` | `WorldKitDream`, `WorldKitToybox` | `WorldKitEclipse`, `WorldKitRuins` |
| Star Chart card | partial (`WorldCards` palette row, no picture) | partial | partial | partial | partial |
| Place project and builds | `world3.project.json`, preview builds in `build/` | `world4.project.json`, builds | `world5.project.json`, builds | `world6.project.json`, builds | `world7.project.json`, builds |
| Mount species and mount rows | no (Climb, Glide traversal names only) | no | no (Swim name) | no | no |
| Art middle score (PROJECT_STATE round 16: world 0 = 8, 1 = 6.5, 2 = 7.5, then 3 to 7 below; target 8.5) | 8 | 7.5 | 7 | 7 | 7.5 |

The scores are art scores for piece boards, not playable loops.

## 3. What each world waits on

| World | Waits on | Reference and approval | Signature verb (GAME_DESIGN "World signatures") |
|---|---|---|---|
| 3 Neon Nexus | roster: no approved alien is assigned (the owner has not assigned the 11 TBD aliens; the 19 + 16 in worlds 1 and 2 are in review); a rule service; the Tinker 4th job and station; modules and key materials; a decision on pilot (200 x 200) vs full size | owner decision: which aliens belong to World 3 (roster_audit.csv has none); concept board per piece | Rooftop parkour: jumps, zip lines, vents that launch you; robotic aliens that power up at night. Chase bar: a chrome Legendary flees across rooftops. Special area: Server Farm core room (Power Surge boosts luck and spawn speed). Secret: hidden arcade via a vent obby |
| 4 Emberfall | roster; Heat Meter service (stay near Cooling Vents); Heat Suit gear; modules | owner assigns aliens; concept board `ember_earlier.jpg` approved for look | Heat runs: dash between vents before the meter fills. Special area: Obsidian crystal garden (cool, slow, Rares nest). Lava Warden: two-stage catch. Secret: magma bridge during Ashfall |
| 5 Pearlreef | roster; Tides rule (weather cycle); Swim Fins and swim traversal; Reel variant tuning; breath-limited dive | owner assigns aliens; concept `05_Pearlreef.jpg` | Fishing: cast and reel bar (built as variant); special area: bioluminescent fountain (+luck); Cosmic caught with a double bar in King Tide. Secret: sunken hold via kelp maze |
| 6 Dreamdrift | roster; Gravity Flip service (gravity is a Workspace property, per-player flips need care for streaming); rhythm floor; route design | owner assigns aliens; concept `06_Dreamdrift.jpg` | Gravity flip parkour; Music Box Hollow rhythm floor (catches on the beat); Legendary caught upside down. Secret: cloud stair that stays only while you jump |
| 7 The Eclipse | all six earlier Wardens (the gate needs all Wardens, D design); a gauntlet that reuses every verb; a story gate | owner decides last; no aliens assigned | Everything learned; the Gate; the Eclipse alien through the hardest bar; no secret ("the world is the secret") |

## 4. Order and why

1. **World 3** first (R-ASK-015). It is the only world whose signature (the Chase bar) already has its catch variant, whose station skins exist, and whose pieces score 8. Its rule (Power Surge) is a weather: it fits the existing weather and spawn systems (the special weather and its signature species are data on `Worlds.luau`; the surge "boosts luck and spawn speed inside" a room is the only new service). It also forces the shared pieces every later world reuses: the data-only world build, the publish row, the Tinker station.
2. **World 5** second: the Reel variant is built, so its verb is data; the new code is the swim traversal and a breath meter. Highest uniqueness for the effort, and the one world that really feels different (design: "the fishing world").
3. **World 4**: the Heat Meter is a simple per-player timer service in the Heater pattern; a light pressure mechanic, so build after the pattern (a rule service) is proven by 3 and 5.
4. **World 6**: gravity flip is the riskiest rule technically (physics, streaming, mobile frame time) and needs route level design, so last of the four.
5. **World 7**: needs every other world's verb and Warden; build once 3 to 6 are live. Until then keep the Star Chart row hidden; do not ship a placeholder with "More worlds coming".

Between worlds: flat 6 to 7 h of ship time each (see the progression review), the new-world checklist in section 5, and a Wardrobe tier.

## 5. Per-world quality gate (all must pass before `built = true`)

| Gate | Measure |
|---|---|
| Playable loop | a fresh profile arrives from the previous world, catches, seats, builds all five modules, catches the Warden, launches; no step requires an unbuilt system (spec plus a Studio run) |
| Distinct verb | the signature verb is in the first 10 minutes and changes at least one decision (not only visuals): a rule service or a catch variant, with a spec for its pure logic |
| Economy within targets | `tools/balance.py` with the world's rows: 6 to 7 h continuous, no wall over 90 min without a sub-goal, key materials not blocking more than 45 min each, income ratio within 10% of the pattern; `progression_sim` day counts at 20 and 45 min/day |
| Species | at least 14 species with the same tier ladder and the Warden, all with approved references (never invented); Spawns tables lint clean; Cosmic and Secret routes present |
| Phone UI | every new string keyed, UI Scale-only, iPhone SE and iPad checked; no new always-on HUD text |
| Perf budget | the part count and light count from `world_gen.py --report` within the budget in `kit.json`; wild cap (`SpawnMaxWild` 80) and cull respected; a real phone number once the Mac has one (open blocker) |
| Three-reviewer score | the three checkers score at least 8.5 each (R-WORLD-018) on terrain, pieces and the whole board |
| Publish | a `PROJECTS` row, `placeId` filled, `built = true` last, analyze clean, tests green, `./tools/check.sh` exit 0 |

## 6. Reuse versus new code, by world

| World | Reuses | New code |
|---|---|---|
| 3 | world_gen, pieces, WorldGen3, Chase variant, StationSkins, Worlds row, Launch, Star Chart | `PowerSurge` rule service (luck and spawn speed in the core room), Tinker station and job reader (a 4th station), Jet Boost gear, a roster from the owner |
| 4 | everything above | `HeatMeter` service (per-player meter, Cooling Vent zones, a safe-at-camp rule), Heat Suit gear, an Ashfall bridge |
| 5 | everything above plus the Reel variant | swim traversal and breath meter, the trench dive, Swim Fins gear, the double bar for the Cosmic (a CatchVariants row with a second bar) |
| 6 | everything above | `GravityFlip` service and per-route design, rhythm floor catches on the beat (a bar variant with a beat input), the jump-held cloud stair |
| 7 | everything above | the gate's all-Warden check (`modules` and `Launch` conditions), the gauntlet, a hardest-bar variant that combines Chase, Reel and the rest |

Shared to build once: a data checklist test (`tools/lint_data.py` already skips unbuilt worlds' species references; extend it to require Spawns and Modules rows once `built = true`), a publish row helper, and the wardrobe and mastery systems from the progression review so every new world has a reason to be revisited.

## 7. Open owner decisions

1. Which approved aliens belong to World 3 (none are assigned; the 11 TBD aliens are not touched without an owner decision).
2. World 3 pilot (200 x 200) or full-size description.
3. Flat 6 to 7 h per world instead of the 1.5x pattern (recommended).
4. Remove or keep the Star Chart rows for 4 to 7 until each is built (recommended: show locked only for the next world).
