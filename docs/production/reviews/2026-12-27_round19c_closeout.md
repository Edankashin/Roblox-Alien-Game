# Round 19C closeout review (R-ASK-034), 2026-12-27

Directive: `docs/production/ROUND_19C_CLOSEOUT_DIRECTIVE.md` (copy of `~/Downloads/Next-pass.txt`, read in full before work began).
Local development only. Nothing uploaded, published or purchased. `Round19C = false` still rolls everything back. Budgets unchanged.
Media root: `docs/production/reviews/r19c_media/closeout/`. Final build: `build/owner_r19c_default.rbxl` (previous one kept as `owner_r19c_default_before_closeout.rbxl`).
All inputs were scripted (Studio tool keys, taps and character navigation); no human hand played. Nothing here says how easy it feels.

## 1. Opening

Baseline is the owner's 30 s MP4 (`../cinematic/opening_owner_build.mp4`); stills in `cinematic/baseline_*.jpg`.

| Fault in the review | Found cause (checked in game, not assumed) | State on the final build | Evidence |
|---|---|---|---|
| White at 1.93 to 2.70 s | In game, not the recorder: an opaque cover in `Theme.Colors.White` behind the loader | Fixed: cover is the loader's night colour; loader goes straight to the first shot | `baseline_white.jpg` against `final_sheet.jpg` |
| Loader let go before the shot | Found on the last run: on a loaded Mac the loader's 25 s cap fired at 75 of 107 models and showed an empty sky | Fixed: the cap counts from the last loading progress, 75 s ceiling (`Config.LoadingScreenHardMaxSeconds`); re-run under the same load held to the first shot | `FAILED_loader_released_early.mp4` and sheet against `normal_final_owner_build.mp4` |
| Foreground blocks cross the ship, 4.6 to 5.5 s | Props and scatter have `CanQuery = false`, so the raycast occluder fade never saw them | Side shot clear on the final take (takes 1 to 3 still blocked; kept) | `take1_sheet` to `take4_sheet`, `final_sheet.jpg` |
| Striped plate detaching and landing | No such beat existed | Added; visible on take 4 (plate leaves the hull, lands on the dirt by the tail). Not legible on the final take, which hitched under load | `take4_sheet.jpg` row 3 |
| Moop's back, leaf, angle flip at 9.43 s | `safeView` re-chose the camera every frame | One locked camera; Moop faces the lens about 3.5 s on warm dirt. Grass blades still stand left and right of Moop | `baseline_moop.jpg` against `take4_sheet.jpg`, `final_sheet.jpg` |
| Moop drawn see-through (new, take 4) | The occluder index had indexed the rendered alien itself | Fixed: rendered aliens are never indexed; Moop solid on the final take | `take4_sheet.jpg` against `final_sheet.jpg` |
| Low view through the avatar at hand-over | Arc passed through the character | Arc lifted; take 4 ends above and behind the avatar, Moop to the left, wreck in view | `baseline_handover.jpg` against `take4_sheet.jpg` last rows |
| Repeated story text | Objective repeated the caption | After a watched opening the card reads "Catch Moop to earn Scrap" | `take4_sheet.jpg`, `take5_reduced_sheet.jpg` |

Recordings (all continuous, original files): `normal_take1.mp4` to `normal_take4.mp4`, `normal_final_owner_build.mp4`, `skip_phone667_take2.mp4`, `skip_phone568_final.mp4` (phone aspect), `reduced_motion_take5.mp4` (Studio-only `DevReducedMotion` attribute, cleared afterwards and not in the owner build).

