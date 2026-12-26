# Round 19A report (2026-12-26)

Everything here is behind `Flags.Round19A` (off in production, on in the `dev.*` builds). Nothing was published, uploaded or bought. The owner build is `build/owner_r19a_default.rbxl`; the Round 18 owner build `build/owner_r18_default.rbxl` was not opened or changed.

## Verdict

The first-play sequence now explains itself and works end to end, the island is larger and shaped like an island, creatures stand on the ground and live in habitats, and no habitat is guaranteed a Rare. The look is **not** at the level of `Opening.png` and `Outer-loop.png` yet: an independent critic scored the stills 3 to 7 out of 10 (lighting 3, terrain 5, HUD 7). The scale targets of 25 to 40 seconds to outer destinations are **not** met and cannot be at this size. Both are set out below with what it would take.

## 1. Reference package

- `~/Downloads/Catch-an-Alien-Verdant-19A.zip` and the extracted `Verdant19A` folder: all seven checksums match. Kept permanently in `reference/round19A/` (git-ignored, like the earlier packages).
- `START-HERE.md` and the directive are copied word for word into `ROUND_19A_DIRECTIVE.md`. `FieldGuide.luau` was adapted into `src/shared/FieldGuide.luau` with its checks in the project test harness; it is not a second source of truth.

## 2. Map scale (OF-WORLD-009)

| Measure | Round 18 | Round 19A first pass | Round 19A now |
|---|---|---|---|
| Ground side | 400 studs | 480 | 560 |
| Foot-reachable area, water included | 104,332 studs² | 139,720 (x1.34) | 262,400 (x2.50) |
| Dry land | 1.00 | | x1.48 |
| Camp to the outer destinations, on foot | 11 to 16 s to the edge | 11 to 16 s | 12.6 to 19.4 s (farthest walkable spot 27 s) |
| Outer loop | none | partial | one loop, 1,974 studs, 123 s on foot, 62 s mounted |
| Longest stretch of loop with no landmark, habitat or fork | | | 5.4 s |
| Largest empty circle | | | 16 studs radius |

- Per destination (generator path times at walk speed 16): Deep Cave 12.6 s, Stream Bend 13.3, Hidden Glade 13.5, Root Grove 14.3, Waterfall Recess 17.6, Storm Ridge 19.1, Overlook 19.4.
- One real walk in Studio, camp to the foot of the Overlook: 32 s of wall time, which includes the pauses between the test tool's three hops. It is an upper bound, not a second measurement.
- **Target check.** Loop of 2 to 4 minutes: met at the low end (2 min 3 s). A landmark within about 15 s: met. 25 to 40 s to outer destinations: **not met**. A straight 25 to 40 s walk is 400 to 640 studs, so the island would need to be roughly 900 to 1,200 studs across (2.6 to 4.6 times this area). Reaching it at 560 studs needs barriers on every route, which reads as a maze; that was not built.
- **Mounts.** A mount at about twice walking speed crosses this island in under 10 s and laps the loop in about a minute. If mounts are coming, the island needs to be sized for the mounted speed, which argues for the larger figure, built as more habitat pockets and routes, not wider lawns.
- The starter area is unchanged: nothing within about 45 studs of the camp moved.
- Recommendation: play this size first. If it still feels small, the next step is about 800 studs with two more pockets and the destinations behind natural barriers (lake, climb, cave), measured again before going further.

## 3. Performance (OF-WORLD-010)

**The ratio.** Both earlier numbers were real but measured different things, and the report mixed them: 23,580 / 13,687 = 1.72 is every part of the world folder; 2.1 is the generator's ground parts alone (12,182 / 5,786). The 1.72 figure is the comparable one.

| World folder, server, same script | Round 18 | 19A at 480 | 19A at 560 (now) |
|---|---|---|---|
| Parts | 13,687 | 23,574 | 24,652 (x1.80 of Round 18) |
| Shadow casters | | 17,363 | 16,735 |
| Colliding parts | | 13,145 | 13,656 |
| MeshParts | | 2,276 | 2,490 |
| Textures | | 29,182 | 29,639 |

