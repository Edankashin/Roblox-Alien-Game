# Project state

## Zapfinch redesign rejected; comparison package and continued verification delivered for review (2026-12-28, R-ASK-036)

- Review: `docs/production/reviews/2026-12-28_zapfinch_comparison_and_verification.md`; media in `docs/production/reviews/r19c_media/closeout3/` and `r19c_media/zapfinch_compare/`.
- Owner decision: the 19B/19C Zapfinch is rejected (OF-ALIEN-006). **No mesh upload. Alien remodelling is paused** (Otis triangle work too). No new design until the owner says how the concept is to be restored.
- Package: `reference/zapfinch_comparison_2026-12-28/` (git-ignored; 19 versions, GLBs, textures, scripts, Blender files, five matched views each) and `~/Downloads/Catch-an-Alien-Zapfinch-Comparison-1..9.zip`. New tools: `tools/alien3d/compare_render.py`, `compare_sheet.py`, `save_native_blend.py`.
- Dev build shows Zapfinch's original cube model: `AlienModelVersion.Species.Zapfinch = "Original"` (coordinator's decision; `"19B"` / `"19C"` still selectable).
- Opening that never played: cause proven and fixed (arrival watchdog ended it when the avatar was replaced while loading); three untouched first Plays recorded.
- Corrected: the engine "camera reset after spawn" of the previous entry is not established; the Studio tool resets the camera during `execute_luau` (see `docs/vault/04-roblox-engine/Studio-By-Script.md`). Never run a script while judging a cinematic.
- Phone fixes: How to Play layout, Ranks singular, caption and plate reason lengths.
- Owner build `build/owner_r19c_default.rbxl` rebuilt on the final source; my Studio left in Edit on it, simulator off.
- Open: BACKLOG `T-R19C-CLOSEOUT-OPEN`, `T-ZAPFINCH-COMPARE`.
- No Round 20, no upload, no publish, budgets unchanged, `stash@{0}` untouched.

## Round 19C closeout with the Stream Bend package delivered for owner review, not complete (2026-12-28, R-ASK-035)

- Review: `docs/production/reviews/2026-12-28_round19c_closeout_streambend.md`; media in `docs/production/reviews/r19c_media/closeout2/`.
- Owner build `build/owner_r19c_default.rbxl` rebuilt on the final source (previous kept as `owner_r19c_default_before_streambend.rbxl`); my Studio left in Edit on it, device simulator off.
- Applied: Stream Bend rebuilt from the Lean study inside the same budgets; arrival keeps the camera until it ends (a second camera writer was found); character wait 45 s with a printed exit; letterbox caps and a short premise line for phones; phone-size menu, quests, codex, aliens and ship fixes.
- Measured: controlled B-C-C-B, C-B-B-C performance runs with one Studio session; no repeatable gap; budgets unchanged.
- Open (BACKLOG `T-R19C-CLOSEOUT-OPEN`): the opening that sometimes never starts (cause probable, not proven); Stream Bend side walls, divider and right-bank marker; Reduced Motion take; reconnect and second player; non-Moop first recruit, trainee reachability, night respawns; phone screens not re-captured; one glade stall in eight runs.
- The Zapfinch mesh upload question is closed: the owner said not to upload it (2026-12-28, R-ASK-036).
- No Round 20, no upload, no publish, `stash@{0}` untouched.

## Round 19C closeout delivered for owner review, not complete (2026-12-27, R-ASK-034)

- Review with paired evidence and open failures: `docs/production/reviews/2026-12-27_round19c_closeout.md`; media in `docs/production/reviews/r19c_media/closeout/`.
- Owner build `build/owner_r19c_default.rbxl` rebuilt (previous kept as `owner_r19c_default_before_closeout.rbxl`); my Studio left in Edit on it; the owner's 19A Play session untouched.
- Applied: owner alien picks (`src/shared/data/AlienModelVersion.luau`), opening fixes (dark cover, locked Moop camera, scenery index, plate beat, loader cap counts from progress), Stream Bend recompose, phone-size interface fixes.
- Open (BACKLOG `T-R19C-CLOSEOUT-OPEN`): skip path leaves the avatar in front of Moop; stamp in Codex unseen; reconnect and second player untested; performance comparison not controlled while a second Studio session plays; remaining phone captures; Stream Bend cliff consolidation.
- Waiting on the owner: permission to close the 19A session for a controlled performance run; permission to upload the Zapfinch mesh (prepared, 3,002 triangles, not uploaded).
- No Round 20, no upload, no publish, budgets unchanged, `stash@{0}` untouched.

## Round 19C delivered for owner review, not complete (2026-12-27, R-ASK-033)

- Report: `docs/production/reviews/2026-12-27_round19c_report.md` (what was seen against headless only, reviewer findings, performance table, remaining issues). Owner build `build/owner_r19c_default.rbxl`; rollback `Flags.Round19C = false`.
- `./tools/check.sh` passes (2,077 specs). Independent reviewers still reject parts of every area: waterfall not a destination, aliens not clearly better than 19B, pass-4 cinematic not re-reviewed, small-screen interface never opened.
- Open regression: frame time at camp, lake and overlook is worse than 19B with level geometry; cause not found.
- Next (do not begin Round 20 without the owner): the seven items at the end of the report. A worker's `git stash` entry is still present, untouched.
- No publish, no upload, no spend. T-R18-ASSETS and the alien mesh route still need upload permission.

## Round 19B continuation delivered for owner review (2026-12-27, R-ASK-032)

- Package verified 12 of 12 and kept in `reference/round19b/Verdant19B/` (git-ignored). Report with the reconciliation table: `docs/production/reviews/2026-12-27_round19b_report.md` (section "Continuation").
- Done and seen in Studio: three aliens rebuilt to the new standard (`tools/alien3d`, [[Alien-3D-Standard]]), four-shot crash cinematic with a cleared wide camera, premise and distance-aware guidance through the first paid repair, 28-stud species spacing, three carved gates (two false doors sealed), console type fix, Quests lead row.
- Not done (each is listed in the report): 36 species not rebuilt, MeshPart route needs upload permission, most secondary screens and both phone sizes not opened this pass, detour run, other first-recruit paths on screen, Reduced Motion and skip on screen, footprints and ripples, shadow cost not re-measured after the cut. Done in the second pass: flags-off smoke test, Stream Bend stamp pill (not seen on screen), Settings and Quests layout fixes.
- Owner build `build/owner_r19b_default.rbxl`; rollback is `Round19B = false`. Next session: start with the open list above, T-R19B stays IN_PROGRESS until the owner has played.

## Round 19B partly delivered (2026-12-27, R-ASK-031)
- The package `~/Downloads/Catch-an-Alien-19B.zip` was never on the Mac. Look for it first; when found, extract into `reference/round19b_package`, verify checksums, read START-HERE.md and apply its criteria. Direction 7 (alien 3D standard: Zapfinch, Moop, Otis) has not started and waits for it.
- Owner build: `build/owner_r19b_default.rbxl`. Report: `reviews/2026-12-27_round19b_report.md`, media `reviews/r19b_media/`. Flag `Flags.Round19B` (off in production); island variant `1R19B`.
- Done and seen: staged crash cinematic with the wreck's own ship, lichen stone, day and night lighting, Hidden Glade gate, groves, new wild trees, spawn variety, console panel pieces, Menu and Ship panel.
- Left (T-R19B stays IN_PROGRESS): remaining landmark audit, secondary screens, onboarding, phone sizes, performance against 19A, matched before and after captures, the report's list of ten.
- All OF items filed for this round are IN PROGRESS; no owner-confirmed box is ticked. Do not begin additional worlds.

## Round 19A delivered for owner review (2026-12-26, R-ASK-029 and R-ASK-030)

- **Studio is open on `build/owner_r19a_default.rbxl` in Edit mode, ready for the owner's play. Do not drive Studio until the owner reports back.** `build/owner_r18_default.rbxl` is untouched.
- Report: `docs/production/reviews/2026-12-26_round19a_report.md`. Independent critique: `reviews/r19a_independent_visual_review.md`. Rarity: `reviews/r19a_rarity_review.md`. Media: `reviews/r19a_media/` (matched before/after, play, mobile, ui, terrain). Review ZIP in Downloads: `Catch-an-Alien-Round-19A-Review.zip`.
- Reference package verified (seven checksums) and kept in `reference/round19A/` (git-ignored).
- Everything is behind `Flags.Round19A` (off in production): 560-stud island (`WorldGen1R19`, 23 habitats, loop of 1,974 studs), standing rarity quotas and rotation, map-wide habitat spawning, grounded creatures with contact shadows, console catch panel and discovery card, objective plate with the supplied shuttle, compact briefing, How to Play (Menu and plate), render-cost rules, far sea, plum silhouettes.
- Seen in play (keyboard, fresh save): arrival to hull complete at 1/5, How to Play, a cave catch; phone sizes 667x375 and 568x320 by emulation.
- **Not met or not done** (report sections 9 and 10): 25 to 40 s to outer destinations (13 to 19 s measured; needs about 900 to 1,200 studs); lighting and night look; yellow box plateaus; bare lawns; pockets not seen at eye level; touch by hand, tablet, gamepad; fresh-player questions pending.
- All Round 19A feedback items are AWAITING OWNER in `OWNER_FEEDBACK.md`; no owner-confirmed box is ticked.
- **Do not start Round 19B or redesign other worlds until the owner has judged this build.** Carried forward untouched: T-R19 (menus, Ship panel, reveal in console style), T-R18-NEXT, T-R18-ASSETS (needs upload permission), T-R17-NEXT, T-R17-ALPHA.
- After the Mac's power loss (2026-12-26) the state was recovered intact from the pushed commits; the four late fixes were then seen on screen, and the phone Menu needed a second fix (list clears the drawn thumbstick, words never break), seen at 568x320.
- Second verification pass (2026-12-26): grounding re-measured on the 560 island, pockets seen at eye level (waterfall weak), turnover seen (9 rotated in 20 min), render statistics from five matched cameras in both builds (shadow triangles about double in 19A: next cut). Found and fixed: Uncommons collapsing to Commons at night (`quota.keepTierBelow`, counter `HabitatBiomeRetry`); the night case is not yet re-observed.
- CI: check passes.