Still wrong or unproven:
- **Skip leaves the avatar standing directly in front of Moop** (`skip_phone568_final_after.jpg`): Moop is only an outline through the avatar. The prompt and character are not separated on the skip path.
- On skip the card shows the first action, not the premise line, by the time of the capture; "skippers read the premise immediately" is not shown.
- At 568x320 with touch wording the objective card runs to three lines.
- Reduced Motion is one static wide view for about 3 s then control: correct in spirit, but it shows no Moop close-up.
- The final take hitched (the first shot sits frozen for several seconds while the owner's Studio session was also in Play), and the recording ends before hand-over. Take 4 is the clean reference for hand-over.
- Camera ownership: after a staged death (Health set to 0 by script) the camera returned to the avatar and the opening did not restart. **Reconnect and a second player's arrival were not tested** (one Studio client only).

## 2. Performance, 19B against 19C

Raw readings: `perf/raw.txt`. Script: `tools/studio/perf_ab.luau` (five cameras, 30 s each, started 75 s after client start, so the same time since crash).
**The controlled condition was not met**: the owner's Studio session stayed in Play (about 97% of a core) and a third Studio process was open; I did not close either. Four runs (C-B-B-C), not eight.

| Overlook | C run 1 | B run 2 | B run 3 | C run 4 |
|---|---|---|---|---|
| median ms | 16.7 | 23.7 | 25.3 | 17.1 |
| p95 ms | 21.0 | 54.9 | 58.9 | 78.4 |
| worst ms | 557 | 898 | 3342 | 1613 |
| draws | 700 | 690 | 663 | 707 |
| shadow triangles | 658k | 698k | 779k | 696k |
| memory MB | 5474 | 5367 | 5337 | 5494 |

Reading: the same build differs more between its own two runs than 19B differs from 19C. In the one quiet run every camera sat at the 16.7 ms frame cap. Draw calls and shadow triangles are level. The earlier "19C is slower at camp, lake and overlook" does not repeat; it is not disproved either. No profile was recorded and no single change isolated, because there was no repeatable gap to isolate. No budget raised, no visual cut.

## 3. Aliens

- Selections applied in `src/shared/data/AlienModelVersion.luau`: Zapfinch 19B, Moop 19B with 19C movement, Otis 19B. One string per species switches back; both versions stay in the tree.
- Zapfinch mesh candidate, **not uploaded**: `media/models-v4/Zapfinch/mesh_candidate_19b/Zapfinch.glb`, read back from the file by `tools/alien3d/glb_report.py`: module `zapfinch19b`, 6 mesh nodes, 3,002 triangles (tail 2,018, body 578, legs 120 each, wings 83 each), 247,724 bytes. Comparison `../aliens/zapfinch_mesh_vs_parts.jpg` is a Blender render of both at the same pose and camera, not gameplay.
- Otis 6,834 triangles (the 19C file): glass dome 1,804, tentacle segments about 1,400, tips and joints about 1,760, frame and lights about 1,600; chamfered blocks cost 44 triangles against 12. The 19B Otis is 3,987. Not used; nothing propagated to the roster.

## 4. Stream Bend

Before `../matched/final_falls*.jpg`; after `streambend/after_approach.jpg`, `after_close.jpg`, `after_reverse.jpg`. Island size unchanged; budgets before/after/limit: ground parts 13518/13518/13600, textures 31953/31941/32000, scatter 1645/1642/1800, placeholder parts 10968/10926/11000.
Built: stepped mossy lip, two offset streams, splash pool with stepping stones, rim stones with gaps, a 16-stud open lane from the path.
Still wrong: it still reads as blue panels in a slot between grey brick towers. Hidden cliff faces were **not** consolidated (12 textures and about 40 parts freed only). Clue seen (`play/clue_trail_sparkfox.jpg`). Stamp earn fired, but **the stamp was not visible in the Codex** at the time (`play/codex_stamp_missing.jpg`); the fix (pill never dropped) is in the build and unseen.

## 5. Play and small screens

Natural play, one fresh no-pass, no-command session to installation (`play/run_*.jpg`): opening, Moop caught, three plates, Ship panel unpaid, paid, assembling, Hull Frame installed. Catch Rush lock was true before and false after installation (read from the attribute; no notice on screen was seen).
Also seen in play: a Rare Vixa as the first encounter, Leave, two misses, then a Moop offered nearby (`play/first_encounter_*`, `leave_no_rush`, `vixa_two_misses`, `after_miss_moop_offered`).
Not achieved: a non-Moop first recruit (the Vixa was missed), trainee reachability, night respawns, reconnect.

568x320, before against after (`ui568/before/`, `ui568/after/`): Menu (was clipped and over Catch; now fits, Catch hidden), Gifts (odds and bottom button were cut; now fit), Quests (lead card was cut; now reads), Codex (chips were truncated; now one line).
667x375 after the first pass: `ui667/` Menu, Gifts, Quests, Codex, Settings fit.
Still wrong at 568x320: "More" chip sits on the Ranks row; Quests reward line ends at "fitted,"; "Any rarity" overflows its chip. **Not re-captured after the fixes**: Aliens, Ship, reveal, Settings, Mail, Ranks, Playtime, How to Play, Friends.

## Checks

`./tools/check.sh` exit 0, "check: all of CI's steps pass"; headless 2082 passed, 0 failed; analyze clean. These are not visual acceptance.

## Needs the owner

1. Whether to close your 19A Play session for a truly controlled performance run.
2. Whether the Zapfinch mesh may be uploaded for the private import trial.
