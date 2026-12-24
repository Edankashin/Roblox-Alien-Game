# Round 16 report: visual polish, player experience, Round 15 leftovers, private alpha readiness

Date: 2026-12-23. Requirement R-ASK-025. Directive saved verbatim in `docs/production/ROUND_16_DIRECTIVE.md`.
Nothing was published, uploaded, purchased or changed live. The private QA experience is still unpublished.

**I do not award this round a pass.** The code checks pass and the first ten minutes are clearly better, but a new player still hits a
two-hour wall after the second ship part, several items in the directive were not reached, and nothing has yet run on a real phone,
a real controller or a real server. Section 9 lists what a new player would still dislike.

How to read the evidence labels used below:

- **Studio**: I saw it in Roblox Studio on the Mac (a frame or clip is in `r16_media/`).
- **Tests**: automated checks only (analysis, 1,773 headless specs, lints).
- **Simulation**: the economy script, no game running.
- **Synthetic input**: key and click events sent by the Studio tool, not a human hand or a real device.
- **Unverified**: written and analysis-clean, but not seen running.

## 1. What changed, in one table

| Area | Change | Evidence |
|---|---|---|
| Workflow | Field HUD on by default in every dev build through a `ReplicatedStorage.DevFlags` folder; production project files have no such folder, so `Flags.FieldHud` stays `false` there. Rollback: remove the attribute or build with `tools/dev_build.sh --prod`. | Studio, both configurations (`before/00`, `after/00`, `after/01d`) |
| Workflow | `tools/dev_build.sh` (analysis + locals lint + build in one step); locals lint kept in `tools/check.sh`; CI change prepared in `docs/production/WORKFLOW_CHANGE_PENDING.md` | Tests |
| First screen | Moop moved onto the open tan plaza beside the wreck, 10 m from the spawn; compass line, Peddler label and ship beacon held back until after the first catch; the pointer arrow no longer sits on top of Moop; Catch can be started from the spawn point with E | Studio (`before/01` against `after/01d`) |
| Moop | Greets the approaching player (hop and puff inside 22 studs), idle beats inside 40 studs, nameplate only when close | Unverified by eye (code ran with no errors; the motion is not confirmed in a frame) |
| First crew moment | After the first catch the camera glances at the station and a line says "Your Moop got to work! Your crew earns Scrap for the ship."; the worker shows "+N Scrap" pops from the real income tick | Studio for the glance and the line (`video/01`, `after/05_sheet`); the "+N" pop is unverified |
| Ship panel | Closes-by-itself bug found and fixed for all 17 panels; whole rows only (5 on desktop, 4 at 667x375, 3 at 568x320); one-line next-world strip; Star Chart secondary; Optimize hidden until two aliens | Studio (`after/07`, `07c`, `07d`) |
| Guidance | "Thrusters ready! Go build" now points the marker back at the ship | Unverified (written after the play that found it) |
| Catch Rush | No "0 / 0"; one result line; "1 catch" singular | Studio, synthetic input and a dev command to start and end the rush |
| Notices | Milestones are never dropped while a panel is open; ship-complete waits for panels | Tests; Studio saw "Thrusters complete!" arrive after the panel closed |
| HUD | Key hint badge on the action button (E, X on a pad, none on touch); "Ranks" label; chips kept out of the centre plates at 568x320 | Studio (`after/01d`, `after/09`) |
| Sound | 16 named cues with a minimum gap, a cap of six voices, pitch variation and ducking; wired to catch, miss, perfect, new species, Scrap, part start, part complete, ship complete | Tests; Studio only shows no errors. **Nobody has listened to it.** |
| Effects | Reusable white layers (rings, light column, sparks) tinted per rarity, Bob kept plain | Studio for Legendary (`after/30`); other tiers ran without error but were not looked at |
| Ships | Sprout Hopper rebuilt (underside, engine rings, cockpit) and, behind `Flags.ShipArt`, standing on the real pad at the real build stage; Icebreaker mapped to Frostbyte; Halo Skiff marked experimental | Studio for Sprout Hopper complete (`after/20`, `after/21`) |
| Launch recap | One card: catches, species found, best catch, time played, next stop, "Up next: meet Skaddle!" | Studio (`after/22`) |
| Analytics | Funnel milestones (first interaction, catch attempt, catch, assignment, part paid, session start) on the existing service; QA builds print instead of sending | Tests; output lines not read in Studio |
| Alpha | Isolation audit, checklist, test scripts, QA project files rebuilt with the Field HUD on | Tests and reading; nothing published |

