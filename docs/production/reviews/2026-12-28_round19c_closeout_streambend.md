# Round 19C closeout, continued, with the Stream Bend package (R-ASK-035)

2026-12-28. Local development only. Nothing was uploaded, published or bought; no budget was raised; Round 20 was not started; `stash@{0}` is untouched.
Owner build: `build/owner_r19c_default.rbxl` (previous builds kept beside it as `..._before_streambend.rbxl` and `..._before_closeout.rbxl`). My Studio is left in Edit on it, simulator off.
Checks on the final source: `./tools/analyze.sh` clean; `./tools/check.sh` exit 0, 2090 specs passed, 0 failed. A passing check is not the evidence here; the pictures and recordings are.

Every input in this pass was scripted through Studio (emulated mouse, keys and touch in the 568x320 device simulator). No physical phone, pad or controller was used, so nothing below says how it feels in the hand.

## 1. Opening: two faults found by watching, one fixed and seen, one fixed on a probable cause

| What was seen | Cause | Change | Evidence |
|---|---|---|---|
| After the opening, Moop stood straight behind the avatar (3 of 7 runs) | A second camera writer. When the character had only just spawned, the engine put the camera back to Custom 0.09 s after the arrival took it. The shots still showed, but the default camera ran underneath for the whole opening and the hand-over landed on its view, not the solved one. Logged: `Scriptable` at 9.113 s, `Custom` at 9.200 s, Moop 1 degree from the avatar at the end. | The arrival now owns the camera until it ends: any change away from Scriptable is put back (`CrashArrival.luau`). | Before: `r19c_media/closeout2/cinematic/FAILED_watched_ending_moop_behind_avatar_second_camera_writer.jpg`. After: `r19c_media/closeout2/cinematic/watched_ending_phone568_owner_build.jpg`, `skip_ending_phone568_short_premise_final_build.jpg` (Moop 27 degrees from the avatar, wreck in view). Three hand-overs seen after the fix, all on the solved view. |
| The opening did not play at all (2 runs, both the first Play after the place was opened): HUD at once, no Skip, no console line | Not proven. The end state (skipped, camera untouched, no watchdog line) matches one silent exit: no character after a 10 s wait. | That wait is 45 s (the loading screen stays up; its own caps and the 90 s watchdog still bound it) and the exit now prints why. | Kept as failures: `r19c_media/closeout2/cinematic/FAILED_opening_did_not_play_phone568.mp4` and its sheet, `FAILED_opening_did_not_play_second_time_state.jpg`. One first Play after the change started normally (character at 7.8 s, Skip at 9.5 s). One run is not proof. |
| At 568x320 a strip of the world showed above the top letterbox bar | The cinematic screen was laid out and clipped inside the device's safe area | The bars carry caps that reach the screen edge (`CinematicBars.luau`) | `r19c_media/closeout2/cinematic/letterbox_phone568_gap_before.jpg`, `letterbox_phone568_fixed.jpg` |
| After a skip at 568x320 the premise lost its last word ("...help you fly") | The line needs three rows; the phone plate holds two | A shorter line for phone plates: "You crashed on Verdant. Aliens can help you fly again." | `r19c_media/closeout2/cinematic/skip_ending_phone568_long_premise_clipped_before.jpg`, `skip_ending_phone568_short_premise_final_build.jpg` |

Also changed, smaller: the hand-over view is solved against where Moop is shown (its walk included), not where the server first placed it (about 1.5 studs apart at most; not the cause above).

Continuous normal take at phone aspect on the owner build: `r19c_media/closeout2/cinematic/normal_phone568_owner_build.mp4` with `normal_phone568_sheet.jpg` (recorded before the letterbox and camera fixes; it is one of the good runs). The Skip button took a tap at 568x320 and showed the premise at once.

Not done in this pass: a new Reduced Motion recording (the added Moop cut is in the code and unseen), death, reconnect and second-player camera checks (one Studio client cannot reconnect or seat a second player; the staged death check from the previous review stands).

## 2. Performance, controlled