- Most expensive components now: ground caps 8,599 parts, ground bodies 3,288, water 848 (ground total 12,848, carrying 29,602 textures and 9,102 shadow casters); scatter 11,025 parts of which 7,549 cast shadows and 2,481 are meshes.
- The reachable area grew 88% between the two 19A passes for 4.6% more parts and fewer shadow casters. That came from thinning one-column bumps and the old plateau steps in the generator and from the build rules below.
- Build rules added (`src/shared/WorldCostMath.luau`, `data/WorldCost.luau`): boxes wholly inside another are not built; tufts, pebbles, thin petals and tiny boxes cast no shadow; no texture on faces that are buried, flush on the ground or facing out past the map edge; each ground chunk streams as one unit; small props are tagged for a future distance rule. Decorative scatter already has no collision (1,618 of 11,025 collide).
**Same five cameras, both builds, client render statistics (this Mac, Studio, 1081x547):**

| Camera | Draw calls R18 / 19A | Triangles R18 / 19A | Shadow triangles R18 / 19A |
|---|---|---|---|
| 2 south from camp | 384 / 475 | 97k / 135k | 404k / 735k |
| 3 west | 72 / 59 | 8k / 11k | 257k / 588k |
| 4 east | 110 / 188 | 14k / 28k | 328k / 632k |
| 5 south field | 135 / 163 | 18k / 40k | 187k / 471k |
| 7 oblique over the island | 741 / 1,660 | 244k / 503k | 277k / 536k |

- Both builds held the 60 fps cap from every camera (mean 16.67 ms), so frame time shows no difference on this machine. Whole client: 44,704 parts and 4,430 MB (Round 18) against 56,044 parts and 4,760 MB (19A).
- **Shadows are the largest increase: shadow triangles are about double from every camera.** That is the next thing to cut (larger props still cast; distant casters could stop), and it matters most on phones, which were not measured.
- Camera 3 sits inside new scenery in 19A, so its scene figures are not a fair pair; its shadow figure is.
- Frame time, earlier run: 60 fps held (16.7 ms mean, 17.5 ms worst over 8 s) in the cave on the 480 map, on this Mac in Studio, which caps at 60. **A paired flag-off / flag-on frame-time comparison was not done**: the first attempt was spoiled by other work using the processor, and a capped 60 shows no difference. Part, shadow and texture counts are the comparable measurements offered. No phone hardware was measured.

## 4. Alien rarity (OF-ALIEN-003)

- **No habitat is guaranteed a Rare or better.** Habitats decide which species may stand there; the approved tier weights (Common 50, Uncommon 27, Rare 15, Epic 6, Legendary 1.5) decide what is rolled. Those weights and every approved rarity decision are unchanged.
- A real fault was found and fixed: over a long session Rares piled up, because they are caught less often than Commons (simulation: 36.8% Rare or better standing, all 21 habitats holding one). Now a tier may not stand above its rolled share (at most 13 Rare or better in the world, in at most 60% of habitats), and an alien nobody is near leaves after 15 to 25 minutes so the mix keeps turning over. Simulation with the fix: 19.5 to 20.3%, at most 12 of 21 habitats. Detail in `r19a_rarity_review.md`.
- Live in Studio on the new island, a few minutes in: 57 wild across 16 of 23 habitats; Common 36, Uncommon 13, Rare 6, Secret 2. The two Secret are this week's featured alien (Puck), which comes through its own weekly path, not through habitat rolls.
- A second fault found on screen: habitat spawning was still gated by distance to the player, so only 11 aliens stood near camp. Fixed; spawning is map-wide.
- Turnover observed in a 20-minute session on the final island: 9 aliens left and were replaced; Rare or better stood at 9 of 57 early (in 8 of 23 habitats) and 4 of 57 at 20 minutes (in 3). Never above the caps.
- That session found a third fault: **Uncommons fell from 12 to 2 of 57 after nightfall.** The meadow's only Uncommon (Bix, the bee) is a day species, and under the existing fall-back rule an Uncommon roll for a meadow habitat at night became a Common. Fixed behind the flag: a Common or Uncommon roll with no species in its biome now is tried in the other habitat biomes (caves, groves, streams) before it falls a tier. Rare and better fall down exactly as before, so their effective odds are unchanged. The path ran live (the `HabitatBiomeRetry` counter), but **the night case itself was not re-observed**: the test tool cannot force night on the running server.
- Start-of-session Uncommon counts vary a lot between runs (3, 12, 13, 3, 10 of 57). Commons arrive in groups of two or three, so they fill the cap quickly. Worth watching in play; not changed.