## 2. The real playthrough (no commands, fresh save, dev build `r16_c`)

Studio, synthetic input. Walk speed read 25.6 (1.6 times the base 16; I did not find out why), so walking times are shorter than a
normal player's.

| Time | What happened |
|---|---|
| 0:00 | Control. One objective line, Moop in view to the right of centre, Catch button with an E badge |
| about 0:20 | First catch from the spawn point; reveal; camera glance at the station |
| about 2:30 | Three wreck plates, hull paid and added; Pip caught |
| 6:05 | Five catches done, tutorial finished, **2,222 Scrap**. The Gifts panel opens by itself here |
| 6:10 | Tracker says "Thrusters need Glowroot from Starhollow Forest. Follow the marker." |
| 7:43 | Four Glowroot collected. Tracker: "Thrusters ready! Go build", and no arrow back to the ship (fixed afterwards) |
| about 9:20 | Thrusters paid and added |
| about 10:30 | "Thrusters complete!", "Every station now has 2 slots!", "+20 alien storage" |
| 10:35 | Tracker: **"Life Pod: find 9 Cave Crystal, need 42,813 Scrap"** at +360 Scrap a minute |

I stopped the genuine play there. At that income the Life Pod is about two hours away; more catches raise the income, but nothing on
screen tells the player that, and the ship in front of them (with the ship art switch off) is two boxes (`play/16`).

What I used commands for afterwards, on separate sessions: skipping the tutorial, completing the ship to see all stages and the
launch, starting and ending a Catch Rush, spawning creatures for the performance run, effect and cue previews.

## 3. Before and after

- First screen: `before/01_first_screen_dev_build_moop_lost_left.jpg` against `after/01d_first_screen_FINAL_one_objective_no_arrow_new_pad.jpg`.
  Intermediate states are kept (`01a`, `01b`, `01c`) because each one shows a marker that was still competing.
- Ship panel: `before/07_ship_panel_first_open_round15.jpg` against `after/07_...`, `07c` (568x320), `07d` (667x375).
- Panel closing by itself: `before/08_FOUND_panel_closed_by_tap_on_row_text.jpg`.
- Ship on the pad: `play/16_WALL_...` (two boxes) against `after/20` and `after/21` (Sprout Hopper).
- HUD at 568x320: `before/09_...FOUND` against `after/09_...`.
- Clips: `video/01_first_catch_from_spawn_then_crew_got_to_work_glance.mp4`;
  `video/02_walk_up_to_finished_sprout_hopper_launch_prompt_only.mp4` (the recorder stopped at 30 s, before lift-off, so **the launch
  itself is not on film**).

## 4. The panel that closed by itself (Round 14 item)

