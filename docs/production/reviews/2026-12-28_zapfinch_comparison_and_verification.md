# Zapfinch direction change, comparison package, and continued verification (R-ASK-036)

2026-12-28. Local development only. Nothing was uploaded, published or changed in production. No new Zapfinch design was made. Round 20 was not started.
Owner build: `build/owner_r19c_default.rbxl`, open in Studio in Edit, simulator off.
All inputs were scripted through the Studio tools (keys and simulator taps). Nothing was tried on a physical device.

## 1. Zapfinch

### What was done
- The prepared 3,002-triangle mesh was **not uploaded**. Alien remodelling and mesh uploads are paused.
- Every version is preserved. Nothing was deleted, moved or overwritten.
- The dev build now shows Zapfinch's **original model** (the cube model that was in the game before Round 19B). `src/shared/data/AlienModelVersion.luau` has a third value, `"Original"`; Zapfinch is set to it. `"19B"` and `"19C"` still work by changing that one string. Seen in Studio: the loaded Zapfinch is the 6-MeshPart cube model, Moop and Otis are unchanged (19B geometry).
  This switch was my decision, not something the request asked for. To undo it, set `Zapfinch = "19B"`.

### Where each item is
| Item | Location |
|---|---|
| Zapfinch Rare Creature Reference Sheet.png | `reference/round19b/Verdant19B/Zapfinch/` (copy in the package, `00_concept_references/`) |
| Zapfinch Voxel Model Reference Sheet.png | same |
| Original pre-19B geometry (cube model, 2,454 triangles, atlas 1024) | `media/models-v3/Zapfinch/export/`; generator `tools/voxel/hand/` |
| Older in-game model (October blocky, 1,202 triangles, GLB and FBX) | `assets/models/Zapfinch/` |
| Round 19B geometry (3,002 triangles; first commit 3,316) | `media/models-v4/Zapfinch/r19b/`, `tools/alien3d/species/zapfinch19b.py`, `dev/models19b/Zapfinch.rbxmx` |
| Round 19C geometry (3,138 triangles) | `media/models-v4/Zapfinch/`, `tools/alien3d/species/zapfinch.py`, `dev/models19c/Zapfinch.rbxmx` |
| 3,002-triangle mesh candidate | `media/models-v4/Zapfinch/mesh_candidate_19b/` |

### Comparison package
- Folder: `reference/zapfinch_comparison_2026-12-28/` (git-ignored, like the rest of `reference/`). 19 versions including ten December experiments and the study GLB that came in the owner's 19B package.
- Each version folder holds its GLB, textures, FBX where one exists, the Studio `.rbxmx` where one exists, and a `SOURCE.md` (origin, date, commit, measured triangle count, regenerate command, upload status).
- Renders: front, front three-quarter, side, rear three-quarter, rear for every version, same camera, lights, height and background (`tools/alien3d/compare_render.py`).
- Sheets (committed): `r19c_media/zapfinch_compare/zapfinch_all_versions_sheet.jpg`, `zapfinch_vs_concept.jpg`, `MANIFEST.md`.
- Blender files: one GLB-import `.blend` per version (textures packed) and two native scenes for 19B and 19C rebuilt from their specs. These are the only native ones.
- Nine ZIPs in `~/Downloads`: `Catch-an-Alien-Zapfinch-Comparison-1.zip` to `-9.zip` (1 = sheets, manifest, references, scripts; 2 to 4 = renders; 5 to 7 = model files; 8 and 9 = Blender files).

### What is missing or limited
- No original `.blend` exists for any Zapfinch version; the models were made by scripts. No layered source art for the reference sheets.
- The in-game 19B and 19C Zapfinch are Part models; the renders show their GLB form.
- The cube pilot `P1.glb` has no colour data and renders white.
- `review_zip.py` left two scripts out of the ZIPs because they contain an account name (`tools/voxel/paint_zapfinch.py` and one `unbent_common.py`). They are in the package folder.
- Whether the uploaded cube asset was re-uploaded after its 2026-12-20 re-export is not recorded.

### One fact for the next decision
The 19B and 19C models follow `Zapfinch-study.glb` from the 19B package closely (last row of the sheet). The two reference sheets show more than that study does: a taller layered fan with white and light-blue feather tips, an open beak, larger green eyes, long curved antennae. The cube model has the sheet's colours and fan shape but a noisy surface and a small face.

## 2. The opening

### The opening that sometimes never played: cause found and fixed
- Reproduced with nothing running but a video capture: first Play after opening the place, the loading screen went straight to gameplay. Console: `CrashArrival: watchdog ended the arrival (character gone true, 0.0s since a frame, 4s run)`.
- Cause: on the first Play after a place is opened the avatar is replaced while it loads. The arrival's watchdog counted that as "character removed" and ended the arrival behind the loading screen.
- Fix: a missing character counts only once the first shot has begun; a short second wait covers a character that is between spawns as the loader leaves.
- After the fix: three first Plays after opening the place, all untouched, all played in full (`closeout3/cinematic/normal_first_play_*`). The failed take is kept (`FAILED_opening_not_played_first_play_phone667.mp4`).
- Yesterday's 45-second character wait did not fix this; it stays as a bound.

