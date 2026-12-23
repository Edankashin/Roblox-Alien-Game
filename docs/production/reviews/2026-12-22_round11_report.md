# Round 11 report, 2026-12-22 (R-ASK-020)

Directive: `docs/production/ROUND_11_DIRECTIVE.md`. Nothing was uploaded, published, bought or applied to the live game. `./tools/check.sh` ends "check: all of CI's steps pass" (1,545 specs).

## 1-3. Models: BLOCKED, the package is not on this Mac

`~/Downloads` holds no `Catch-an-Alien-Round-11.zip` and no extracted folder (checked at the start and the end of the round; the newest files there are the Round 10 package and review). So the Round 11 Otis and the full-body Frostfang were not evaluated. Standing state: Otis Round 10 is the leading local candidate (blind 80), Frostfang (e) is the baseline. The comparison rig from Round 10 (identical plates, blind V5 review) is ready to run as soon as the file arrives.

## 4. Offline cap: applied for development testing

`Config.OfflineCapSeconds = 14400` (was 3600), rate 0.5 unchanged. Revert: restore 3600. Details: `2026-12-22_economy_round11.md` section A.

## 5. World 3 costs, 1.5x against 2x (simulation only; `Modules.luau` unchanged)

20-seed means, 4 h cap, queue on:

| World 3 cost | 30 min/day (target 4-5 days) | Continuous (target 6-7 h) | Longest save-up between two purchases, 30 min/day |
|---|---|---|---|
| 1.0x | 2.2 days | 3.7 h | 29 active min |
| 1.5x | 3.1 days | 5.0 h | 30 |
| 2.0x | 4.0 days | 6.6 h | 46 (range 30-108) |

- Recommendation: 2.0x on the numbers, but not as a bare price change. The price doubles the longest stretch with nothing to buy on the ship. Pair it with a mid-world goal (see recommendations).
- World 1 holds its target (2.8-3.1 days). World 2 is on the bottom edge (2.8-3.0, target 3-4); 1.25x would centre it (3.3-3.5). Left alone.
- Offline Scrap is about 80% of income at 30 min/day and 88-92% for short sessions. This is the main design risk of the 4 h cap.
- Not modelled: Field Notes, shop spending, events. Every time is a floor.

## 6. Construction queue

- Correction to Round 10: the "13-15 minutes waiting" was a total across all three worlds, not per session. Real figure: about 1 blocked minute per session, 6-9 in the worst session.
- Cause: the server refused payment for the next module while one assembled, and the Ship panel hid what the next module needs (key parts could in fact be gathered all along).
- Built locally: one free queued module (`Config.ModuleQueueSlots = 1`; 0 restores the old rule). The next module takes Scrap and parts while one assembles and starts by itself, also offline. No save-schema change. Files: `src/shared/ModuleQueue.luau`, `src/server/Services/Economy.luau`, `src/client/UI/ShipScreen.luau`, specs.
- Simulated effect: blocked time for the 15 min/day player 15 -> 0.2 minutes; their World 2 5.1 -> 3.9 days.
- NOT verified in Studio: the Ship panel's new second card (no dev command grants key parts, so I could not reach the state quickly), and an offline chain on a real profile. Specs cover the rules only.

## 7. Ship completion statistics and repeat-launch skip (built, Studio-checked)

- The black screen now reads "<World> complete!", then aliens caught, species found on this world, perfect catches and time played, then "Next stop: <world>" (`r11_media/04_statistics_card_first_launch.jpg`). Lines fade in one by one; a tap ends the card early.
- Honest limits: catches, perfects and time are lifetime totals, not per world (the save has no per-world counters). Time played was never recorded before today (`stats.playSeconds` existed but nothing added to it); it now counts active play from here on and the line is hidden while it is under a minute.
- Skip: on any launch after the first, "Tap to skip" shows from 1.2 s and a tap from 0.8 s ends the lift; the server moves its teleport up (`SkipLaunch`). With "Skip cinematics" on, a repeat launch skips by itself. A first launch always plays in full. Measured in Studio: black screen at 3.1 s instead of 5.2 s, camp back at 5.8 s instead of about 10.4 s.
- Files: `src/shared/LaunchStats.luau` (+ spec), `src/server/Services/Launch.luau`, `src/server/Services/Playtime.luau`, `src/client/World/LaunchSequence.luau`.

## 8. Ship effects in real launches

Real launches through the Launch remote in Studio found three faults that the Round 10 test rigs could not show:

1. **The fanfare never fired on camera.** `StartLaunch` reset its own "wait for the camera" flag, so every fanfare went off at lift-off behind the player. My Round 10 camera-ready work was therefore not working in a real launch. Fixed; confirmed (`06`, `07`).
2. **The trail read as a thin pale column** (`02`). Now one camera-facing ribbon, twice as wide, unlit so its colours hold, solid for half its length and tapered (`05`-`07`).
3. **The ship filled about a tenth of the frame** (`01`). Launch camera distance 60 -> 40 studs.

Also: fanfare particles are larger, slower, and fire in three waves.

Evidence and its limits:
- Day, rainbow trail + fireworks: reads well (`06`, `07`).
- Night, cosmic trail + confetti (`08`): readable but pale; I then lowered the glow further (not re-captured).
- Night, star burst (`09`): one white blob at size scale 4. I lowered the scale to 3 and brightness to 1.3; **those final values are not re-captured**.
- Only 4 of the 6 trails and 3 of the 5 fanfares were seen in a real launch. The two set-reward trails remain untested.
- Test caveat: Studio cannot teleport, so repeat launches were staged with dev commands, and I removed the "Your Ship" beacon by hand (it only stands before the first module, so it cannot be present in a real launch; `03` shows it for the record).
- Sound and music cues were not re-checked this round.

## Performance (this Mac, Studio, quality level 3, 1081x547)

| Moment | p50 | p95 | p99 | max |
|---|---|---|---|---|
| Idle at camp, World 1 | 16.6 ms | 17.5 | 18.9 | 41.9 |
| Launch with trail and fanfare (first 4.5 s) | 16.7 ms | 17.5 | 18.4 | 26.0 |

The new effects cost nothing measurable here. No phone or low-end measurement exists; that needs the QA experience.

## Still blocked on the owner

- Round 11 model package (not on this Mac).
- Private QA experience publish; Studio two-player test.

## Recommendations (mine, not yet asked for)

1. **The ship itself is the weakest art in its own celebration.** In every launch frame the ship is a slab, a box and a ball. It is the goal of each world. A proper ship model per world would do more for the launch than any effect tuning.
2. **Do not ship World 3 at 2x as a price change alone.** Add a mid-world goal (a Field Notes step or a station upgrade priced inside the 46-minute gap) so the wait has something in it.
3. **The 4 h cap makes logging in worth more than playing** (80-92% of Scrap offline). Consider keeping 4 h but paying active catches more, or capping offline at a share of the next module's price. Worth a decision before this goes live.
4. **Per-world statistics need three small save fields** (catches, perfects, seconds at arrival). Cheap to add; makes the card say "this world" truthfully.
5. **A cancel/refund for a queued module** is missing; paying ahead is final.
6. World labels (for example "The Peddler, here for 47s") still show during the launch shot; they should hide with the HUD.

## Decisions for the owner

- Put the Round 11 ZIP in `~/Downloads` (or say where it is).
- World 3: 2.0x with a mid-world goal, 2.0x alone, or 1.5x.
- Keep the queue (after you or I see the Ship panel), and should a queued order be cancellable?
- Keep the 4 h cap as is, or pair it with one of the options in recommendation 3.
- Per-world statistics: add the save fields?