## Round 18, 2026-12-25 (R-ASK-028): waiting for the owner's play

- **The owner build `build/owner_r18_default.rbxl` is open in Studio in Edit mode. Do not call any Studio tool until the owner reports back.** Ships comparison: `build/owner_r18_ships.rbxl`.
- Report: `docs/production/reviews/2026-12-25_round18_report.md`. Media: `docs/production/reviews/r18_media/` (before, after, concept, compare). Review ZIP in Downloads: `Catch-an-Alien-Round-18-Review.zip`.
- Everything is behind `Flags.Round18` (off in production; on in every `dev.*` and `qa.*` project): deliberate catch with Leave, trial catch zones (`data/CatchTrial`), first-discovery card, console HUD kit, crash arrival with the loading screen held, crash site set, wrecked shuttle with five repair stages, stations and first payout, behaviour layer, panel copy, warmer Verdant light with weather tints held during the tutorial.
- Seen in play: arrival and skip, 30 s in range with no start, Space only jumps, start, Leave by Q / Backspace / B, lock and resume, success, card, crew moment, 568x320 and 667x375. Performance unchanged (60 fps both ways on the Mac).
- Not seen in play: Auto-assign, Fuse text, station lines, Bob's card, repeat toast, Reduced Motion, miss and fail, overlapping targets, cliff route, a production-configuration start. No physical input device was used.
- Open: `OWNER_FEEDBACK.md` statuses (O06, O15, O20 only triaged); shuttle and tree need meshes (specifications in the report); capture bar and panels still old kit.
- **Do not redesign other worlds or start Round 19 until the owner has judged this sequence.** Plan: `ROUND_19_21_PLAN.md`.
- The four `build/qa_world*.rbxl` places are still Round 17 code; rebuild before any QA publish (owner permission needed).
- CI: check passes, 1,832 headless tests.

## Round 17, 2026-12-24 (R-ASK-026)

- Report: `docs/production/reviews/2026-12-24_round17_report.md`. Media and run logs: `docs/production/reviews/r17_media/`. Economy model: `reviews/2026-12-24_economy_round17.md`. Nothing published, uploaded or changed live.
- **The wall.** Two genuine Studio runs (fresh save, no commands, no passes) with the trial economy paid the Life Pod at 18:09 and 22:16 (Round 16: about 4.7 hours idle). Causes found: crew seats left empty after Thrusters, the old active bonus contaminating Round 16, the 45,000 price, and no hint about night-only crystals. Fixes: new dev flag `EconTrial` (trial prices in `src/shared/data/EconomyTrial.luau`, Crew Combo 30 s, seats fill themselves) and Field HUD goal card changes.
- `EconTrial` is on in every `dev.*.project.json` and the four `qa.world*.project.json`; off in production (`Flags.EconTrial = false`). `ActiveBonus` is off only where `EconTrial` is on.
- World 2 and 3 trial prices are unplayed guesses. Nothing past the World 1 Life Pod has been played.
- Private alpha: `build/qa_world0..3.rbxl` built; isolation audit, checklists (phone, controller, two-player), diagnostics (`[QA]` log lines) and `RELEASE_READINESS.md` written. QA places no longer read production pass ownership (code).
- Checked in staged Studio sessions: production configuration starts clean with all flags off; articulated Otis and Frostfang can be caught; forced articulated failure falls back to the two-part model (`FailArtModels`); Sounds at zero is silent; nearest-alien outline; Sprout Hopper recoloured cream.
- Not done: Icebreaker and the other ship follow-ups; Otis helmet rim (needs an upload) and motion; controller (Studio refuses synthetic gamepads); world arrival in a real flight (needs QA places); climb-penalty arrow unseen in play; all sound listening.
- CI: check passes, 1,782 headless tests.
- Blocked on the owner: QA publish; phone, controller and two-player checklists; sound listening; GitHub workflow step; decisions on the trial economy, combo length, Field HUD, new ships and the empty-station rule (report section 5.1).
- Next session: `BACKLOG.json` T-R17-NEXT, then T-R16-SHIPS.
- Final builds: `build/r17_final_default.rbxl`, `_world2`, `_world3` (dev), `build/r17_final_prod.rbxl` (production configuration; the identical configuration was run as `r17_c_prod`).
- Dev values to revert before any production publish: unchanged from Round 16's list; `EconTrial` needs no revert (flag off without the `DevFlags` folder).

## Round 16, 2026-12-23 (R-ASK-025)

**Second pass, same day.** The first fresh-save play ran with pass perks (the creator account owns every pass in Studio). Dev builds
now set `StudioNoPasses`; the replay without passes reached Thrusters complete at about 11:50 and then needs 44,256 Scrap at +156 a
minute (about 4.7 hours idle, 2.5 to 3.5 while catching). Fixed and seen: Gifts panel at 568x320, notices below the goal plate, the
power-up icon off the action button. Wired: rare encounter, crew assignment and world arrival sounds. Checked: articulated Otis and
Frostfang animation, collisions and glass; automatic two-part fallback added. Report section 16 has the detail. Final builds:
`build/r16_i_default.rbxl` (dev), `build/r16_j_prod.rbxl` (production configuration, built, not run after this pass).

- Report: `docs/production/reviews/2026-12-23_round16_report.md`. Media: `docs/production/reviews/r16_media/`. Not awarded a pass.
- Dev builds turn the Field HUD on through `ReplicatedStorage.DevFlags` (dev project files only). Production defaults unchanged: `Flags.FieldHud = false`, `Flags.ShipArt = false`. Build with `tools/dev_build.sh <tag> [world]`, or `--prod` for the production configuration.
- Done and seen in Studio: first screen (Moop on the plaza, one objective), panel-closing bug fixed for all panels, Ship panel whole rows at three sizes, Catch Rush fixes, first crew glance, Sprout Hopper on the live pad behind `Flags.ShipArt`, launch recap card, both flag configurations.
- Real play, no commands: second ship part complete at about 10.5 minutes; then "need 42,813 Scrap" at +360 a minute. That wall is the main finding.
- Not behind a switch (applies at the next publish): Moop start position, compass lines, panel fix, income source tag, fly-failed message, recap best catch, analytics milestones.
- Blocked on the owner: QA publish; phone; controller; listening to sound; GitHub workflow step (`docs/production/WORKFLOW_CHANGE_PENDING.md`); decisions on Life Pod price, Field HUD for players, new ships, three-catch reward.
- Next session: `BACKLOG.json` T-R16-NEXT, then T-R16-SHIPS follow-ups.
- Dev values to revert before any production publish: unchanged from Round 15's list, plus make sure no `DevFlags` folder is in the published place.

## Round 15, 2026-12-23 (R-ASK-024)

