# Round 19B report (R-ASK-031), 2026-12-27

Status: **partly delivered.** The package `Catch-an-Alien-19B.zip` named in the directive was never on the Mac (Downloads listed and Spotlight searched at receipt and again at the end). So `START-HERE.md`, the checksums, the visual references and the Zapfinch study were not read, and nothing below was compared against them. The work done follows the nine directions in the message itself.

Build to play: `build/owner_r19b_default.rbxl` (the Round 19A and Round 18 owner builds are untouched). Everything is behind `Flags.Round19B`, off in production. Nothing was published, uploaded or spent.

Media: `r19b_media/`. "Before" is the Round 19A set in `r19a_media/`; no camera-matched before and after pairs were made this round.

## What was done, by direction

| # | Direction | State | What was seen on screen |
|---|---|---|---|
| 1 | Cinematic crash, one spacecraft | Built, seen | Three shots with captions; the falling ship is built from the same data as the wreck (white hull, green stripes, orange engine). Failure shot, flight shot and wreck seen (01 to 04). The first (cruise) shot was not captured. Launch and the ship celebration already use the same wreck model (read in code, not replayed). |
| 2 | Storytelling, onboarding, guidance | Small | Only the three cinematic captions were added. The briefing and objective card are as in 19A. |
| 3 | Same island size, better scenery | Partly | Path-side groves on the bare lawns, rounder stepped-crown wild trees (110 placed), uneven cliff skylines, wider Stream Bend fall, far sea that no longer ends in a white line. |
| 4 | Entrance and landmark audit | Partly | Hidden Glade entrance rebuilt as a terraced mossy knoll with a boulder cave mouth and lamps (06). This was my reading of "the poorly constructed entrance"; the package may name another. Shrine backdrop cliff given a crown and ledges (08). Not audited: RuinArch, VineArch, RockArch, RootArch, FallsRecess, the old tunnel mouth. |
| 5 | Mossy stone, lighting, night, vegetation | Built, seen | Yellow and periwinkle stone replaced by lichen grey with green caps (07). Day sky clearer; night is a moonlit blue with lantern glow (06). |
| 6 | Same-species clustering, exploration reward | Built, measured once | At most 2 of one species per habitat in the live run; species per ring 1:2, 2:8, 3:9, 4:4. Tier odds and quotas unchanged. 72 placed, 66 placement attempts found no habitat. |
| 7 | 3D alien modeling standard | **Not started** | Needs the package. No alien model was changed. |
| 8 | Console interface everywhere | Partly | Shared panel pieces and a runtime contrast pass; Menu list and Ship panel seen and readable (05). Not opened this round: Build, Aliens, Codex, Shop, Quests, Settings, the Reveal overlay; rarity pills, toggles and sliders are not converted. |
| 9 | Preserve progression, voluntary catching, accessibility, economy | Kept | No change to those systems; skip and Reduced Motion paths of the cinematic are the old code. |

## Measurements
- `./tools/check.sh` on the final code: exit 0, "check: all of CI's steps pass" (914 Python tests, 1,972 headless specs, 0 failed).
- One camera behind the player at camp, this Mac, Studio: 57 frames a second, 214 draw calls, 82,420 triangles, 747,935 shadow triangles. Ground parts 13,488 (19A: 12,848); the 19B budgets were raised to fit. No paired 19A reading was taken from the same camera, so the cost of this round is not known. Shadow cost was already the 19A concern and has not been cut.

## Honest list of what is still wrong or unknown
1. Nothing was compared to the supplied references, and no acceptance criterion from the package was applied.
2. Direction 7 not started; direction 2 barely touched.
3. Stone still shows a regular brick course pattern (it reuses an already uploaded tile; a new tile is an upload). In shade it leans slightly green.
4. The generated sea can still be told from the far sea from high up as a faint square.
5. The Stream Bend fall is still narrow and half hidden by trees.
6. The trail sign stands in front of the glade gate.
7. Most secondary screens were not opened after the second interface pass.
8. No phone-size check, no touch or controller input, no unassisted full playthrough. Inputs used: scripted keyboard and scripted clicks in Studio only.
9. Performance not compared with 19A.
10. Checkpoint 2 (5abb160b) was pushed while one Python test was failing (a rounded padlock written in the Ship screen); fixed in the next commit.

# Continuation (R-ASK-032), 2026-12-27

The reference package was verified (12 of 12 SHA-256 checks) and kept in `reference/round19b/Verdant19B/` (git-ignored). START-HERE.md was read in full and every section below is reconciled against it. Everything stays behind `Flags.Round19B` in the dev builds; nothing was published, uploaded or bought, and the owner's own Studio window was never touched.

## Reconciliation against START-HERE.md

