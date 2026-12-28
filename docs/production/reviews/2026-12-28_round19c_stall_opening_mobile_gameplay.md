# Round 19C: stall, opening, phone interface, gameplay check, Stream Bend proposals (R-ASK-037)

Owner build: `build/owner_r19c_default.rbxl` (original Zapfinch active, nothing uploaded or published). Evidence: `r19c_media/closeout4/`. All input was sent by script through the Studio tools at simulated phone sizes. No physical device, no human player, no second player. `./tools/check.sh` passes (2,106 tests), which says nothing about looks.

## 1. The 1.7-second stall: cause found, fixed, mostly confirmed

It was a real gameplay stall, not a tool artefact, and it was not the glade. **Correction:** earlier reviews tied it to the glade only because the camera happened to be there when night fell.

Cause: `LightingDirector` started one tween for each of the 12,550 ground parts in the same frame at every dusk and dawn. Replaced by one loop that recolours at most 500 parts a frame in four passes (`Shared/GroundFade`, numbers in `data/Lighting`). Colours, detail and budgets are unchanged.

| Reading | Before | After |
|---|---|---|
| Forced dusk or dawn, worst frame | 1,535 to 1,702 ms | 150 ms |
| Natural dusk, run 1 | 1,851 ms | 844 ms |
| Natural dusk / dawn, run 2 | not measured | 120 / 124 ms |

Split tests that single it out: the clock change alone still stalled (1,740 and 1,618 ms); 12,550 plain colour writes took 69 ms; the tweens started together took 1,535 ms.

Not settled: the 844 ms run. This Mac was swapping and nearly out of disk, and other random hitches line up with that, but the cause of that one frame is not proven. Later sessions also logged isolated frames of 0.3 to 1.1 s, some while Blender was rendering beside Studio; they are not usable as performance readings. Raw numbers: `perf/raw.txt`. Recorder: `tools/studio/stall_recorder.luau`.

## 2. Opening

The leaf in front of Moop is gone from the shot. Recorded from fresh starts (`cinematic/`, a frame sheet beside each video): normal at 568x320 and 667x375, Reduced Motion (667), Skip (568), the avatar replaced while loading (568), and the final build (`normal_12_phone568_final_owner_build`). Each played to the hand-over. Three takes were meant as Skip takes but the scripted tap missed the button; they are kept under names that say so.

Left: a pink blossom tree crosses the lens for under half a second in the descent. After the hand-over, in normal play, a leaf still covers part of Moop (`ui667/objective_reason_shown.jpg`).

## 3. Phone interface, 568x320 and 667x375

| Fault | State | Evidence |
|---|---|---|
| Reveal pedestal touching its text | Fixed, both sizes. The text then touched the reward chips: moved | `ui667/reveal_final.jpg`; `ui568/reveal_pedestal_and_chips_clear.jpg` is from before the last few pixels of chip trimming, which were only seen at 667 |
| Menu fifth row overlap | Fixed, both sizes: the list shows whole rows | `ui568/menu_fixed.jpg`, `ui667/menu.jpg` |
| Objective card clipping | Fixed for every line seen, both sizes | `ui568/objective_*.jpg`, `ui667/objective_*.jpg` |

Found on the way and fixed: Ship list left a blank area while a part was building (both sizes); a notice covered the corner of the objective card (checked at 568); "Catch 3 more aliens" never counted down (checked at 667). Not captured: the shortened "Catch ... by the wreck" line at 568.

## 4. Gameplay

Fresh saves, no passes, no developer commands.

- **Full run (667):** one continuous session. Moop caught at 55 s, three plates, 60 Scrap, Hull Frame installed at 256 s (1/5), then on past the trainee and further catches.
- **Other first recruit (568):** Pip first, missed once, caught at 76 s; repair installed by about 170 s.
- **Missed catches:** each miss widens the target; after three the alien runs off. Works.
- **Trainee:** Pip reached by plain walking and caught.
- **Catch Rush:** locked before the first repair, open after it, in both runs checked.
- **Night:** three nights followed at 15-second intervals: 50 to 53 aliens standing, night species arrive and leave, others turn over (`play/spawn_census_3_nights.txt`).

Camera faults found and fixed: it went inside the burrow mounds, and inside or behind the crashed hull at the repair spot, which hid the avatar. Two attempts at the hull failed first and are kept as `play/FAILED_*`. Final: `ui667/ship_prompt_avatar_visible.jpg`. That last rule was seen on screen at 667 only. The catch view between two burrows is still tight.

**Owner decision, Catch Rush notice.** A live round at about 28 minutes showed no banner, because event banners are held until the tutorial ends (an earlier approved rule). So a player can be allowed in and never be told, and the "locked" message can never appear. Not changed.

Separate checklist for what needs two players or a real phone: `2026-12-28_multiplayer_and_device_checklist.md`.

## 5. Stream Bend: three proposals, nothing changed in the game

The generator was run with the terrain changed in memory only. **The pictures in `streambend/` are offline renders, not gameplay**; the framing matches the Studio approach shot, the stone colours do not.

Finding: from the path, the side walls are the second problem. The first is a 10-stud grassy knoll in front that hides the lower half of the fall.

| | Ground parts (cap 13,600) | Textures (cap 32,000) | Effect |
|---|---|---|---|
| Now | 13,518 | 31,863 | Top half of a narrow sheet |
| A. Lower the knoll to path height | 13,511 | 31,811 | Whole fall and pool visible; walls as they are |
| B. A, and step the walls back as mossy banks | 13,544 | 31,854 | Opens toward the viewer, close to the concept |
| C. B, and widen the fall from 12 to 18 studs | 13,541 | 31,823 | Widest; the closest match to the study |

All three stay under the caps and pass the generator's own checks for walking routes and traps. B and C use 26 and 23 more ground parts than today.

Recommendation: **C**, with A as a safe first step. Before B or C is built: the two tall marker pillars and some wall ribs lose the rock they stand on and need moving; in C the frame, foam and left marker need refitting to the new width and a thin leftover wall column must go. None of the three has been seen in Studio.

## 6. Outstanding

1. The one 844 ms dusk frame after the fix; needs a run on a Mac with free disk and memory.
2. Owner decisions: Catch Rush notice; Stream Bend A, B or C; Zapfinch (under external review).
3. The multiplayer and device checklist.
4. Blossom tree in the descent; leaf by Moop after the hand-over; tight catch view between burrows.
5. The hull camera at 568, and the shortened objective line at 568, not captured on the final build.