Same Mac, one active Studio session, nothing else running, display awake, same window and quality, five fixed cameras, 30 s each after a warm-up, order B-C-C-B then C-B-B-C. B is the 19B owner build, C is the 19C closeout build with the rebuilt Stream Bend (built before today's camera and interface fixes, which change nothing that is drawn in these views; not re-measured). Every line of every run: `r19c_media/closeout2/perf/raw.txt`.

| Camera | Frame median B / C (ms) | p95 B / C (ms) | Draw calls B / C | Shadow triangles B / C |
|---|---|---|---|---|
| Camp | 16.6 / 16.6 | 18.3-18.4 / 17.6-18.4 | 306-318 / 290-307 | 657k-677k / 651k-668k |
| Falls | 16.6-16.7 / 16.6-16.7 | 18.2-18.4 / 17.6-18.3 | 120 / 90-92 | 409k-415k / 386k-396k |
| Glade | 16.6-16.7 / 16.6-16.7 | 18.1-18.4 / 17.5-18.3, one run 44.4 | 128-138 / 122-128 | 327k-333k / 297k-317k |
| Lake | 16.6-16.7 / 16.6-16.7 | 18.2-18.3 / 17.5-18.4 | 175-180 / 173-183 | 340k-350k / 291k-321k |
| Overlook | 16.6 / 16.6 | 18.3-18.5 / 17.5-18.4 | 667-680 / 698-706 | 700k-711k / 650k-657k |

- Median is the 60 frames a second cap at every camera in all eight runs. Memory: B 5531-5689 MB, C 5571-5750 MB.
- One C sample stands apart: run 8 at the glade (p95 44.4 ms, 59 frames over 50 ms). The other three C runs at the glade read 17.5, 17.5 and 18.3, and run 5 had a single 1.5 s frame there. It did not repeat, so no profile pair was taken and nothing was cut or raised. It is listed as open.
- Overlook draws about 25 more calls on C and about 50k fewer shadow triangles. No frame-time gap follows from it.

## 3. Stream Bend: Studio against the prototype and Creek.png

Built from the Lean study, fitted to the real 12-stud opening (the study spans about 18), with the foam, rills and low plants borrowed from Full. The old frame was taken out, not covered: 146 boxes (91 shadow casters) removed, 99 boxes (20 casters) added. Budgets before to after (cap): ground parts 13518 to 13518 (13600), textures 31941 to 31863 (32000), scatter 1642 to 1663 (1800), placeholder parts 10926 to 10857 (11000). The old frame is still selectable in the generator (`FALL_STYLE = "stacked"`).

| View | Studio, owner build | Reference |
|---|---|---|
| Approach from the path | `r19c_media/closeout2/streambend/studio_approach.jpg`, phone: `studio_approach_phone568.jpg` | `prototype_lean.png`, `prototype_full.png`, `concept_creek.png` (same folder); previous recompose: `r19c_media/closeout/streambend/after_*.jpg` |
| Close, at the first stone | `studio_close.jpg`, phone: `studio_first_stone_phone568.jpg`, night (clock forced on the client, staged): `studio_first_stone_night_STAGED_clock.jpg` | as above |
| Reverse from the lip | `studio_reverse.jpg` | |
| Stones | `studio_on_stone7.jpg` (walked there by navigation, standing, state Running) | |
| Water moving | `water_motion.mp4`, `water_motion_sheet.jpg` | |
| Clue and stamp | `stamp_earned_phone568.jpg` (walked to the bend on the final build: "Stream Bend stamp added to your Codex."), `r19c_media/closeout2/play/codex_stamp_visible.jpg` (the Codex header shows the stamp; taken on the previous owner build) | |

What matches: water is the terrain's own moving sheet, no opaque panels; two cyan markers frame the base; mist at the foot; one glint on the first stone; a dry stepping-stone route; the base is visible from the path side.

What does not match yet, by looking:
- From the path the fall is still a narrow sheet in a slot between tall grey brick towers. Creek.png and both studies show stepped mossy banks that open toward the viewer. The side walls were not rebuilt (that is the hidden cliff-face consolidation, still open).
- The divider between the two streams reads as a plain grey slab, and a mossy ledge appears to float in the sheet.
- From the right bank the right-hand marker stands in front of the water (`studio_right_bank_marker_in_front.jpg`). START-HERE asks for markers that frame, not conceal.
- The opening is 12 studs, so the fall is two thirds the width of the study.
- Not taken from the study at all: basalt towers and headwall, canopies, ivy, extra spray (cost and the fixed island size).
- Night was only seen with the clock forced on one client; the world clock stayed at 15:00 during that session. Habitat anchors and spawns near the bend were checked by the generator tests (66 pass), not by eye.

## 4. Interface at 568x320 (final or near-final owner build)

`r19c_media/closeout2/ui568/`: `menu.jpg` (the "More" chip has its own lane), `ship.jpg` (top line, Pay and Add part fit; the Ship panel now opens from the menu), `quests.jpg` (reward on two lines), `codex.jpg` (chips one word each; "Verdant" and "Gallery" touch their chip edges), `aliens.jpg` ("Assign" fits), `catchbar.jpg`, `after_catch_three_line_card.jpg`.

Still wrong or unseen:
- After the first catch the objective card runs to three text rows on a phone (`after_catch_three_line_card.jpg`); the two-row rule only covers the arrival lines.
- Codex chip words "Verdant" and "Gallery" sit tight against the chip outline.
- Not re-captured this pass: the reveal, Gifts, Settings, Mail, Ranks, Playtime, How to Play, Friends, the toast queue, and everything at 667x375.

## 5. Gameplay verification

Seen this pass (scripted inputs, natural rules, no commands): a fresh no-pass start, the first catch of Moop at phone size (three rounds, Scrap 0 to 66, +60 a minute), the walk to Stream Bend and the stamp.
Not achieved, carried open: a non-Moop first recruit, trainee reachability, night respawns, the missed-first-catch and Leave paths at phone size, reconnect, a second player. The full run to Hull Frame installed is the one in the previous review; it was not repeated on this build.

## 6. Unresolved, in order

1. The opening that does not play: cause probable, not proven; watch the console for "CrashArrival: not played".
2. Stream Bend side walls, divider slab, floating ledge, right-bank marker.
3. Reduced Motion take, reconnect, second player, remaining gameplay paths.
4. Phone screens not re-captured; three-row card after the first catch.
5. One glade stall on the 19C build in eight runs.
6. Zapfinch mesh (3,002 triangles) is prepared and not uploaded; uploading needs the owner's word.
