# Round 10 report (R-ASK-019), 2026-12-21

Evidence classes:
- **Blender:** local headless renders.
- **Blind:** an independent reviewer who saw only the plates, the target art and RUBRIC_V5.
- **Studio:** solo play on this Mac.
- **Sim:** `tools/offline_study.py`.

Nothing was uploaded, published or bought. No production asset or live data was changed. There are no real-device or real-server results.

## The best two comparisons

### 1. Otis: supplied model (B) against the r7 candidate (A)

Plates: `media/models-v3/Otis/r10_eval/plate_views.png` (also plate_dark_bright, plate_below_back, plate_face, plate_codex96, plate_distance).

| | A (r7, 2026-12-16) | B (supplied, rig-renamed) |
|---|---:|---:|
| Blind V5 fidelity | **33** | **80** |
| Triangles | 3,972 | 3,938 |
| Materials | 1 | 4 (palette plus 3 glass) |
| Hard failures | 12, including no arms, no dish, no crack, wrong colours, unreadable at play size | none |

- **Strengths:** B has all eight arms, the dish, the dome crack, the star badges, three cyan rear tanks and the lamp, and it reads at play size.
- **Remaining gaps to 95:**
  - the dome is too tall and round, and the body is narrow and spindly where the art is low and wide;
  - the glass reads as dark navy instead of pale translucent;
  - the eyes are white squares, not warm, and the mouth is barely readable at 96 px;
  - the lamp is orange rather than glowing yellow.
- **Rig contract:** the game expects Body plus one `antenna` part (RigsCube). This is met by renaming and parenting only: Mast becomes antenna with the Dish under it, and the other 24 meshes join into Body.
  - Still needed: scale 0.7748, and a new antenna pivot (the mast is at the back right).
  - The eight arms cannot animate one by one under the current rig.
- **Export:** `media/models-v3/Otis/r10_eval/Otis.glb` (sha256 ede7283c…). Untested in Roblox: import, alpha sorting, animation.
- **Recommendation:** adopt B as the Otis candidate. It is a different class of result, the first model in nine rounds to clear 75. Then fix the eyes, glass and proportions once in Blender, before any upload, which needs owner approval.

### 2. Frostfang: supplied head on (e) (B) against (e) (A)

Plates: `media/models-v3/Frostfang/r10_head/plate_views.png` (also plate_face, plate_codex96, plate_distance).

| | A (e) | B (e body, mane and tail + supplied head) |
|---|---:|---:|
| Blind V5 fidelity | **62** (earlier reviewers: 74, 76, 78) | **66** |
| Triangles | 3,550 | 3,539 (body 1,555, head 1,984 including IceCollar) |
| Materials | 1 | 2 |

- **What improved:** in B the face, brows, eyes, pink ears and long cream sabres are crisp.
- **Hard failures in B:**
  - a flat white slab on the crown;
  - loose white shards at the cheeks;
  - an empty jaw void between the tusks;
  - the smooth head looks like a different style from the voxel body.
- **Both A and B:** the three-quarter view is still a striped box.
- **My reading of the plates:** that box is (e)'s hull body and mane block, not the head. So no head swap can fix it, which also explains why five head methods all stalled.
- **Recommendation:**
  - Keep (e) as the baseline. B is a small gain with new hard failures.
  - Ask for the same whole-character 3D reconstruction that worked for Otis: body, mane, tail and head as one study.
  - Stop head-only work on Frostfang. That is my one correction for this round, so per the directive I made no further variants.

The earlier tests are recorded accurately in the method study:
- the sculpt plan (h) was not run as specified (no Blender, skull at 1x);
- the 6k build (i) changed several variables at once;
- neither identified a single cause.

## Offline progression (sim; no live change)

Full tables: `docs/production/reviews/2026-12-21_offline_study.md`.

- **The live 1 h cap fails casual players.**
  - At 30 min a day: World 1 in 5.0 days, World 2 in 6.3 days.
  - At 15 min a day, and for the returner: World 3 is never reached within 21 days.