| Section | State | Seen on screen in Studio | What is still short |
|---|---|---|---|
| Alien art: Zapfinch, Moop, Otis | Rebuilt to the study's standard with a new pipeline (`tools/alien3d`), two review rounds | Yes: all three on a plain stage front and rear, Moop in the world at catch distance and in the catch bar, Zapfinch in the world as the undiscovered silhouette | Studio plays the Parts version (95 to 146 Parts each); the MeshPart version needs an upload, which is not authorised. Second-round sheets not yet scored by an independent reviewer. Otis was only seen on the stage, not in a habitat |
| Alien art: roster audit | Audit sheets of all 39 models in four views each | Yes (three sheets) | Sheets are small; the other 36 species are flagged unreviewed, not rebuilt (owner asked for side-by-sides first) |
| Opening | Four-shot crash sequence with the real ship model, caption, skip guard, Reduced Motion shot | Yes: chase from above the tail with the caption, wing brushing the pink branch, low wide skid, hold on the wreck. The wide camera was blocked by a tree trunk and was moved | Engine-cut sound has no asset. Reduced Motion, skip and two-client safety were not watched this pass. The Moop in the hold shot is small in frame |
| Make freedom useful | Exact premise lines, distance-aware guidance, any first recruit advances the step, payout line, plate guidance with real counts and cost, Ship panel lines, Stream Bend clue | Yes for the Moop-first path, played through the first paid repair (below) | Another-Common-first, Zapfinch-first, missed catch, exit, skip and rejoin paths rest on unit tests only. Stream Bend stamp is saved but not shown in the Codex. Footprints and ripples before rarer encounters are not built |
| Habitats | 28-stud same-species spacing, anchor reservation, defer and log, soft home radius, social groups only for Puffpuff | Attributes read live, day and forced night | Roaming and respawn after a catch were not watched over time. The tutorial trainee spawn still bypasses spacing. Contact shadows not audited |
| Environment | Two false doors replaced by sealed carved gates to the Creek.png standard, Glade gate finished, petal flowers, stepped cliff ledges, waterfall sightline opened, landmark arches given footings and backs | Yes: all three gates (three passes), camp at night | Petal flowers, ledges, the opened sightline and the finished arches were not looked at one by one. Four plateaus got no ledges (they cost habitat anchors). `FlowerPatch` (imported mesh, cubes on sticks) is unchanged and still stands by the camp. No cost was cut; cost went up |
| Interface | Console skin on every screen the worker touched, Quests lead row with Track, state words on locked rows | Yes: Quests, Ship (before and after), Codex, catch bar, HUD objective | Not opened this pass: Gifts, Shop, Fuse, crew, Settings, Mail, Leaderboard, Gallery, Star Chart, Wardrobe, Playtime, Visit, Afk, Release, Reveal, confirmations. No 568 by 320 or 667 by 375 captures this pass. Controller back focus untested |
| Prove | One fresh run to the first paid repair, performance at five cameras on both builds, full check | See below | No detour run, no matched phone captures, no submenu transition captures, no production flags-off smoke test this pass |

## Which entrance the owner saw

The owner's "tan black doorway with dangling planks, cyan pillars and a stream" matches recipe `FallsRecess` beside the Stream Bend falls: a dark niche slab on a cliff with cyan crystals, decoration with nothing behind it. A second false door, `TunnelMouth` at (-78,-158), had the same fault. Both were replaced with sealed carved reliefs (`CreekSpring`, `CreekRelief`). This identification is by description and position; the owner's exact screenshot was not available to match pixel for pixel.

Three passes were needed, each found by looking in Studio:
1. The first build stood free at the island edge with open sea behind it, and its roots were straight dark beams that read as the same dangling planks.
2. The second build put the gate on top of the cliff instead of in front of it.
3. The third sits at ground level against a 20-stud cliff by the stream, with segmented mossy roots, steps, a spring, one warm lantern and repeated cyan carving.

## Fresh run to the first paid repair