- **The instructions file `~/Downloads/Catch-an-Alien-Round-15.md` was not there** (checked twice). The round ran from the owner's message alone. T-R15-FILE is BLOCKED on it.
- Report: docs/production/reviews/2026-12-23_round15_report.md; media: reviews/r15_media/; ZIP ~/Downloads/Catch-an-Alien-Round-15-Review.zip. Persistent record: docs/vault/02-how-we-work/Round-Playbook.md (read it first next round).
- Played a fresh save with no commands to the second area. Ten first-time faults found; fixes behind `Flags.FieldHud` (still OFF in the tree): tap tick and single miss message, ship row wording, toasts held under panels, named claim card, next ship need with a pointer, Boost chip name, controller and keyboard buttons (reveal, action, close).
- New guard: tools/lint_locals.py (Reveal.luau is at Luau's local limit; one more top-level local stops the client loading). In the local check.sh only: the GitHub workflow edit was refused (login lacks the workflow scope); the owner adds `python3 tools/lint_locals.py` to .github/workflows/check.yml.
- CI: check passes, 1662 headless tests.
- Not done: real controller, held-toast replay check, flag-off look this round, 667x375 and tablet for the new lines, play past module 2 without shortcuts.
- Next (T-R15-NEXT): first-alien staging, key hint on the action button, Ship panel first-open layout, Boost chip clipped at 568x320.

## Round 14, 2026-12-23 (R-ASK-023)

- Report: docs/production/reviews/2026-12-23_round14_report.md; economy: 2026-12-23_economy_round14.md; media: reviews/r14_media/; ZIP ~/Downloads/Catch-an-Alien-Round-14-Review.zip.
- Field UI built behind `Flags.FieldHud` (OFF in the tree); ship prototypes behind `Flags.ShipArt` (OFF). Flag-off look confirmed unchanged in Studio. To test: flip both in `src/shared/data/Flags.luau` and build a dev place.
- Played in Studio from a fresh save to a launch (shortcuts disclosed in the report). 14 faults found; 4 are fixed in code but not re-seen (rush result toast, celebration waiting for the panel, quest count at 568x320, "Ship ready" card).
- CI: check passes, 1648 headless tests.
- Not done: gamepad and focus test, launch recap card, animation transform and collision checks, glow at 40 studs (fails, 27 px), real device and server.
- Dev values to revert before release: CandidateModels.Enabled, ActiveBonus.Enabled, CityAlive.Blackout, Config.OfflineCapSeconds 14400 to 3600, Modules.DevScrapScale[3] 2 to 1.
- Waiting on the owner: FieldHud default; two-part or articulated rig; active bonus variant; ship direction; QA publish and a phone.

## Round 12, 2026-12-23 (R-ASK-021)

- Report: docs/production/reviews/2026-12-23_round12_report.md; economy: 2026-12-23_economy_round12.md; ships: 2026-12-23_ship_proposals.md; ZIP ~/Downloads/Catch-an-Alien-Round-12-Review.zip.
- Models: package verified (58 of 58), copies in reference/ (Git-ignored). Blind: Round 11 Otis 82 and 77 (R10 77, 74); Round 11 Frostfang 81 and 74 ((e) 41, 49). Neither at 95. Adopted by the owner on 2026-12-23 (round 13), and whether to allow a Studio import trial (an upload).
- Dev values (revert each with one number): World 3 Scrap x2 (Modules.DevScrapScale), offline cap 4 h at 50% (Config.OfflineCapSeconds 3600).
- Built and seen in Studio: queue cancel with exact refund; per-world launch statistics (schema 25); world labels hidden in cinematics; fanfare follows the ship.
- Built, weak in Studio: "Light Up Neon Nexus" (sixth World 3 part) completes but the city shows no change (it is lit from arrival). Owner decision.
- Not built: the active-play bonus ("combo", simulated only); ship proposals are Blender renders only.
- Still blocked on the owner: QA experience publish; Studio Clients and Servers.

## Round 11, 2026-12-22 (R-ASK-020)

- Report: docs/production/reviews/2026-12-22_round11_report.md; economy: 2026-12-22_economy_round11.md; ZIP ~/Downloads/Catch-an-Alien-Round-11-Review.zip.
- Models BLOCKED: Catch-an-Alien-Round-11.zip is not in ~/Downloads. Otis R10 is the leading candidate, Frostfang (e) the baseline.
- Applied for dev testing: offline cap 4 h at 50% (revert Config.OfflineCapSeconds to 3600). World 3 costs NOT changed (2.0x recommended with a mid-world goal).
- Built locally: free one-slot construction queue (Ship panel not yet seen in Studio); launch statistics card; repeat-launch skip.
- Launch effects: three real-launch faults fixed (fanfare fired off camera, pale trail, small ship). Final size and glow values need one more Studio capture.
- Still blocked on the owner: QA experience publish; Studio Clients and Servers.

## Round 10, 2026-12-21 (R-ASK-019)

- Report: docs/production/reviews/2026-12-21_round10_report.md; ZIP ~/Downloads/Catch-an-Alien-Round-10-Review.zip.
- Otis: the supplied model is the candidate (blind 80); one fix pass is next. Frostfang: keep (e); a whole-body study is needed.
- Offline: recommended 4 h cap plus World 3 Scrap x2, not applied (owner decision).
- Launch effects reworked and checked on test rigs; real-launch confirmation pending; stats card and lift skip proposed.
- Still blocked on the owner: QA experience publish, and Studio Clients and Servers.

## Round 9, 2026-12-20 (R-ASK-018)

- Report: docs/production/reviews/2026-12-20_round9_report.md; ZIP ~/Downloads/Catch-an-Alien-Round-9-Review.zip.
- Blocked on the owner: publish the QA experience from Studio (docs/production/QA_EXPERIENCE.md), then Studio Clients and Servers for multiplayer.
- Done: QA-build guard; World 3 at 13 species (9 placeholders); Warden-core and camp-slot regressions; the Radar gear make-good; display names; Mags glow; the World 3 ending in Studio; the idle study; the city-comes-alive prototype.
- Models: the silhouette family stalled at about 75 ((e) best); strategy (h), a sculpted head, is in progress; Otis is blocked on a validated method.
- Owner decisions proposed: raise the offline cap; more and smaller Field Notes steps; hide late meta systems until World 2.

## Round 8, 2026-12-20 (R-ASK-017)

- Report: docs/production/reviews/2026-12-20_round8_report.md (10 items, screenshots in reviews/r8_media/). Directive: ROUND_8_DIRECTIVE.md.
- Done, Studio-checked (memory-only profiles): the dev model override (B84); World 3 arrival, Dot intro and real catches of Dot, Mags and Kevin; the Tinker repair event lighting the signs; Circuit Hull from real nodes (Ship 10%); Codex; all 8 RadarMk1Unlock receipt scenarios (B85); Wardrobe 36 of 36.
- Fixed from the walk: Warden pays each world's own Core (B86, World 2 and 3 ships were unfinishable); World 2 and 3 modules show on the ship (B87).
- Models: two blind V5 reviewers put the calibrated hull first (66 and 66, against the 95 target). Next: hull plus a hand-built head on Frostfang, then Otis.
- Left: 9 World 3 roster items; Mastery reconnect in Studio; per-item trail and fanfare look; anything that needs a published test place (save and rejoin, multiplayer, devices, Catch Rush across servers).
- Owner: test place yes or no; 1,500 Scrap make-good or the gear alternative; "Hepha"; Vivi.

## Round 7, 2026-12-20 (R-ASK-016)

- Owner chose Option 1 for World 3 with the roster in `Catch-an-Alien-Round-7.md`; that file is missing from the repo, so the roster is BLOCKED on it.
- Done and Studio-checked: local receipt simulator (all five scenarios), Wardrobe Decal/WindowLight/Pose on the ship body (placement bug found and fixed), lift-off trail and burst, Star 1 page luck, egg and gift size bands, Codex stars at SE size.
- Models (candidates only, nothing adopted or uploaded): blind A/B says the hand rebuilds beat the adopted Radish, Atlas, Wisplet and Frostfang; Otis under the triangle cap with no visible loss. Report: docs/production/reviews/2026-12-20_models_r7_blind.md.
- Owner next: the roster file; whether to adopt the five candidates locally (still no uploads); RadarMk1Unlock grant and make-good content before it is created.

## Round 6, 2026-12-20 (R-ASK-015)
- Built and in CI: purchase fulfilment policy, cross-server reward inbox, World 3 systems (rules, vents, zip lines, respawn, Jet Boost), Ship Wardrobe (schema v23, 36 Scrap-only items), sidefill for 22 aliens.
- Studio-verified today at SE and iPad sizes: Shop, Gifts, Peddler, Wardrobe (unlock, buy, equip, tint). Fixed: blank iPad Shop header, Peddler card text cut at SE, Wardrobe row not appearing until rejoin, Wardrobe swatches invisible.
- Later 2026-12-20: mastery stars and Sets (schema v24), Jet Boost double jump, /gear dev command, World 3 publish entry (skipped while built = false), arcade fixed (west wall), model review 8 (mean 70.2 for the 22; sidefill kept by blind A/B, Bob reverted). Studio-verified in World 3: arcade end to end, SkyZip, kill plane, Jet Boost and cooldown toast, Set rewards.
- Open: World 3 roster (owner answer needed: options 1, 2 or 3); World 3 music track (needs someone who can listen); Codex star UI look; Wardrobe Decal, Pose and WindowLight visuals; 4 REDO models (Radish, Frostfang, Wisplet, Atlas) need part rebuilds; Otis over the triangle cap.
- Owner-only: publishing, model uploads, live products, real-phone checks.

## Now (2026-12-16; Decisions B83)
1. The six features are on in `data/Flags` (Index, detail view, gallery, ship celebration, cube models, animation states). The owner publishes.
2. Flat aliens: seven deepened, checked and uploaded again (`tools/voxel/hand/deepen.json`, `roundcheck.py`).
3. Worlds to 8.5 (R-WORLD-018), not met. Middle scores, worlds 0 to 7, round 16 (piece method, 2026-12-19): 8, 6.5, 7.5, 8, 7.5, 7, 7, 7.5 (captures media/studio/2026-12-16/r120_*). The pieces now pass; reviewers name terrain (flat monotone walls and floors). Round 17 in progress: one terrain worker per world (brief in the session scratchpad, TERRAIN_BRIEF.md); Verdant done by the coordinator (rock retint 767B9A from the board, big moss drapes on the back wall, `hang` now takes `scale`); Eclipse's 20 VoidBlossom trees replaced by void roots and crystals (no conventional foliage there). Round 17 done (terrain for all eight, captures r130_*, newest builds build/r130_world0-6 and r131_world7): scores 7.5, 6.5, 7, 7.5, 7, 7, 6.5, 7. No gain; the measure has plateaued at 6.5 to 8 for nine rounds. Owner accepted about 7.5 for now (2026-12-19); round 18 last pass done: Verdant 7 (was 6.5), Dreamdrift 7.5 (was 6.5); builds build/r140_world1 and r140_world6. All eight worlds now score 7 to 7.5 in blind review. Next is the owner: publish, real-phone frame-rate check (Verdant, Frostbyte first), playthrough, two-player test. Playtest round 4 (2026-12-19, owner asked): four live fake players, a leave audit, a phone pass and my own run; nothing free or doubled, no soft-lock; six fixes committed (cef05226, f1f3f2f7); open list in docs/vault/07-alien-game/Fake-Player-QA.md round 4. Earlier: round 15 scores 7.5, 6.5, 7, 8, 7.5, 7, 7.5, 7.5. Round 15 (2026-12-19) tested the budget idea: Verdant's own caps raised about 30% (world1.json `budgets`) and filled with stone tiers, falls and canopy; Verdant stayed 6.5 with all three reviewers, so the plateau is not the part budget. Emberfall's new foreground lava scored 7.5 (from 8; within noise). Reviewers now name landmark scale (ship, shrine), open lawn and the boards' painted glow. The Verdant trial stays until the owner's real-phone check; deleting the `budgets` key and regenerating undoes it. Newest builds: build/r107_world0, r111_world1, r108_world2, r107_world3, r110_world4, r109_world5, r109_world6 (GiantKey moved since), r109_world7. Owner ask R-ASK-013 (2026-12-18): keep working on everything, minimal owner input. Drafts for the owner: docs/production/IDEAS.md, DEFINITION_OF_DONE.md. Left for the owner: playthrough, real-phone frame rate (Verdant and Frostbyte first), publish.
4. No species sounds will come; the game ships without them.

Last update: 2026-12-15 early morning, coordinator session on the Mac. Branch `claude/alien-system-research`. Target from the owner: everything finished by Sunday 2026-12-20.

## Milestone
V4 Milestone B is built behind flags (state machine, effects, comfort settings, Index, detail view, gallery, ship celebration). Milestone C (the 46 board-accurate models) is the work in hand: one alien (Pebblet) is close, none is reviewed, rigged, imported or approved. Milestones D to F have not started. The V5 contract arrived this evening; its ledger is being set up.

## What exists
- Code behind flags, all `false` in the repo: `AlienIndex`, `ShipCelebration`, `AlienStates`, `AlienDetail`, `CollectionGallery` (`src/shared/data/Flags.luau`). Analysis clean, 1253 tests at commit `992b1222`.
- Model pipeline in `tools/voxel/hand/` (README there is the manual):
  - `hullpaint.py` plus a short recipe per alien: shape from the board's outlines, colour from the board's cells. Best result so far.
  - `measure.py`, `pitch.py`, `score.py`, `gate.py`, `partsheet.py`, `sheet.py`, `render_cli.py`, `assembly.py`.
- Evidence: `media/models-v3/<Alien>/<tag>_sheet.jpg`. Pebblet `H7`, Moop `P2`, Zapfinch `P1`, Bob `r7`.
- Studio: `build/world1_flags1207.rbxl` open in Edit mode through the Studio MCP, today's sources pushed in, flags false.
- Live game: public for playtesting since 2026-11-04 on the older B46 models; nothing from this branch is published.

## In flight
- Nothing is running in the background when this note was written except the two ledger workers (requirements and model manifest), which write only under `docs/production/` and `tools/production/`.
- No Zapfinch or Thunderhog worker process is running. Three Thunderhog files under `media/models-v2/Thunderhog/` have uncommitted changes from an earlier session; they are left untouched.

## Blockers
- `DESKTOP_HANDOFF_MISSING`: the owner's Claude Desktop instructions for the whole-game audit are not in the repo. A Desktop session named "HANDOFF.md continuation" was open on the Mac at the time; it was not read. Ask the owner for an exported summary.
- Species audio: needs real assets with provenance from the owner (about 8 shared sounds and one chirp per family were asked for).
- Phone performance numbers: need a real phone.
- Publish of the earlier fixes: the owner runs `python3 -I tools/publish.py --apply`.

## Reviews in (2026-12-07 evening)
- Pebblet H7, independent Sonnet reviewer, V4 rubric: about 65 of 100, not staged-review-ready. Real points: fine cubes read as noise where the board has chunky blocks; eye is a flat disc that reads as a slab from the side; cheeks, tongue and moss drips too slight; stack stones not distinct. Measured, not real: "squat" (front outline width at seven heights matches the board within 0.03 of height; the impression comes from the hero camera and dark lower body). Response in progress: two-scale colouring (`TWO_SCALE`, `LINE_EVERY = 2`), tag H8.
- Index, favourites and ship-celebration remotes: sound. Secret row replicated to clients: T-SEC-001.

## Model route (2026-12-08, evening)
- Route: `tools/voxel/hand/hullpaint.py` with one recipe an alien; guide `tools/voxel/hand/RECIPE_GUIDE.md`; one step `tools/voxel/hand/iterate.sh <Alien> <tag>`; whole roster `batch.py`; game file `export.py` (colour in a 256 atlas, one mesh a moving part on its pivot).
- All 46 have a first pass (tag A2); picture of the roster: `media/models-v3/overview_A2.jpg`. Round one-body aliens come out recognisable; aliens made of parts come out as slabs until their recipe gives each part a volume.
- Hand recipes so far: Pebblet (7 parts, 4,102 triangles, eye disc is the FacePlate), Moop, Zapfinch (still poor from the front), Twiglet (parts as volumes, 972 triangles).
- In Studio: Pebblet and Moop were built as EditableMesh from the export and looked right; nothing saved, nothing uploaded.
- Wave 1 of Sonnet recipe workers (one alien each, eight runs at most): Sparkfox, Fenripup, Lanternewt, Reindazzle, Panpipe, Skaddle. Their recipes are in `tools/voxel/hand/<alien>/recipe.py`; coordinator reviews each before the next wave.
- Wave 1 result after two or three rounds each (coordinator's eye, no independent review): good Reindazzle; fair Skaddle (64 rows), Lanternewt (tail stands like a neck); poor Sparkfox, Fenripup, Panpipe (third round at 68 rows). Hand recipes added: Kettlepuff, Buzzlebee, Flapsicle, Capybubble (all read well). Wave 2 workers: Frostfang, Shimmerlynx, Snailbyte.
- Generator since wave 1: `"inflate"` (pillowed volumes), `FILL`, `CRUMBS` (loose pieces under 8 cubes dropped), `batch.py --finish` (rebuild, export, preview, `media/models-v3/overview_export.jpg`).
- Open limit: a volume has one width for all its rows; workers asked twice for a width that changes along a part (leaning ears, tapering bodies, curled tails in depth). Not built.
- 2026-12-08 late: all 46 have a recipe pass and an export; `media/models-v3/overview_export.jpg` shows each board beside its game file. Coordinator's grading: 21 close, 16 recognisable but simplified, 9 not yet the board's creature (Fenripup, Gaiabloom, Gloomoth, Levi, Sora, Sparkfox, Thunderhog, Yuki, Zapfinch); list in the vault log of that day. Generator options added that day: inflate, span_to, FILL, CRUMBS, RINGS, painted parts (paint, keep, mix), STAMP, CALM.
- Independent review 1 (`docs/production/reviews/2026-12-08_models_independent.md`): 8 pass, 18 fix, 20 redo, 42 of them scored from the overview only. After it: `FINE = 4` (board pixels per cube face in the export texture, no extra triangles) switched on in all 46 and everything rebuilt; six painted aliens run with `PAINT = False`. Review 2 (every model opened at full size) writes `docs/production/reviews/2026-12-08_models_independent_2.md`.
- Fix round 3 (2026-12-08/09): every FIX and REDO alien from review 2 had a worker pass from its review line. New generator parts: SPIKES (square, step, colour_to), mix on fine texture, keep with mix, NO_GREEN (Sora), palette 160 everywhere. Method lessons in `tools/voxel/hand/RECIPE_GUIDE.md`: plates not bars for fans; colour is free, shape is not. All 46 at or under 4,000 triangles after this round (verify in the rebuild). Review 3 to follow: `docs/production/reviews/2026-12-09_models_independent_3.md`.
- Review 3 and blind A/B (2026-12-09): review 3 gives 5 pass, 36 fix, 5 redo, mean 69.3, but absolute scores have about 7 points of reviewer noise (identical models scored 6 to 7 lower). Blind before/after against the reference: new closer 25, old closer 10, same 11; seven reverted to pre-round recipes (alternates in `tools/voxel/hand/_round3_alternates/`). All 46 under 4,000 triangles (Pebblet trimmed to 3,480). Sora texture has 0 green texels.
- Honest position: most models are recognisable and in the 60 to 79 band, not yet "as faithful as technically possible". Remaining faults: texture noise from the generated side views, thin parts, spike clusters. Next gains: merge best parts for Yuki, Thunderhog, Frostfang; cleaner side views; PARTS for rigs.
- 2026-12-09 later: Yuki, Thunderhog, Frostfang merged from best parts. Geometry check `tools/voxel/hand/geomcheck.py` passes on all 46. Rig split done on 44 of 46 (161 moving parts; Kevin and Levi none; staging rows `media/models-v3/rig_rows.json`, table `docs/production/reviews/rig_parts_table.md`). Release and rollback plan drafted: `docs/production/RELEASE_PLAN.md` (13 open questions for the owner; schema 20 has no down-migration).
- Next: posed check of the parts; FacePlate and blink for the 45 without one; landmark error in score.py; cleaner side views for the noisy models.
- 2026-12-09 end of block: backlog T-MODEL-003, -007, -008, T-LAUNCH-002, T-BOARD-003 are in REVIEW; T-MODEL-005 VERIFIED. No agents or background jobs running (the localhost payload server for the Studio test was stopped; restart with `python3 -m http.server 8791 --bind 127.0.0.1` in the scratchpad `serve` folder, or rebuild the payloads with export.py).
- Blocked on the owner: open a place in Studio (in-engine check of FINE textures and parts); AQ-2 triangle cap (Levi, Kenshi and Kevin lose parts at 4,000); new side views for the noisy models (may need paid generation); the 13 questions in RELEASE_PLAN.md; uploads (ids stay 0).
- 2026-12-09 hand repaint round: ten weak aliens repainted by hand, blind A/B kept 2 (Fenripup, Nobody) and restored 8. Lesson: flat repaint loses to the board's texture; a filter does nothing. Recipe rounds of this kind have stopped paying. Studio still has no place open (checked again). FacePlate and blink for 45 aliens deferred until a model can be seen in-engine (a squashed eye block shows the body's cut face behind it; needs a look before 45 recipes change).
- 2026-12-09 night: six blind A/B rounds run. Rejected outright: median filter, flat repaint (2 of 10 kept), flat-patch texture (0 of 46), hero texture. Kept: shape fixes on Sol, Glimmo, Kevin; added parts on Shimmerlynx, Atlas, Capybubble, Snailbyte, Snowbun, Sora. Working rule (in RECIPE_GUIDE): add missing shapes, never replace or repaint what the board gave; decide every change by blind A/B on the whole set touched. Next add-only candidates from review 3: Kenshi (face, wing veins), Toastoad (shell flowers, legs), Twiglet (longer body), Thunderhog (tusks, eyes), Levi (feather mane; needs the higher cap), Gloomoth (fluffy chest).
- 2026-12-09 late: after a net blind check against review 3 and a three-judge vote, Capybubble, Emberchin, Fenripup, Radish, Yuki are back on their review-3 recipes. Tonight's surviving improvements: Sol, Glimmo, Kevin (shape), Shimmerlynx, Atlas, Snailbyte, Snowbun, Sora, Flufflet, Kenshi, Thunderhog, Toastoad (added parts), Nobody (light calming). Rule: three blind judges, majority, unless a single judge says clear or large. No moving parts on Kevin, Levi, Yuki (cap or shape): AQ-2 would fix Levi and Yuki.
- 2026-12-09 third add-only batch (three judges, majority): kept Kettlepuff (cream spout), Opal (continuous gold ring), Spookum (gold hat band), all 3 of 3; restored Lanternewt, Shellberg (3 of 3 against), Zapfinch, Moop, Twiglet (no visible gain). Rejected recipes in `tools/voxel/hand/_round7_alternates/`.
- 2026-12-09 fourth add-only batch: kept Panpipe (thick horns, 3 of 3); restored Chipmole, Nebulyn, Reindazzle (0 of 3), Otis (1 of 3); Rocklobber needed nothing. Preview camera fixed: it cut off 13 wide models at the frame edge (review 3's 'clipped claw' was this); `preview_glb.py` now zooms out to fit, all previews uncropped.
- 2026-12-09 uncropped re-check: Yuki (bells version, parts back), Shellberg (shards), Nebulyn (ring round the body) now in after three-judge votes on full-frame renders; Chipmole, Otis, Gloomoth additions stay rejected. No moving parts only on Kevin, Levi. Open: re-cut Nebulyn ring parts.
- 2026-12-09 review 4 (uncropped): 7 PASS / 30 FIX / 9 REDO, mean 68.7, flat against review 3; faults are now mostly wrong shape and surface noise. Shape-fix batch 2 (three judges): kept Shimmerlynx (chunky mane crystals, 3 of 3), Emberchin (side spikes, 2 of 3), Frostfang (tall ice crystals, 2 of 3); restored Atlas, Gaiabloom, Opal (1 of 3 each; Opal's version also lost its tentacle parts at the cap).
- 2026-12-09 shape/add batch 3 (three judges): kept Spookum (green stem, 3 of 3), Rocklobber (legs, 2 of 3); restored Thunderhog (0 of 3), Snowbun, Sol, Sparkfox, Zapfinch (judged the same, so the extra triangles were not worth it).
- 2026-12-09 face batch 1 (three judges): kept Twiglet, Buzzlebee (3 of 3), Chipmole (2 of 3). Cause found: side views paint eye cells onto the head's flanks as streaks; FILL with a colour test removes them. Flufflet, Lanternewt, Skaddle faces already matched the board, unchanged.
- 2026-12-09 face batch 2 (three judges): kept Kenshi (mask and both eyes), Pengoo, Toastoad (eye streaks cleared), all 3 of 3; restored Bob (0 of 3), Snailbyte (1 of 3), Sora, Thunderhog (same); Capybubble needed nothing. Face fixes standing: 6 of 14 aliens checked.
- 2026-12-09 face batch 3 and retry: kept Flapsicle (3 of 3) and Puffpuff (narrow fill, 2 of 3); Drippo rejected twice (0 of 3 both times), Nebulyn and Glimmo eye faults are geometry, left. Face fixes standing: Twiglet, Chipmole, Buzzlebee, Kenshi, Pengoo, Toastoad, Flapsicle, Puffpuff. All 46 faces have now been looked at once (11 complex ones too small to tell).
- 2026-12-09 T-AUDIO-002 to REVIEW: audit found Music, Sounds (effects) and Ambience already saved separately; UI cues could stack, now limited per cue by `Sounds.Limits` in `Builder.playSound` (analyze clean, not yet heard in Studio). Owner decision: a separate Alerts volume (new saved key, schema migration).
- 2026-12-09 parts batch 5 (three judges, three angles): kept Capybubble (round orange fruit, 3 of 3), Gloomoth (antennae and hanging crystals, 2 of 3), Pebblet (flank spiral, 2 of 3, slight); restored Fenripup (ruff read as wing blobs, 0 of 3). Kevin's thicker ring does not fit the cap (needs about 1,100 to 1,700 more triangles): a fourth AQ-2 case with Levi, Yuki, Radish.
- 2026-12-09 parts batch 6 (three judges, three angles): all five kept. Atlas shoulder boulders (3 of 3), Gaiabloom halo (3 of 3), Otis helmet glass (3 of 3), Sol beak and eyes (2 of 3), Sora round pearl (2 of 3). All votes slight; Atlas and Otis judges named differences other than the edited part, so treat those two as weak.
- 2026-12-09 parts batch 7 (three judges): kept Nobody (three gold and magenta gems, 3 of 3, two clear). Restored Kenshi (tassels oversized, 1 of 3), Rocklobber (legs read as stray wedges, 0 of 3), Shimmerlynx (repainted rune read as lost, 0 of 3), Sol tail feathers (no visible gain, 0 of 3). Sol keeps the batch-6 beak and eyes.
- 2026-12-09 independent review 5 (`docs/production/reviews/2026-12-09_models_independent_5.md`, three-angle sheets): 8 PASS, 29 FIX, 9 REDO, mean 69.1 (review 4: 68.7, review 3: 69.3). The score has not moved across three reviews although about 35 blind-voted changes were kept: added parts and face fixes do not lift the total. The nine REDO (Fenripup, Sol, Gaiabloom, Levi, Sora, Yuki, Frostfang, Atlas, Radish) all carry the same verdict, rebuild the body shape; that is the limit of the hull-and-paint route, not something more parts will fix.
- 2026-12-09 whole-body rebuild pilot: Fenripup kept (legs under the body, tapered torso, narrower head; 3 of 3, all slight; 2,540 triangles). Levi restored: the recipe cannot change a part's outline, only its depth, so a boxy head stays boxy. Finding: the nine REDO aliens need new side and front figures redrawn from the hero, or hand-modelled heads; recipe work is exhausted for them (noted in `tools/voxel/hand/RECIPE_GUIDE.md`).
- 2026-12-09 outline-fill round (new `tools/voxel/hand/silcheck.py` measures how much of the board's front and side outline a model fills): six aliens filled to 83 to 97 percent; blind vote kept only Panpipe (curled horns, 3 of 3) and Fenripup (mane and chest width, 2 of 3). Gaiabloom, Nebulyn (both 0 of 3, clear), Sol and Sora (0 of 3) restored: filling the outline with slabs made boxy bulks and lost thin detail. The fill number is a diagnostic, not a target; a higher number did not predict the vote.
- 2026-12-09 missing-part-from-the-map batch (Otis, Skaddle, Snailbyte, Frostfang, Wisplet): no model changed. Four had no discrete missing part; Skaddle's swept-back wings lost 0 of 3. The recipe route has no further cheap gains: every remaining unfilled region is body edge, shadow or fringe. Model fidelity now waits on the owner's choice in AQ-7 (and AQ-2 for the four at the cap).
- 2026-12-09 T-RIG-001 part done offline: `rig_rows.json` now carries FX_Root, FX_Capture and FX_Work positions per alien, computed from the built model (feet, centre of mass, front surface at 40 percent height). Creating the Attachments on import needs Studio.
- 2026-12-09 import staging: `media/models-v3/Rigs.staged.luau` is the whole Rigs data module for the 46 new models in the game's format (163 parts, old root clips and flourishes kept, flourish moves for parts that no longer exist dropped, no face plates), type-checked standalone against the rig types. `rig_rows.json` adds effect sockets and target heights. Nothing under `src` changed.
- 2026-12-09 hand-rebuild pilot (review 5's best single fix, three aliens): kept Atlas (wider head, heavy dark brow over wide glowing eyes, 3 of 3 slight); restored Sparkfox ears (1 of 3) and Thunderhog mane and tusks (0 of 3: the cyan plates read as a flat slab the reference lacks). Staging: heights proposed by tier for the twelve aliens with no rig row.
- 2026-12-09 faces at the reference's size (five aliens, three blind judges): kept Sparkfox (big cyan eyes on a flush plate, 3 of 3, two 'large') and Fenripup (amber eyes under a dark brow, 2 of 3); restored Kevin's iris repaint (1 new, 1 same, 1 old), Skaddle's goggle relief change (1 of 3) and Thunderhog's 2x2 eyes (1 new, 2 same: too small to notice). Rig-default clips (trot, staggered tentacles, split rings bob together) are in rigrows.py and the staged Rigs module.
- 2026-12-09 faces at size, second round: kept Yuki (larger outlined red-and-gold eyes, 3 of 3 slight, 3,990 triangles); restored Panpipe (0 of 3: one-tone black squares on a flat plate, brow lost); Frostfang, Gaiabloom, Nebulyn measured and left unchanged (eyes already at the reference's size; Nebulyn's yellow patch is a depth step, not paint).
- 2026-12-09 eyes, scouted round (31 aliens measured, `reviews/2026-12-09_eye_scout.json`; six rebuilt): kept Kenshi (yellow eyes in a black mask, 3 of 3), Otis (pupils and shine, 3 of 3), Levi (ringed cyan eyes on both sides, 3 of 3 slight, 3,992 triangles), Nobody (brighter U eyes, 2 of 3; one judge called them sticker-like); restored Wisplet (0 of 3: lost the droopy sad look) and Radish (2 saw no difference). Eye work is now done for the roster: eight kept of sixteen tried.
- 2026-12-09 independent review 6 (`reviews/2026-12-09_models_independent_6.md`): 7 PASS, 30 FIX, 9 REDO, mean 67.9 (review 5: 69.1; 4: 68.7; 3: 69.3). Mean face 13.4 against 13.6; on the eight aliens whose eyes were rebuilt and kept by blind vote, face 11.2 to 11.4. The eye work wins side-by-side votes but does not move an absolute score: the fourth flat review. REDO now: Fenripup, Frostfang, Gaiabloom, Levi, Otis, Sol, Sora, Thunderhog, Yuki. The recipe route is exhausted for scoring purposes; AQ-7 (route for the weakest) is the open decision.
- 2026-12-09 whole-game audit, offline part (V5 s5): lints, 1,253 headless tests and strict analysis pass. Read-only security audit of about 65 client-request handlers (`reviews/2026-12-09_remote_security_audit.md`): 0 high, 2 medium, 3 low. Fixed one low (release list table walk); capture timing trust queued as AQ-14 (keep); AFK and Wave findings accepted with reasons. T-BOARD-002 queued as AQ-13.
- 2026-12-09 save layer audit (`reviews/2026-12-09_save_layer_audit.md`): 0 high, 3 medium, 7 low. The three medium are fixed in `PlayerData.luau` and `Economy.luau` (offline income could be wiped by a save during load; a live server without a DataStore answered purchases from memory; a same-server rejoin could load before the leave save landed). Analysis clean, 1,253 tests pass; NOT yet exercised in Studio. Lows tracked as T-SAVE-001.
- 2026-12-09 save hardening continued (findings 4, 8, 10 fixed; `src/shared/Finite.luau` with tests) and client performance audit (`reviews/2026-12-09_client_perf_audit.md`): 1 high, 2 medium, 5 low, no unbounded leak. High fixed (water textures cached, `WorldFx.luau`); the rest is T-PERF-002, waiting on Studio for measurements. All of today's code fixes pass analysis and 1,257 headless tests and are NOT yet exercised in Studio.
- 2026-12-09 late: save finding 5 half done (no write over a newer schema), finding 6 accepted; ribbon beams cached; T-QA-013 code done (detail plinth tinted by tier, REVIEW); vault lint tidy; progression and balance simulations re-run with no new finding. Every READY task left needs Studio (T-QA-*, T-BOARD-001, T-WORLD-001/002) and every other open task needs an owner answer (APPROVAL_QUEUE AQ-2, AQ-7 to AQ-14). First thing when a place is open in Studio: verify today's save fixes with Config.UseDataStoreInStudio, then T-MODEL-004 import proof.
- 2026-12-09 motion preview (offline rig check): `tools/voxel/hand/motion_preview.py` poses each exported model by its staged idle clips with RigMath's formulas; sheets for 44 aliens in `media/models-v3/_motion/`. Two reviewers: 39 clean, 5 faults (Radish halo, Flufflet ears, Kettlepuff handle, Snowbun ear, Pebblet static), all corrected in `rigrows.py` and re-rendered; `Rigs.staged.luau` regenerated. Flourish moves and root clips are not previewed.
- 2026-12-09 flourish preview: 18 aliens have a staged celebration flourish; 13 clean, 5 faults, all corrected. Cause for four: the part's pivot was its bounding-box centre, so a 30 to 35 degree flare swung the wing, arm or claw off the body; `export.py` has a new pivot mode `inner` (the edge nearest the body's centre line), set for Skaddle, Gloomoth, Spookum, Rocklobber. Other aliens' sideways parts still use centre pivots: fine for their small idle clips, to revisit if they get flourishes.
- 2026-12-09 flourishes proposed for the eleven Rare-and-up aliens that had none (Atlas, Bob, Kenshi, Kevin, Levi, Nobody, Opal, Otis, Sol, Sora, Yuki; `NEW_FLOURISH` in `rigluau.py`): 29 of 46 staged rows now have one. Bob's is a tiny hop on purpose. Sheets rendered and checked by the coordinator only; the staged module type-checks against the game's real types (strict, outside `src`). Flapsicle wings moved to the `inner` pivot.
- 2026-12-09 rig defaults: legs shift weight slowly (3 degrees, 2.6 s) and no longer trot in place; all 44 idle sheets re-rendered with the final staged clips (`media/models-v3/_motion/`), parts stay attached. Aliens whose only parts are legs (Kenshi, Thunderhog and others) now idle mostly through their whole-body `root` clip, which the offline preview does not draw: judge in Play.
- 2026-12-09 Studio state for the next session: a RobloxStudio process started 2026-12-08 20:44 with `build/world1_flags1207.rbxl` is still running, but the MCP answers "Place is not open" to every call, so it is probably sitting on a dialog. Not touched (never force-quit; no second launch; no screen capture while the owner may be at the Mac). Also done late: TESTING.md commands corrected (`/night`, `/day`), Aliens screen rebuild coalesced.
- 2026-12-09 (later) Studio is open again: the running process had no place and no window, so the branch head was built to `build/world1_1209.rbxl` and handed to it with `open` (still one process). One Play session: server and client started, 107 models loaded, profile loaded memory-only, `/dupes` granted, income paid, AFK rest and wake worked, Stop released the player; no script error from the game in Output or the log. That covers boot and the release path of today's save changes only. NOT covered: a real DataStore (the local file is unpublished, so DataStore is unavailable whatever the flag says; needs a published test place, owner's step), and anything visual: Studio's window is not being drawn (screen_capture, mouse input and RenderStepped all hang), so the Aliens screen change, the plinth tint and the water drift are still unseen. Pre-existing notes from that session: a boot warning `Infinite yield possible on Remotes:WaitForChild("SoundHorn")` (the client asks before Quests starts, about 10 s of model loading; it resolves), and `rbxassetid://203785492` fails with "Asset type does not match requested type".
- 2026-12-09 second independent motion review: 4 faults, all from voxels labelled for the wrong mesh; `export.py` `adopt_islands` fixes it for every alien (46 re-exported, 46 pass geomcheck). Corrected sheets seen by the coordinator only. Open notes: Opal's and Sora's flourish barely visible, Sol's wing flare wide, Skaddle's wings to judge in Play.
- 2026-12-09 Studio by script while the screen is locked (method in the log: dev commands and remote calls from the Client datamodel, results read from Output): alien list deltas, 30 dev commands, D4 launch and flight refusals and D6 season claims all behave as designed, no script error. The same method can run the server half of other TESTING sections.
- 2026-12-09 exploit testing in Studio (three runs, `docs/production/reviews/2026-12-09_remote_fuzz.md`): about 4,900 malformed and mixed calls against all 132 remotes and 12 duplication attempts; no server error, nothing paid twice. Open: two-player cases, receipt replay, the save boundary (real data store).
- 2026-12-09 server-side QA by script, state: seven runs in `docs/production/reviews/2026-12-09_remote_fuzz.md`. Driven with valid state and passing: capture bar, pickups, module payment, Peddler, release, fuse, spins, Welcome Week, season, playtime, mail, daily and weekly quests, codes, lures, Storage Bay and cap, settings, heater, outposts, home build, habitats; Worlds 1 and 2 and the home place boot clean. Nothing paid twice in any 10-at-once attempt. Known and with the owner: AQ-14 (a computed tap scores Perfect 82 of 82; detector fires only on a clean block of 40). Noted: distance checks trust the client-moved character. Worlds 3 to 7 also boot clean (placeholders). Not covered: two-player cases (waves, visits, Warden reservation), receipts, real saves, every on-screen half. Studio is in Edit on `build/world1_1209.rbxl`, WorldId 1.
- 2026-12-09 AQ-15 added: the real-save test is possible from the open local file but only against the live store, so it waits for the owner's yes or a test universe. Independent review of the late code changes: one medium finding in the exporter, fixed (`docs/production/reviews/2026-12-09_late_code_review.md`).
- 2026-12-09 save layer: the lock and newer-version decisions now live in `src/server/SaveGate.luau` (pure) with `tests/SaveGate.spec.luau`; `PlayerData` calls it from both transforms. Headless 1264 pass, analysis clean, World 1 boots clean in Studio with the change patched into the open place. Offline pay's formula was already under `tests/Economy.spec.luau`.
- 2026-12-09 late: music state lines (51a) match by script; T-BOARD-001 and T-WORLD-001 probed (data reaches the client; looks still to be judged by eye); T-WORLD-002 moved to REVIEW (built 2026-12-03); 3D one-shot sounds limited (`data/Sounds` Limits.Positional); new specs SaveGate, Layouts, Odds (headless 1268 pass, analysis clean). Open place in Studio lacks the last `src` edits (offline pay call, positional limit); rebuild before the next Play that needs them.
- 2026-12-09 night: ledger audit corrected nine stale rows (AQ-9/R-GAME-005 card already built; eight REQUIREMENTS rows with code evidence). New and verified by script in Play: `UiOpened` screen-open analytics (server caps and the client path), the 3D sound limit (counted). New and proved by spec: first-ship rule (`Economy.isFirstShip`), SaveGate, Layouts, Odds; headless 1269 pass. Negative results logged: review 6's surface faults are paint, not geometry; an exporter despeckle pass made no visible difference and was removed. Method for driving client modules without a screen is in the vault note Studio-By-Script. The open Studio place lacks only the offline-pay edit.
- 2026-12-09 core loop and onboarding by the real path (thirteenth run of the remote test record): fresh profile, catch, auto-seat, gather, pay, build Hull Frame, all seven tutorial steps out of order, funnel T1 to Done once each, FirstCatchSeconds and FirstModuleSeconds sent. No error. V5 section 5 'broken core loops' and 'onboarding': server side passes; on-screen side unseen.
- AQ-2 recommendation (owner's call): 4,000 for ordinary aliens, about 6,000 for Legendaries.
- Known open: pose and proportions of long-bodied and four-legged Legendaries; five models over 4,000 triangles (Panpipe 5,100, Snailbyte 4,834, Opal 4,278, Zapfinch 4,116, Pebblet 4,102); twenty models use a 1024 texture (memory check wanted); `tools/studio/build_export_test.luau` multiplies the atlas by 4 and must not do that for 512 and 1024 atlases.
- 2026-12-09 (night) Studio closed itself with a normal exit mid-Play; reopened by the overnight procedure on `build/world1_1209b.rbxl` (one process). Later `src` edits are patched into the open place by script; a fresh build is `build/world1_1209c.rbxl` (not opened).
- 2026-12-09 (night) Mobile performance, shadow casters: ground-cover props (`shadow = false` in `data/Props`: FlowerPatch, LilyPad; a look change to confirm by eye) and fully enclosed ground parts (no visible change) cast nothing; about 2,300 fewer casters in World 1, 895 fewer ground casters in World 2. Counts in the vault's Performance note.
- 2026-12-09 (night) Export: a rule sending small loose pieces near a moving part along with it was added and removed the same night (on Wisplet it took lantern-frame pieces for part of the wisp; found by the independent motion review). Wisplet's part boxes were tightened instead; 46 pass geomcheck.
- 2026-12-09 (night) Field Notes chains of Worlds 1 and 2 pass end to end by the real path on fresh profiles, every refusal included (remote fuzz review, sections 14 and 15).
- 2026-12-09 (night) Moving parts: 162 on 45 of 46. Kevin's orbit ring, and Nebulyn's and Nobody's rings as whole parts, come from a new selector in `hullpaint.py` (`"thin"`: the thin structure standing off the bulk; tests in `tools/tests/test_thin_mask.py`). Levi is the one model with none: every tail or crest cut measured lands over the 4,000-triangle check (AQ-2). `adopt_islands` has a test now.
- 2026-12-09 (night) Companion ground rays are cached while the owner stands still (load-checked only; no frame is drawn while the Mac's screen is locked).
- 2026-12-09 (night) Found: the Studio account owns all six live passes, so earlier "fresh profile" runs were a pass owner's. New QA switch `Flags.StudioNoPasses` (false in the repo, Studio only) starts a session with none. As a non-paying player the first session (catch, plates, Hull Frame, funnel T1 to T5) and the storage cap of 60 by real catches both pass; a five-minute server soak is flat (remote fuzz review, sections 16 to 18).
- 2026-12-09 (night) Aliens screen: a refresh used to rebuild every card (about 135 ms and 7,000 instances at 160 aliens). Now nothing changed is 9 to 15 ms, one alien added 31 ms, one released 20 ms; card count and order checked in Play, the look by eye still owed. Every other screen clocked (Shop 65 ms first open is the next heaviest). Non-owner gear purchases and a full storage from the server's side pass (remote fuzz sections 20 and 21: profile 34 KB at 160 aliens, server at 60 a second).
- 2026-12-09 (night) Model streaks: `FLANK` recipe option (corner cubes where the side figure disagrees take the front figure) kept on Bob by blind vote (4 of 4), rejected on Buzzlebee, not a default; most reported streaks are cube steps lining up on curved surfaces, not colour (RECIPE_GUIDE). All five feature flags on at once boot and open cleanly; celebration receipts fuzzed (remote fuzz sections 22 and 23).
- 2026-12-09 (night) `FLANK` swept over the other 41 aliens and the eight largest changes voted blind: Chipmole kept (3 new, 1 same, 0 old, both row orders), the other seven not; the option is on Bob and Chipmole only. T-QA-008's scriptable half passes (assembly effect leaves nothing behind; Shop about-lines follow price and pass ownership; the Spins tiles are offSale in data/Shop).
- 2026-12-09 (night) T-MODEL-004 moved to REVIEW: all 46 split exports build in Studio with no upload (one MeshPart per part, pivots on the rig pivots, FX sockets as Attachments); triangles, sizes, parts and pivots equal the export's stats on every one. Owed: the look at runtime scale and the real upload path (owner's go-ahead).
- 2026-12-09 (late night): CI is green again after sitting red since 2026-12-07 (a data-lint rule for data/AlienStates, then a test importing Pillow); `./tools/check.sh` now runs every CI step locally. A trial swap of the staged rig rows into data/Rigs is written up in `reviews/2026-12-09_rig_import_readiness.md` (new row T-RIG-002: 71 effect layer ends on 16 aliens name old parts, no face rows, Mossbop or Moop). By script: D6's refused-alien path and the storage hard cap pass. Measured: under the screen lock the client's render step does not run at all, which is why every remaining client check waits for an unlocked Mac.

## 2026-12-14
- Owner answered AQ-7, AQ-16, AQ-2, AQ-15 (Decisions B78 to B81): the nine weak models are accepted; all 46 may be uploaded privately; cap 4,000 with 5,500 for Kevin, Levi, Yuki, Radish; one real-save test on the owner's live profile.
- All 46 cube models are uploaded as private Model assets (`media/models-v3/asset_ids.json`, tool `tools/voxel/hand/upload_cubes.py`). Flapsicle checked in Studio from its asset id: parts, size, texture, facing as exported.
- Kevin (ring twice as thick, 5,344 triangles) and Levi (tail a moving part, 4,054) rebuilt under the 5,500 cap, coordinator's look only. Yuki and Radish unchanged: no recorded fuller version exists. 163 moving parts on 46 of 46.
- Cube models are in the game behind `Flags.CubeModels` (false): `data/CubeAssets` (ids and per-species scale), `data/RigsCube` (staged rows), `Shared/RigSource`, loader change in `Services/Models`; generator `tools/voxel/hand/cubedata.py`. `./tools/check.sh` passes. NOT yet seen in Play.
- Studio draws frames again; a QA worker is running the on-screen checks owed since 2026-12-09.

- Later the same day: new models seen in play on ten species with `Flags.CubeModels` on (facing, size, parts, pictures in the Index and Aliens screens all right; evidence `media/studio/2026-12-14/cube_*.jpg`). QA at iPhone SE and most of iPad done, five layout fixes committed. Real-save test passed on five of six cases and the owner's profile was restored (log). Live profiles are on schema 18.

## Open after 2026-12-14 (night block done)
- Built tonight, `./tools/check.sh` passing: species effects placed on the cube models by measurement (`data/EffectsCube`, T-RIG-002 in REVIEW; 24 attachments checked in Play, the look judged on one species only).
- Text, seen in Play at iPhone SE and iPad sizes: the compass line clears the ship bar; panel header titles and pills and the section strip labels draw at their real size (they drew at 14 px or less on every screen); text ceilings grow with the screen above 540 px tall, up to 1.5 times (`Theme.TextScale`), so an iPad's text fills its boxes. This last one changes the look of every screen on tablets and tall desktop windows; phones and the default Studio window are unchanged. `Largest = 1` in `Theme.TextScale` switches it off.
- Round 4 QA: old and new models both hold 60 frames a second in Studio with 30 aliens at phone size; the new ones are 89,631 triangles against 52,197. Alien states steps 2 and 3 pass; AlienStates costs nothing measurable.
- Blink on the cube models (T-RIG-006 in REVIEW): lids for 30 of 35 species from measured eye boxes (`data/BlinkCube`). All looked at on 2026-12-15 (round 8), colours and sizes corrected in the tool, six seen shut in Play with a far camera. No lids on purpose: Radish, Thunderhog, Zapfinch, Drippo, Wisplet. Measured at iPhone SE at real speed: 0.18 s, lids 4 to 10 px tall at 20 studs.
- Round 6 QA (iPad and 1920x1080, every panel but Friends): HUD, Shop, Gifts, Mail, Ranks, Playtime clean; three rows T-QA-020 to 022. Fixed and seen 2026-12-15: the Settings footnote at 1080p, the Codex stamps on iPad, the Ship crew label. Open: the event chip's Rush score is cut on iPad (needs a wording or layout choice).
- Still open, small: the Index flavour line at iPhone SE is one truncated line; effects on 17 of 18 species not judged by eye.
- Not run: T-QA-016 steps 1 and 4 to 7; the look of the state puffs; Flashes and Shake by eye; the newer-schema refusal against the real store.
- Not possible here: a real phone (T-PERF-001 needs one), two real players, species sounds, the publish.
- Studio: one process, Edit, `build/world1_1215l.rbxl` (the branch head), flags false, device emulator off.

## Next ready tasks
1. 2026-12-15 (night): the clear calls are settled (Decisions B82). Coordinator's next task: **T-WORLD-006**, Verdant against its board; needs Studio open, as does a look at the stilled bobs (AQ-17). Still the owner's: the publish, with the Starter Pack text on the dashboard (the live pack sells spins until then); AQ-18 (flags); AQ-1, AQ-3, AQ-4; the release questions in `RELEASE_PLAN.md`.
2. Owner's eye, small: is a 4 to 10 px blink on a phone enough (T-RIG-006); "3 / 7" as the Rush score on the event chip (T-QA-022); hide or keep the cut flavour line on a phone's Index (T-QA-012); the Legendary push-in ends 9.7 studs out, the step says "a few" (T-QA-004).
3. By hand in Studio (a script cannot do them): the state puffs and the catch squash by eye (T-QA-017, T-QA-016 step 6), drag to turn with a finger on a phone (T-QA-012; the mouse passes), a Perfect catch with Flashes on and off (T-QA-014), the catch music lines and the Legendary rumble (T-QA-005), a catch at the storage cap (T-QA-003), a catch cancelling a cinematic (T-QA-004 step 5).
4. A script has nothing left to do tonight: `/celebrate` with four seated workers passes (all four cheer, the 42-stud one too), the Shop's unowned tiles and the Settings list pass at iPhone SE, and the effect misses on T-RIG-002 are explained (Fenripup's sheet is its flourish pillar, Zapfinch's arc strikes 10 times in 12 s). One look call added for the owner: Radish's light reaches 25 studs at brightness 2.4 and washes the ground yellow (`r18_fx_radish_light_on.jpg`).
5. Closed by script on 2026-12-15 (night): `/scrap` works; the two species not blinking on a phone were outside the six-alien phone budget; the `203785492` Output warning is not the game's content (nowhere in the place, the scripts or the avatar). Owner, optional: Play an empty baseplate once to see whether Studio or a plugin prints it.
6. 2026-12-15 (late): the state puffs were invisible on the cube models (placed under the ground, and smeared by a same-frame Emit); fixed in `client/World/StateFx`, seen at the feet in Play on `build/world1_1215h.rbxl`. Owner's eye: the ground puff is faint on the camp bricks. The Mac's disk has 1.5 GB free (Studio refused a video capture): free some space before the next long session.
7. 2026-12-15 (late): the Gallery's pager hides on one page or none (seen in Play, both cases).
8. 2026-12-15 (later): alien list deltas pass in full for one client (T-QA-007; D1, D4, D6 by eye are left). One-line labels drew at 14 px on every screen; `Builder.oneLine` fixes seven of them (T-QA-012), seen at iPad and iPhone SE.
9. 2026-12-15 (later): milestone 46 steps 4 and 6 pass by script (T-QA-001).
10. 2026-12-15 (last): all visible Shop tabs and the Star Chart seen at iPhone SE; the Star Chart's species total now matches the Index (an uncaught Secret is left out); AQ-19 and T-SHOP-001 opened.
11. 2026-12-15 (last): drag to turn passes with a mouse and the model holds still while held; both worlds' night and weather looks seen (T-BOARD-001), and World 2's lantern pools no longer clip the snow at night. The Mac's data volume has 1.4 GB free: video capture and large builds will fail until space is freed.

## How to resume
Read `docs/production/README.md`, this note, `BACKLOG.json` (READY tasks), then the last heading of the newest `docs/vault/08-log/` note.

- 2026-12-19 round 5 (R-ASK-014): receipts, saves, MoveGuard, Catch Rush leavers, Peddler intro, first five minutes and phone fixes in b4e01d0d; check.sh exit 0, headless 1355/0; Studio first catch 48 s. Not ready to publish: worlds 3 to 7 have no content (T-R5-W3, owner decision); owner checklist in reviews/2026-12-19_release_readiness.md.
- 2026-12-19 round 6 (R-ASK-015): purchase policy, RewardInbox, World 3 systems (vents verified in Studio), streak cause found (sidefill tool); reviews: purchase_policy, round5_challenge, progression, models_rescore_7; WORLD_ROADMAP. Blocked on owner: World 3 roster (T-R6-W3ROSTER), StarterPack make-good content. check.sh exit 0 at 464fc40e.

## Round 13 (R-ASK-022), 2026-12-23
- Supplied Round 11 Otis and Frostfang adopted as leading development candidates; original Frostfang legs kept. Four private assets uploaded (ids in `media/models-v3/candidate_asset_ids.json`), shown in Studio only through `data/CandidateModels` (rollback: `Enabled = false`).
- Integration seen in Studio (report `reviews/2026-12-23_round13_report.md`, media `reviews/r13_media/`). Not done: Codex entry capture, phone test, collision test.
- Animation: two-part and articulated both at 60 frames a second with 80 animated. Awaiting owner: which variant.
- Neon Nexus restoration and the active-play bonus are in development behind `CityAlive.Blackout` and `ActiveBonus.Enabled`. Economy not finalised; awaits the owner's review of the Round 12 evidence. Ship proposals preserved.
- Ledger audited: 34 stale rows dispositioned, 12 gaps added (T-R13-GAP-01 to 12). Next ready without a decision: GAP-07, 08, 09, 06, 03.
- Development values to revert before release: `CandidateModels.Enabled`, `ActiveBonus.Enabled`, `CityAlive.Blackout`, `Config.OfflineCapSeconds`, `Modules.DevScrapScale[3]`.
- No further upload is authorised. Nothing was published.

## R-ASK-037, 2026-12-28: stall, opening, phone interface, gameplay, Stream Bend proposals
- Delivered for review: `reviews/2026-12-28_round19c_stall_opening_mobile_gameplay.md`; evidence `reviews/r19c_media/closeout4/`. `./tools/check.sh` exit 0, 2106 passed.
- The 1.7 s stall was one tween per ground part at dusk and dawn (`LightingDirector`), not the glade; now `Shared/GroundFade`. One 844 ms frame after the fix is unexplained.
- Waiting on the owner: Stream Bend A, B or C; the Catch Rush banner; the Zapfinch. Two-player and real-phone checks: `reviews/2026-12-28_multiplayer_and_device_checklist.md`.
- Studio left in Edit, simulator off, on `build/owner_r19c_default.rbxl` (original Zapfinch). Nothing uploaded or published. Round 20 not started. The Mac's disk and swap are nearly full.