- **6 h, 8 h and the tiered rule (4 h at 100% then 4 h at 50%) overshoot.** At 30 min a day, World 3 takes 0.7 to 1.7 days, and offline Scrap becomes 78 to 97% of all income for short-session players. Logging in would matter more than playing.
- **World 3 is short because of its costs.**
  - World 3 time scales almost linearly with its Scrap prices.
  - Income grows inside World 3 from 7.0k to 16.8k a minute, against 5.2k to 7.0k in World 2.
  - Resetting carried-over income leaves the carry ratio the same as World 2, so the carry is not the cause.
  - Assembly timers barely matter: four times longer changes 218 minutes to 225.
  - Fewer species barely matter: 246 minutes.
  - Field Notes are not simulated, so their effect is untested.
- **Recommendation (not applied; owner decision):**
  - `Config.OfflineCapSeconds = 14400` (4 h) at 0.5;
  - World 3 module Scrap at 400,000 / 800,000 / 1,200,000 / 1,600,000 / 2,000,000.
  - The results with that setting:

    | Player | World 1 | World 2 | World 3 |
    |---|---|---|---|
    | 30 min a day | 3.0 days | 3.0 days | 3.8 days |
    | 60 min a day | 2.0 days | 2.0 days | 3.0 days |
    | Continuous | 241 min | 343 min | 411 min (6.9 h) |

    This meets the 2–3 / 3–4 / 4–5 day targets for the 30-minute player.
- **The 15-minute target can't be met.** World 1 needs about 95 active minutes under any cap (5.6 days at 4 h), so that target only works for a 30-minute player.
- **Risks:**
  - the times are an economy floor, since Field Notes and search time are not modelled;
  - the spread is wide for 15 minutes a day;
  - with a 4 h cap, the 15-minute and 3 × 10-minute players spend 13–15 active minutes waiting on an assembly with the next module already affordable. That is a mild forced wait to watch.

## Ship celebrations (Studio)

**Fixes:**

| Problem found | Fix |
|---|---|
| The trail was invisible on the first launch: one flat ribbon, edge-on to the launch camera | A second ribbon at 90°. Visible from every side at high graphics, day and night (`r10_media/10`–`14`) |
| The fanfare fired at lift-off, during the camera's glide from behind the avatar | The fanfare now fires when the launch camera settles (`CameraDirector.FollowShip` onSettled → `WardrobeFx.CameraReady`). Fallback `Wardrobe.BurstFallbackSeconds` (2.0 s) if the signal never comes. With no camera move it fires at once |
| Every trail washed to white on a bright sky | `TrailLightScale` 0.35. The colours now read in daylight (`r10_media/11`); at night they still glow (`13`) |
| The fanfare and spark particles were specks at the camera's 60 studs | `BurstSizeScale` 2.5 and `TrailSparkSizeScale` 2. They read day and night, and at graphics quality 3 (`12`–`14`) |

**Verified:**
- all 6 trails and 5 fanfares are visible against the bright day and dark night of World 1, on moving test rigs built from the shipped style data;
- the timing logic compiles and the strict analysis is clean.

**Not verified:**
- that the burst lands on screen in a real launch: the MCP video is 1072×544, and stills arrive about 4 s late;
- that the yellow column in earlier launch videos is the trail: it is a fixed world beam on the empty ship pad (`09`), so my round 10 note that "trail visible on video" was wrong;
- the bonus set trails (two items, set-only), which were not purchasable alone.

**Rest of the sequence:**
- **Sound:** the launch stinger (`Sounds.Launch`, reserved id 12222065) and the launch music cue.
- **Camera:** glide, then a side shot, following the ship.
- **Next-world reveal:** "Next stop: <world>" over black, then "NOW ARRIVING" on arrival.
- **Skip:** the "SHIP COMPLETE!" card can be skipped by tap or key, and Skip Cinematics shortens it. The lift and fade (about 4 s plus the fade) cannot be skipped.
- **Statistics:** none exist anywhere in the sequence. Recommendation: a one-line stats card on the black screen (aliens caught, time on world, modules), and tap-to-skip on the lift after a player's first launch.

## QA environment

- Unchanged: there is no record that the owner has published the separate QA experience, so per CLAUDE_TASK.md no cloud test was run.
- Studio Clients and Servers still needs the owner's click.

## Recommendation per alien

- **Otis:** adopt the supplied model as the candidate. One Blender pass for eyes, glass and width, then the owner's upload decision.
- **Frostfang:** keep (e). Request a whole-body reconstruction, since the head was never the boxy part.