One run in the 19B dev build, new profile, no passes, no chat commands. Inputs were sent through the Studio tool (keyboard, mouse clicks on real buttons, and the tool's walk-to-point), not by hand, so this says nothing about how easy it feels to a person.

- Cinematic to control, then plate reads "Recruit Moop by the wreck to earn Scrap."
- Walked to the Moop: plate changed to "Press E to recruit Moop." and the prompt read "Catch Moop".
- E, then three Space presses on the bar: caught first try. Scrap 0 to 76, crew rate +60 a minute, plate "Moop earned 1 Scrap for repairs."
- Plate then read "Find 3 more Wreck Plates" with the count and the 60 Scrap cost.
- Collected three plates (walk, E at each), plate "Fit the plates at your ship".
- Menu, Ship, Pay 60 Scrap, Add Wreck Plate three times: Hull Frame paid and assembling.
- About 4 minutes of game time, no failed step.

Faults found and fixed during the run: dark type smeared by its own outline on cream panels ("Locked", "Collect parts", quest objectives), fixed at the source in the console sweep; an unfinished quest showed a live-looking Claim button, now "Not yet"; the lead row's reward line was cut off; the plate's "you have N Scrap" figure went stale and was removed; the payout hint was reworded; the Ship panel's two guidance lines ran together.

Found and not fixed: a "Catch Rush" event paid 500 Scrap for a single catch in a one-player server, which swamps the first-repair pacing. It is an existing feature and the trial economy is frozen by directive, so it is listed for the owner. The plate says "recruit" while the prompt says "Catch".

## Measurements

Spacing, read live from `Workspace.World.Wild` (day, then forced night): nearest same-species pair 28.7 to 30.1 studs, median 64 to 84, at most 2 of a species in a habitat, population 50 to 52, one species missing by day (Radish) and none at night.

Same five cameras on both builds, 120 frames each, this Mac, with a test run going in the background, so treat frame times as rough:

| Camera | 19A p95 ms | 19B p95 ms | 19A draw calls | 19B draw calls | 19A shadow tris | 19B shadow tris |
|---|---|---|---|---|---|---|
| Camp | 22.7 | 26.9 | 315 | 314 | 613,059 | 690,985 |
| Falls | 17.7 | 18.4 | 115 | 123 | 340,159 | 434,423 |
| Glade | 18.8 | 19.3 | 130 | 124 | 230,741 | 328,809 |
| Lake | 18.9 | 25.9 | 177 | 172 | 381,699 | 349,315 |
| Overlook (worst) | 26.8 | 22.5 | 691 | 662 | 716,607 | 799,965 |

Memory 4,976 MB against 4,967 MB. Workspace parts 25,586 against 29,721. The target was no increase in the worst view: its frame time and draw calls did not rise, its shadow triangles rose 12 percent, and shadow triangles rose up to 42 percent elsewhere. This target is not met for shadow cost.

## Rollback

Set `Round19B` to false in `dev.default.project.json` (or build with `default.project.json`): the island, cinematic, onboarding, spacing, console fixes and the three new models all fall back to Round 19A. Removing the `DevModels19B` line alone restores only the old alien models. Older owner builds are untouched in `build/`.

## Files

- Alien pipeline: `tools/alien3d/` (specs in `species/`), outputs `media/models-v4/<Id>/`, `dev/models19b/`, generated `src/shared/data/Rigs19B.luau`, test `tools/tests/test_alien3d.py`, note `docs/vault/06-art-pipelines/Alien-3D-Standard.md`.
- Media: `docs/production/reviews/r19b_media/` (`aliens/`, `cinematic/`, `environment/`, `onboarding/`, `ui/`).
- Owner build: `build/owner_r19b_default.rbxl`.

## Checks

`./tools/check.sh` on the final tree: exit 0, "check: all of CI's steps pass", 922 tool tests, 1,997 headless specs in 139 files. The first run of the day failed twice and both were fixed: the new alien test clashed with older modules of the same species names, and the cinematic spec had an unclosed loop. Passing these checks is not visual acceptance; what was and was not seen on screen is in the table above.

## Later the same day: second pass on the open list

- **Production flags-off smoke test: done.** `tools/dev_build.sh --prod` build opened in the coordinator's Studio window and played: `Round18`, `Round19A` and `Round19B` all false, no `DevFlags`, `DevModels` or `DevModels19B` folders, old Zapfinch model, old HUD, one console error which came from the test script itself asking for a module at the wrong path. Capture: `r19b_media/flags_off_production_smoke.jpg`. Nothing was published.
- **More screens seen:** Menu list, Gifts and Spin, Settings, Quests after the fixes (`r19b_media/ui/`). Two faults found in Settings and fixed at the source: a legacy blue section band (now cream) and the chosen-level check mark hanging half outside its button over the neighbour (now inside the button). The Quests lead row was too short for its reward line and was made taller; seen fitting in the owner build.
- **Stream Bend stamp** now shows as a third pill in the Codex header once earned. Built and unit-checked; not seen on screen (the clue was not walked).
- **Shadow cost:** 396 of the 705 boxes in the Round 19B recipes (petals, roots, moss, carved diamonds, vines, anything under 2.5 studs) no longer cast shadows. The five-camera measurement was **not** repeated afterwards, so the table above still shows the earlier, higher figures.
- **Tutorial trainee** now spawns at the first spot by the wreck that keeps the species spacing from other live Moops; a lone player's spot does not move. The spot is not checked for walkable ground, and this was not tested with several players.
- Still not opened on screen: Shop, Fuse, crew list with an alien, alien detail, Mail, Ranks, Gallery, Star Chart, Wardrobe, Playtime, Visit, Afk, Release, Reveal, confirmations, and both phone sizes. In Gifts the spin wheel is still a dark navy block on the cream panel, which reads as the old style.
- Full check after these changes: exit 0, 922 tool tests, 1,998 headless specs.