Reproduced in Studio: a tap on plain text inside the Ship panel (a row's status line, the "Paid" chip) closed it. The backdrop button
behind the panel receives the tap even though the panel body is marked active. The fix is in one place (`Builder.strayTap`): a tap
that lands inside an open panel's rectangle is not a tap on the backdrop. Checked in Studio on the Ship panel; the other 16 panels
share the rule but were not each tried.

## 5. Performance (Studio on the Mac, dev command to spawn, all creatures stacked at one spot)

| Scene | Mean ms | p95 | p99 | Max | Memory MB |
|---|---|---|---|---|---|
| 1 Otis added to the 11 already in the world | 16.73 | 19.55 | 21.64 | | 4,841 |
| 20 mixed animated | 17.51 | 23.21 | 26.06 | 42.6 | 4,845 |
| 80 mixed animated | 18.75 | 22.97 | 24.63 | 29.4 | 4,947 |
| 80 mixed with the "Resting" overlay up | 25.36 | 34.3 | | | |

Findings: 80 animated creatures cost about 2 ms a frame on this Mac. The idle "Resting" overlay costs about 6.6 ms a frame, more
than the 80 creatures. This is a desktop number; it says nothing about a phone.

## 6. Economy (simulation, plus the one real play above)

Full study: `2026-12-23_economy_round16.md`. No live value was changed.

- Baseline is no active-play multiplier, as asked.
- The jump from 60 to 2,000 Scrap is not the problem: the simulation pays Thrusters at a median 2.9 minutes, and my real play had
  the Scrap at 6 minutes (the Glowroot trip is what takes the time).
- The walls are after it: Thrusters to Life Pod 27 minutes in the simulation's active model, then 75, then 128. My real play showed
  the screen a child sees: "need 42,813 Scrap".
- Offline income supplies 66 to 92 percent of Scrap at the 4-hour cap.
- A small crew reward after three genuine catches: 20 seconds of crew income is safe, 45 seconds is a real lever, 90 seconds is too
  fast. No penalty for missing or leaving in any variant.

## 7. Competitive review

`2026-12-23_round16_competitive.md`: eight areas, fourteen ranked recommendations and a list of things to do differently on purpose.
Many game-specific facts in it could not be confirmed from public pages and are marked so. Roblox publishes no Day 1 or Day 7
benchmark I could cite.

## 8. Eight players, judged from the play above (my judgement, not test data)

- **Completely new player**: understands the goal in seconds now. Loses the thread at "Go build" (fixed, unverified) and at the wall.
- **Impatient child**: fine for ten minutes, then "need 42,813 Scrap". Likely to leave there.
- **Experienced simulator player**: will look for upgrades, rebirth or auto-catch and find a ship list. The loop is clear but shallow at minute ten.
- **Collector**: the tracker column and "Species found here: 1 of 18" are a good hook. The Codex was not reviewed this round.
- **Mobile player**: Ship panel now holds at 568x320. Gifts panel does not (spin counts cut off). Top of the screen is crowded when a banner shows.
- **Returning player**: offline income is generous. No "while you were away" moment was looked at this round.
- **Never spends Robux**: nothing in the first ten minutes asks for money. Good.
- **Cosmetics fan**: the new ship ignores wardrobe paint, flag and window tint. That is a gap to close before `ShipArt` goes on.

## 9. Remaining visual criticisms and outstanding bugs

1. With `ShipArt` off (production), the ship is plain boxes. With it on, Sprout Hopper is green on a green world and small beside the wreck.
2. Ship art gaps: wardrobe cosmetics not applied; the active-part pulse is gone; part-snap effects play at the old hidden block; after a Studio flight the player was left standing on the new ship's collider (`play/18`).
3. Gifts panel at 568x320: "Free spins:" and "Banked spins:" lose their numbers; wheel labels touch (`play/17`). Not fixed.
4. The wheel spins as a tilted square and showed no clear result line in the frame I took (`play/11`).
5. Gifts opens by itself right after the fifth catch. It is by design, but it is a dense panel with odds on it for a young player.
6. At 568x320 a notice banner covers the goal plate while it shows (`after/09`).
7. Name and rarity are still shown twice during a catch (nameplate and bar).
8. The recap card is text on black. It works; it is not a reward moment yet.
9. "Peddler 197m" appears on the compass in the forest. Noise.
10. The "Resting" overlay costs 6.6 ms a frame.
11. Camera pitch looked wrong after the Studio flight. Cause not found; may be my own capture camera.

## 10. Not done this round (specific blockers)

| Item | Why |
|---|---|
| Articulated Otis and Frostfang checks (moving parts, collisions, glass, canopy sorting, catch targeting) | Not reached. Studio time went to the playthrough, the panel bug and the ship. |
| Otis visible at 40 studs | Not reached. |
| Rare encounter, crew assignment and world arrival sounds | Cues exist; not wired. |
| Listening to any sound | I cannot hear. Needs the owner's ears. |
| Controller focus restore | Code and specs exist. Synthetic pad keys do not make Roblox switch to pad mode, so selection stayed empty. Needs a real controller. |
| 1024x768 and a modern phone size for the new panel | Not captured this round (568x320, 667x375 and desktop were). |
| Reduced Motion, Sounds at 0, Star Chart blocked messages, celebration with a panel opened mid-way | Specs only. |
| Launch lift with the new ship | Recorder cut off; the recap after it was seen. |
| Icebreaker on the pad | The model was built at stage 0 in Frostbyte state (22 visible parts); I did not look at it. |
| Round 15 instructions file | Never existed; this round's message replaced it. |

## 11. Changes that are not behind a switch

These apply to production code the next time someone publishes, so they are listed for a decision: Moop's start position
(`data/Tutorial`), compass lines hidden under 16 m and the Peddler line held until the tutorial ends (`data/Compass`), the
panel-closing fix (`Builder`), the income tick naming its source to the client, the "could not fly" message, the recap's best catch,
and the analytics milestones on the existing service.

## 12. Private alpha readiness

Checklist: `docs/production/PRIVATE_ALPHA_CHECKLIST.md`. Scripts: `docs/production/ALPHA_TEST_SCRIPTS.md`. Measurement plan:
`docs/production/MEASUREMENT_PLAN.md`.

- Isolation: data stores are per experience, there are no outside web calls, teleports resolve inside the QA experience, and Robux
  prompts are refused in QA.
- Risk to know: with `Config.UseDataStoreInStudio = true`, a Studio session opened from the production place writes production saves.
  Test from local build files.
- Ready: four QA place files build; test scripts cover phone performance, two players, save and rejoin, travel, multiplayer Catch
  Rush, shutdown, receipt recovery with test data, controller.
- Not ready: nothing has been published, so none of it has run on a server.

## 13. Exact owner actions

1. Publish the four QA places from Studio as one private experience named "Catch an Alien - Private QA" (places named exactly
   "QA World 0" to "QA World 3"), set it Private, confirm it has no products, and send me the Universe ID, the Place IDs and a
   screenshot of the access setting.
2. Play ten minutes on a phone and say where it stutters or where a thumb misses.
3. Plug in a controller: open the Ship panel with X, close it with B, and say whether the highlight returns to where it was.
4. Listen to a catch, a miss, a perfect, a new species and a finished part with sound on. Say which are wrong or too loud.
5. Add the lint step to the GitHub workflow (`docs/production/WORKFLOW_CHANGE_PENDING.md`).
6. Decide: Life Pod price; turning the Field HUD on for players; turning the new ships on; the three-catch crew reward size.

## 14. Where I disagree with the brief

- **The wall matters more than polish.** Every first-impression fix here leads the player faster to "need 42,813 Scrap". I recommend
  lowering Life Pod to 15,000 to 20,000 and showing the income rising with each catch. I did not change it because live economy
  values were off limits.
- **A switch that is only on for developers hides the work from players.** The Field HUD has now had three rounds behind a flag.
  It should go to the private QA build as the default and get a date for production.
- **Seven rounds without a real device.** More Studio passes have falling value. The QA publish is the most useful next step and
  only the owner can do it.
- **The first ship should not be green.** Sprout Hopper disappears into the Meadow. A cream or orange hull would read from the spawn.

## 15. Verification on the final tree

`./tools/check.sh` ends "check: all of CI's steps pass": analysis clean, data lint, locals lint, 1,773 headless specs passed and 0
failed, string lint, remote lint (151 remotes), UI lint. Production build with flags off loads with 0 client errors and the classic
HUD (Studio, `after/00`). Dev build loads with 0 client errors.


## 16. Addendum: second pass the same day (correction to sections 2 and 6, and the leftovers)

### Correction: the first "fresh save" was not a non-paying player

**Observed in Studio.** The first playthrough ran with the creator account, which owns every live game pass, so the session had pass
perks: walk speed 25.6 instead of 16 and a higher Scrap rate. The existing switch `Flags.StudioNoPasses` removes them (walk speed
measured 16 with it on). Every `dev.*.project.json` now sets `StudioNoPasses` in the `DevFlags` folder, so a dev build plays as a
player who owns nothing; production project files are unchanged and the switch has no effect outside Studio.

**Replay without passes** (build `r16_g`, fresh save, no chat commands, synthetic keys and clicks, the Studio navigation tool for walking):

| Moment | With pass perks (section 2) | Without passes |
|---|---|---|
| First catch | about 0:20 | about 1:10 (my bar timing was poor; the bar opened from the spawn point) |
| Hull Frame paid and started | not timed | 2:54, done by 3:20 |
| Tutorial complete | 6:05 with 2,222 Scrap | about 6:10 with 1,880 Scrap after the day-one gift and two spins |
| Income after the tutorial | later +360 a minute | +156 a minute |
| Thrusters paid | about 9:20 | 8:21 (2,050 Scrap on arrival; no waiting) |
| Thrusters complete | about 10:30 | about 11:50 (3 m 25 s of assembly) |
| Next goal | Life Pod, 42,813 Scrap short | Life Pod, 44,256 Scrap short |

**What it means.** The first twelve minutes hold up without passes. The wall after them is worse than section 6 said: at +156 a minute
the Life Pod is about 4.7 hours of waiting; while catching I measured about 280 a minute over one short stretch (two catches, the rate
rising to +216), which is still roughly 2.5 to 3.5 hours. The earlier "about two hours" figure was a pass owner's. The recommendation
to lower the Life Pod price is stronger, not weaker; the value was not changed.

**Also seen in the replay.** One practice alien stood on a cliff top the navigation tool could not reach while the tutorial arrow
pointed at it (hypothesis: a new player gets the same dead end; not confirmed by hand). A Rare got away after six presses. The
"Go build" state shows both the compass line "Your ship" and, on a staged save, the screen arrow with a distance.

### Leftovers closed

| Item | State | Evidence |
|---|---|---|
| Moop's greeting | Seen by measurement | Body height sampled for 16 s near the tutorial Moop: the steady bob, a look-about (yaw 49 to 64 degrees), a hop to 3.17 studs |
| "+N Scrap" pops from the worker | Seen | "+11 Scrap" and "+12 Scrap" labels over the worker, matching the +60 a minute rate |
| Marker back to the ship | Seen | Compass "Your ship 232m"; arrow "13m" on a staged save |
| Rare encounter, crew assignment, world arrival sounds | Wired behind `Flags.FieldHud`; ran with no errors for the first two | Rare bar opened and a crew seat was taken with zero client errors; world arrival not exercised (needs a flight); none listened to |
| Gifts panel at 568x320 | Fixed, seen | `after2/02` before, `after2/11` after: "Free: 0", "Banked: 6", "Done" |
| Notice over the goal plate | Fixed, measured | Notices start at 102 px, the plate ends at 95 px (568x320); before, a notice covered the second plate (`after2/05`) |
| Power-up icon over the action button | New bug found and fixed, seen | `after2/04` ("B d") before, `after2/12` after |
| Articulated Otis and Frostfang | Checked | Both load as the articulated variant (15 and 9 parts), no part collides, glass at 0.68, 0.87 and 0.93; measured motion: Otis dish 53 degrees, head 6.5, arms 4.6 to 6.3; Frostfang tail 25, head 12.5, legs 2.9, ears 2.5, blink lid moving (`after2/07`) |
| Two-part fallback | Now automatic | If the articulated asset fails to load the two-part one loads and gets its own rig row; the failure path itself was not forced |
| Otis at 40 studs | Tried, small gain | The lamp is now drawn Neon in its warm colour (dev preview only). At 40 studs in daylight Otis is still a small purple shape (`after2/08`, `after2/09`); what limits it is size and a dark helmet ring on busy scenery, which a glow does not fix |
| Catch targeting on the articulated models | Not done | Needs a world 2 or 3 session with a wild Otis or Frostfang |

### Still open after this pass

Catch targeting on the articulated models; the world arrival sound in a real flight; the wheel result line; a creature's name shown
twice in a catch; the "Resting" overlay cost; Reduced Motion and Sounds 0; Star Chart blocked messages; a celebration with a panel
opened mid-way; the tutorial arrow pointing at an alien on a cliff; all ship follow-ups; everything that needs a phone, a controller,
ears or a published QA place.

### Changes in this pass that are not behind a switch

The Gifts strings ("Free: N", "Banked: N", "Done"). Everything else is behind `Flags.FieldHud` or runs in Studio only.

### Verification

`./tools/check.sh` ends "check: all of CI's steps pass" on the final tree. Studio, dev configuration, build `r16_i`: zero client
errors in a staged session at 568x320. The production configuration was built again (`r16_j_prod`) but not run again in Studio after
this pass; its last run was before these changes.