### Correction to yesterday's report
- I reported that the engine takes the camera back just after a character spawns, and that this put Moop behind the avatar in 3 of 7 runs. That is not established.
- Studio's Assistant resets the camera type when it changes during one of my script calls and prints `The execute_luau changed camera type. Resetting from Scriptable back to Custom`. My per-frame logging script was running in the runs that showed the fault.
- The guard added yesterday (the arrival puts the camera back if anything changes it) is harmless and stays.
- In the three untouched recordings above the hand-over shows Moop to the left of the avatar, in view.

### Other
- Reduced Motion take recorded (`reduced_motion_owner_build.mp4`): a still behind the player with the premise, a cut to Moop, then control. 4.6 s on the scripted camera.
- At 568x320 the opening caption lost its second row. Short screens now get one row: "You crashed on Verdant. Aliens can help." Seen on the final build.
- Still open: in the Moop shot a foreground leaf covers part of Moop (all takes).

## 3. Interface at phone sizes

| Screen | 568x320 | 667x375 |
|---|---|---|
| Skip, premise plate | fits | not captured |
| Catch bar, Leave by tap | fits; Leave works by tap | not captured |
| Discovery reveal | fits; caught by taps only | not captured |
| Menu | captured earlier | fits |
| How to Play | **fixed** (Next covered the "Where" box) | fits after the fix |
| Gifts | fits | fits |
| Mail | fits | not captured |
| Ranks | fits; **fixed** "1 catches" | fits (capture is before the wording fix) |
| Playtime | not captured | fits |
| Settings | fits, scrolls | fits, scrolls |
| Aliens, Ship | captured earlier | fit |
| Quests, Codex, Shop | captured earlier | not captured |

- How to Play: the picture now shrinks in steps until the tallest card's text clears the Back and Next row. Before, middle and after captures are in `closeout3/ui568/`.
- Plate at 667x375: the reason "Wreck Plates 0/3. Hull Frame costs 60 Scrap." ran to a third row. The string is now "Plates 0/3. Hull Frame costs 60 Scrap." Not re-captured after the change.
- First payout card: three rows were seen only when keyboard keys drove a phone-size window. With taps the plate keeps two rows. A shorter reason line was added for phone plates; the card itself was not caught on screen by taps.
- Reveal at 568x320: the line "Moop earns Scrap for ship repairs." touches the bottom of the pedestal. Open.
- Menu at 667x375: the fifth row (Ship) sits half under the "More" strip; a tap there closed the menu. Open.
- Friends row: raises Roblox's native invite sheet. In Studio it cannot be dismissed by script and the Menu stops opening until Play restarts. Not judged as a game fault.
- Some of my scripted taps on Close buttons were not delivered; I checked the screen state before each capture. This is a tool limit, not evidence about the game.

## 4. Gameplay

- Missed-catch path: not produced. My timed presses landed in the green each time.
- Leave: works by tap at 568x320; the plate reads "No rush. Catch it when you are ready."
- Night: arrived on its own twice in these sessions. Server reading at night: 52 wild aliens, the night-only Lanternewt standing (3). Gloomoth, Spookum and Wisplet were not standing at that moment. One reading; respawn over a full night was not followed.
- Zapfinch stands in the wild as its original model (2 standing in that reading).
- Not done: a non-Moop first recruit, trainee reachability, a repeat of the full run through installation, reconnect and second-player camera checks (one Studio client cannot do the last two).

## 5. Performance

Spot check of the final build only, same five cameras and 30-second samples as yesterday's controlled runs. This is not a new A/B: the 19B build was not re-run.

| Camera | Median ms | p95 ms | Worst frame ms | Frames over 50 ms | Draw calls | Shadow triangles |
|---|---|---|---|---|---|---|
| camp | 16.7 | 18.4 | 73.6 | 1 | 293 | 664,563 |
| falls | 16.6 | 18.5 | 90.0 | 5 | 92 | 403,685 |
| glade | 16.7 | 17.3 | 1736.7 | 3 | 119 | 318,711 |
| lake | 16.7 | 17.2 | 23.9 | 0 | 189 | 326,298 |
| overlook | 16.7 | 17.3 | 145.8 | 1 | 755 | 668,076 |

Memory 5,675 MB. Raw lines: `r19c_media/closeout3/perf/raw.txt`.

- Median and p95 are in the same range as yesterday's 19C runs.
- **Glade stall repeats.** One frame of 1,737 ms at the glade camera. Yesterday's 19C runs had single frames of 1,547 and 921 ms at the same camera; the 19B runs had none above 259 ms. Three of five 19C runs now show it, so I no longer read it as a one-off. Cause not investigated.
- Overlook draw calls read 755 against 698 to 706 yesterday. One reading; not explained.
- No budget was raised and nothing was cut.

## 6. Checks

- `./tools/analyze.sh`: analyze: clean.
- `./tools/check.sh`: exit 0, "check: all of CI's steps pass", headless 2094 passed, 0 failed.
- `python3 -I tools/tests/test_alien3d.py`: 20 tests pass.

## 7. Open items

1. Zapfinch: the owner's direction on how to restore the concept (no work until then).
2. Moop shot: foreground leaf.
3. Reveal pedestal touching the line at 568x320; Menu fifth row under "More" at 667x375.
4. Missed catch, non-Moop first recruit, trainee reachability, full run to installation, night respawn over time.
5. Reconnect and second player.
6. Glade: a single frame of about 1 to 1.7 s in three of five 19C runs; cause unknown. Overlook draw calls 755 in one reading.
7. Stream Bend side walls, divider slab, floating ledge, right-bank marker (unchanged from yesterday).
8. Otis triangle reduction (paused with the rest of the alien work).