## 5. Tutorial and How to Play (OF-GAME-005, OF-UX-*)

- Premise at control handoff, also when the briefing is skipped: "Your ship crashed. Recruit aliens to repair it and fly to the next world."
- One objective plate with one stable title, "Repair your ship", and a line per step: "Recruit Moop to earn Scrap", "Find 3 more Wreck Plates", "Fit the plates at your ship", "Your crew is building it", "Catch a second alien. More crew, more Scrap."
- Catch panel: one name, one instruction, one band. "Stop in green. Gold is perfect!" is true (gold is the server's Perfect band). Leave stays.
- First discovery: "Moop earns Scrap for ship repairs.", the one-time reward and the per-minute rate shown separately, and "See Moop at work" (assignment is automatic, so the button does not pretend to assign).
- **How to Play** is the first row of the Menu and also opens from the objective plate. Seven short picture cards: why you are stranded, why catch aliens, how catching works, how workers earn Scrap, building ship parts, new worlds, collection and fusion.

**Played in Studio, keyboard, no commands, fresh save:** arrival, briefing, premise, catch, discovery card, worker highlighted with a marker, three Wreck Plates, ship panel, pay 60 and fit plates, hull assembling, hull complete at 1/5, next step shown, How to Play opened, paged and closed, a second catch in the cave. Media in `r19a_media/play/`.

## 6. Creatures on the ground (OF-ALIEN-001, -002)

Six-second sample of all 57 wild aliens on the 480 map:

- Mossbop, Pebblet, Twiglet, Zapfinch, Sparkfox, Puck: mean gap within 0.05 studs of the ground; Mossbop's hop peaks at 0.4 to 0.57 for about 5% of the time.
- Puffpuff sits 0.38 into the grass on purpose (a seated ball). Glimmo hovers 1.4 to 1.9 on purpose, with a shadow under it.
- Every alien has a contact shadow.
- Exception on the 480 map: a far, small Sparkfox stood 1.76 studs high until the player came near. Not seen again.
- **Re-measured on the final 560 island (57 aliens, 6 s):** Mossbop, Twiglet, Sparkfox, Zapfinch, Panpipe mean gap 0.00 to 0.07 studs; Puffpuff seated -0.35 by design; Glimmo and the bees hover by design with shadows (`play/18_bees_hover_with_shadows.jpg`); Rocklobbers sit on the ground (`play/17_rocklobber_grounded.jpg`). A Snailbyte in the cave read 1.9 low to the script but sits on the floor on screen (the ray hits the cave rock). Three of 57 had no shadow disc found by the script; not identified.
- Labels: none during a catch, a reveal or a card; only the guided alien during the first catch; at most two plates otherwise.

## 7. Phone sizes

Studio's device simulator, landscape, Play started with the device set: 667x375 and 568x320. Briefing, premise plate, HUD, catch panel ("Tap to stop in green"), discovery card and How to Play all fit with nothing clipped. Media in `r19a_media/mobile/`.

- **Emulated, not a real device.** The tap that stops the catch bar could not be driven by the test tool (its click is a mouse click, not a touch); the catch was finished with the keyboard. Touch input is unverified until a hand does it.
- Menu labels were cut off or split inside a word at 568x320 (`568_menu_before_fix.jpg`). The first fix did not hold on the emulated phone ("Ques/ts", "Code/x"); the cause was the list being squeezed to 90 px rows between the thumbstick's whole touch zone and the Menu pill. The list now clears the drawn stick instead, and a single word shrinks slightly before it would ever break. Seen fixed at 568x320 (`568_menu_after_fix.jpg`).
- The objective plate's tap target was 32 by 17 px; the whole plate is now the target (313 by 91 px on desktop) and opens How to Play (`play/16_plate_opens_how_to_play.jpg`).
- Tablet and gamepad were not checked this round.

## 8. Visual fidelity (OF-VIS-004)

- Matched cameras, Round 18 against Round 19A: `r19a_media/matched/` (`before_*`, `after_*`, `cameras.md`), including views facing away from the camp and the top-down map. Camera 3's old position is now inside new scenery.
- `Shuttle.png` is used as supplied on the objective plate, drawn at runtime with no upload; the nested tile is gone. Sheet at 32 and 48 px: `r19a_media/ui/shuttle_compare.png`. The supplied icon is crisp at both sizes; the project's own drawn icons are muddier at 32 px.
- Independent critique of the stills: `r19a_independent_visual_review.md`. Scores: opening view 4, HUD and plate 7, terrain and loop 5, vegetation 4, lighting 3, composition away from camp 4, creature placement 4, polish 4. The critic saw stills only and did not open `Owner.webp`.
- Acted on after the critique, and seen in the owner build: uncaught species are plum shapes instead of near-black ones (`play/15_plum_silhouettes.jpg`); the sea runs to the horizon (`play/14_far_sea.jpg`; it stopped in a hard line off the coast).

## 9. Remaining criticisms (honest list)

1. **Lighting and colour** are the weakest part: flat lime green by day, and a saturated blue night within three minutes of play (`play/12_overlook_night.jpg`). Not changed this round; it is a look decision worth its own pass.
2. **Three yellow box-shaped plateaus** and two flat grey discs still read as placeholders (`matched/after_7_oblique.jpg`, `after_5_south.jpg`). The warm stone was chosen this round to answer "one grey wall"; on screen it is a stronger yellow than planned. Left for the owner to choose: keep, mute to a mossy grey-green, or reshape.
3. **Lawns are still bare** between features: little ground cover, a straight road south.
4. **The three pockets**, now seen in Studio (`r19a_media/pockets/`): the Overlook (switchback steps, rock arch, summit marker) and Root Grove (a large teal tree with hanging lanterns in a copse) are recognisable. **The waterfall at Stream Bend is a thin strip half hidden behind trees** and does not read as a destination yet.
5. **Outer destinations are 13 to 19 s away**, not 25 to 40.
6. **Old pixel style remains** in the Ship panel, the Menu list, and the reveal card for a catch with an overlay such as Gold or Shiny (`play/11_old_reveal_still_used.jpg`). Carried as T-R19.
7. **Catch camera** lifts but does not turn, so the alien can sit off-centre beside the avatar.
8. **The cave is dark**: the avatar is nearly black inside it.
9. Shuttle and tree still need real meshes (needs upload permission; T-R18-ASSETS).
10. The Build prompt appears 14 studs from the ship's centre, which is behind the wreck; a player following the marker gets it at the wing.

## 10. Not done

- Any real phone, tablet or gamepad; touch input by hand. Frame time on a device that is not capped at 60.
- The night spawn fix observed at night.
- The Mac lost power during the round. Nothing was lost (everything was committed and pushed); Studio was restarted on the owner build and the four late fixes (plum silhouettes, far sea, Menu labels, plate tap target) were then checked on screen.
- Fresh-player questions (why catch aliens, what Scrap does, where to go next): nobody was present; pending.
- No owner-confirmed box is ticked. Round 19B was not started. Other worlds were not touched.

## 11. Checks

- `./tools/check.sh`: all of CI's steps pass (strict analysis clean, headless specs, generator tests, lints).
- Studio output on the owner build: no errors; 12,848 ground parts against a budget of 13,000; 55 services started.

## 12. How to play it

Studio is open on `build/owner_r19a_default.rbxl` in Edit mode. Press Play. Avoid Escape if a click seems dead: it opens Roblox's own menu over the game.
