# Round 14 report, 2026-12-23 (R-ASK-023)

Directive: `docs/production/ROUND_14_DIRECTIVE.md` (the owner's message and the package's START-HERE.md, verbatim).
Media: `docs/production/reviews/r14_media/`. Economy study: `2026-12-23_economy_round14.md`.

## The short version

- The supplied Field UI direction is built into the real game behind one switch, `Flags.FieldHud`, **off by default**. With it off the game is exactly as before (checked in Studio: `after/w1_hud_desktop_FLAG_OFF_unchanged.jpg`, no notice strip, no glow parts, no ship preview exist).
- With it on: a three-button rail (Aliens, Ship, Menu; Menu only on phones), everything else reachable from Menu, one notice strip in place of stacked banners, world labels that keep clear of the interface, clearer Ship rows with cancel and refund amounts, and a catch bar with hatching, an outlined marker, one instruction and a readable hit or miss cue.
- I played it in Studio from a fresh save to a launch and fixed 14 faults that the playthrough turned up (list below).
- Full CI passes: `check: all of CI's steps pass`; 1648 headless tests, 0 failed; `analyze: clean`.
- Nothing was published or uploaded, no production asset was replaced, no live value or product was changed.
- **Not done:** gamepad test, a launch recap card, the alien animation transform and collision checks, a real phone, a real server. Details under "Not tested".

## What was built (all reversible)

| Area | Switch | State |
|---|---|---|
| Field HUD: rail, Menu with badges, objective card, context action | `Flags.FieldHud` | Seen in Studio at desktop, 568×320, 667×375, tablet |
| One notice strip (stable id, text, seconds left; held during catch, reveal, panels, launch, travel) | `Flags.FieldHud` | Seen in Studio |
| World labels tested against HUD, touch controls and the notice; oversized labels hidden | `Flags.FieldHud` | Partly seen in Studio (see unresolved 3) |
| Ship rows: Scrap and materials separate, Paid, Assembling, Cancel order with exact refund | `Flags.FieldHud` | Seen in Studio, clip recorded |
| Codex: World 3 pages, Otis and Frostfang entries, empty and locked pages | none (bug fix) | Seen in Studio |
| Catch bar: hatched zones, outlined marker, instruction, hit and miss cue; reveal keeps the catch in focus | `Flags.FieldHud` | Seen in Studio |
| Ship art prototypes: Icebreaker, Halo Skiff (six steps), Sprout Hopper, built from Parts | `Flags.ShipArt` | Studio preview only; the live ship is untouched |
| Neon Nexus: the city starts dim and each of six modules lights more of it, with a lit walking route | `CityAlive.Blackout` | Six matched frames recorded |
| Otis lamp and luminous screen from existing parts, client only | `CandidateModels.Glow` | Seen up close at night; fails at 40 studs |
| Active-play bonus study, three variants | none (simulation) | No value changed |

## The playthrough (Studio, one client, script-driven walking and real clicks)

Fresh save, World 1, flag on: first screen → walked to the first Moop → catch bar → reveal → "Place it" → Aliens panel → Ship panel → pay, add material, queue, cancel, re-queue → all modules → walked to the ship → Launch (two taps) → launch cinematic → save moved to World 2.

Interruptions tried: a death during a Catch Rush (respawned with the HUD intact and no stale notice), a Peddler arrival (routed to the notice strip), closing panels mid-order.

**Shortcuts I used, each a dev chat command:** `/tutorial 99` (skip the tutorial after the first catch), `/scrap` and `/mats` (pay for modules), `/complete` (finish the remaining assembly timers), `/world 2` and `/world 3` (stage later worlds), `/spawn` (place Otis and Frostfang), `/rush` (start a Catch Rush). Studio skips real teleports, so after the launch the save was on World 2 while the scenery stayed World 1.

**Exact refund check:** module 3 ordered at 45,000 Scrap, cancelled: wallet 13,741 → 58,744 (45,000 back plus 3 Scrap of income in between). Auto-start racing a cancel: module 1 finished while module 2 was queued; module 2 started on its own, its Cancel button went away and it showed Paid. No double charge on repeated clicks.

## Faults found by playing, and what happened to each

| # | Found | Result |
|---|---|---|
| 1 | Notice strip drew over the quest card | Fixed; measured under it (0.197 vs card foot 0.185). `after/w3_notice_under_quest_desktop.jpg` |
| 2 | Cause of 1: interface positions are reported 58 px above where they draw, which also shifted the label test | Fixed (one pixel space for labels, HUD, touch controls) |
| 3 | The label pass tested no labels at all: its tables dropped entries while the labels were alive | Fixed |
| 4 | A huge Peddler or shop label beside the camera | Size rule added (hidden over 16% of screen height) |
| 5 | First two Neon modules lit nothing | Fixed; lit parts now go 404 → 492 → 751 → 1,153 → 1,618 → 2,207 |
| 6 | Halo Skiff vanished against its pad | Hull lightened |
| 7 | Otis's glowing screen was buried inside the mesh | Moved out; glows up close |
| 8 | Hit or miss cue drew under the instruction line | Instruction hides while the cue shows |
| 9 | Catch Rush result shown twice, and "1 catches" | Fixed in code; **not re-seen** |
| 10 | Cancel refund amount hidden below the list | Now on the fixed header line. `after/w3_ship_cancel_amount_shown.jpg` |
| 11 | "Ship complete" headline drew over the open Ship panel | Now waits for the panel to close; **not re-seen** |
| 12 | Quest reward clipped on phones ("+800" read "+80") | Fixed and seen |
| 13 | Quest count clipped at 568×320 ("0/10" reads "0/1", visible in `after/w3_hud_568x320.jpg`) | Fixed in code after that frame; **not re-seen** |
| 14 | Objective card said nothing once the ship was ready | Now "Ship ready! Go launch"; **not re-seen** |

## Before and after

Same save state and spawn camera in each pair (`before/` and `after/`).

| State | Before | After |
|---|---|---|
| World 1 HUD, desktop | `w1_hud_desktop` | `w1_after_first_catch_hud`, `w1_hud_desktop_FLAG_OFF_unchanged` |
| World 1 HUD, 667×375 | `w1_hud_667x375` | `w1_hud_667x375` |
| World 1 fresh save | `w1_fresh_save_667x375` | `w1_fresh_save_first_screen` (desktop; not the same size, an honest mismatch) |
| World 2 HUD, desktop | `w2_hud_desktop` | `w2_hud_desktop` |
| World 3 HUD, desktop | `w3_hud_desktop` | `w3_hud_desktop`, `w3_notice_under_quest_desktop` |
| World 3 HUD, 568×320 | `w3_hud_568x320` | `w3_hud_568x320` |
| World 3 HUD, 667×375 | `w3_hud_667x375` | `w3_hud_667x375_label_leak` (taken before fixes 2 to 4) |
| World 3 HUD, tablet | `w3_hud_tablet` | `w3_hud_tablet` |
| World 3 catch bar | `w3_catchbar_568x320`, `w3_catchbar_miss_568x320` | `w3_catch_bar_hatched`, `w1_first_catch_perfect_cue` |
| World 3 Codex | `w3_codex_failure_after_world3` | `w3_codex_fixed_otis` |
| World 3 Ship panel | `w3_ship` | `w3_ship_paid_assembling`, `w3_ship_cancel_amount_shown` |
| World 3 Menu | `w3_menu` | `w1_menu_667x375` |

Missing pairs: World 2 at 667×375 after, and Frostfang's Codex page after (the before frame exists; the after was checked by tests only).

Other media: `city/` six matched Neon frames; `ships/` five prototype frames; `glow/` three Otis frames; `video/w1_ship_pay_queue_cancel.mp4` and `video/w1_launch.mp4`.

## The Codex failure

The Round 13 "World 3 Codex does not open" was my own test clicking the wrong pixels (captures are 1920 wide, the viewport 1081). Clicked by name it opens. The real defects, reproduced first and then fixed: a dev World 3 place starts a save on World 1 data, so the Codex showed World 1 species in World 3 scenery; and the candidate species had no page entries. Tests cover Otis in World 3, Frostfang in World 2, an empty page, a locked page and that an undiscovered secret is never named.

## Economy study (simulated, nothing changed)

Three variants at a four-hour offline cap and 50%: A no bonus; B current (8 s of crew income per catch, ×1.25 for 90 s); C proposed (4 s, ×1.2 for 60 s). Thirty runs each across three play patterns.

| Continuous play, hours to finish | A | B | C |
|---|---|---|---|
| World 1 | 4.0 | 2.6 | 3.0 |
| World 2 | 5.9 | 3.6 | 4.3 |
| World 3 (costs ×2) | 6.7 | 3.8 | 4.6 |

- The crew boost is on for 99 to 100% of play time in B and C. It is a flat raise, not a reward for a streak. That is a design flaw in both, and shortening it to 60 s does not fix it.
- Offline share for a 30-minute-a-day player falls from about 77% (A) to 66% (B) or 69% (C).
- Neither B nor C meets both targets. My recommendation is to start from C and re-pick the World 3 cost scale with it, but this needs the owner's review of the Round 12 evidence first. Session gaps and full tables are in the economy file.

## Otis glow and instance load

- Up close at night the screen glow reads. At 40 studs Otis is about 27 px tall and the glow is lost in the city's neon. It does not meet "visible at 40 studs". A day frame was not taken.
- 1, 20 and 80 static copies of Otis with glow (1,360 parts, 160 lights at 80): frame time stayed at 16.67 ms (the 60 fps cap), worst frame 18.7 ms, memory +36 MB. This was a render-only test on a fast Mac with no animation and no server records. It says nothing about a phone.

## Not tested

- **Gamepad.** I found no way to send gamepad input from here. Focus restoration is untested.
- **Animation:** independent motion by transforms, collisions and the canopy from both sides were not checked this round. The articulated rig stays the Studio candidate and two-part the fallback, as in Round 13.
- **Launch recap** on the existing transition: not built.
- **Blocked travel:** only Studio's teleport skip was seen, not the failure message.
- **A recorded miss then retry on World 1:** I hit Perfect on the first tap. A miss was seen on World 3.
- **Real device, real server, two clients.** Everything here is Studio on one Mac with the device simulator.
- Items marked "not re-seen" in the fault table.

## Unresolved problems

1. "Catch Rush 0 / 0" chip shows before any catch.
2. "Leaderboard" wraps in the two-column phone menu.
3. The label pass was rebuilt twice; after the last fix I read label states by script (labels over the HUD reported hidden) but did not take a phone frame of it.
4. The Ship panel closed once after a first Pay on World 1. I could not make it happen again.
5. The real ship in the launch looks like a flat slab from below. The prototypes are not wired to it.
6. Many World 3 Codex tiles are placeholder silhouettes.
7. Studio tried by itself to upload texture packs when opening local places and failed with error 429. Nothing of ours requested it and nothing was uploaded.

## Honest design criticism, by player

- **New player.** The first screen is now calm, which is good. But the first alien stands beside a banner post and a lantern, the name, rarity and instruction stack covers it during the catch, and the instruction says "stripes" without saying the gold zone is better.
- **Young, impatient player.** The reveal offers three ways on (two buttons far apart and tap anywhere). Launch needs two taps and the "tap again" hint is a toast that fades fast while the button does not change. One of these will lose them.
- **Collection-game veteran.** The Aliens panel is dense on first open (Release, storage, Fuse, Optimize, Companions, Perks). The boost that is always on will read as fake to this player.
- **Returning player.** Notices no longer pile up, but there is no "while you were away" moment in the new HUD beyond the existing offline card, and no launch recap.
- **Completionist.** Placeholder silhouettes in World 3 undercut the Codex. Per-world launch counts exist but are not shown anywhere new.
- **Small-screen player.** At 568×320 the top stack still takes about 35% of the height, the quest title wraps to two lines, the Menu opens far from its button and the Ship list shows about two and a half rows.
- **Ships.** Icebreaker reads well, Sprout Hopper reads as a rocket, Halo Skiff is the weakest silhouette even after lightening.

## Rollback

- Whole interface: `Flags.FieldHud = false` (already the committed value). Ship prototypes: `Flags.ShipArt = false` (already).
- City dimming: `CityAlive.Blackout`. Otis glow: `CandidateModels.Glow`. Candidate models: `CandidateModels.Enabled`. Active bonus: `ActiveBonus.Enabled`.
- Development values to revert before any release: `CandidateModels.Enabled`, `ActiveBonus.Enabled`, `CityAlive.Blackout`, `Config.OfflineCapSeconds` 14400 → 3600, `Modules.DevScrapScale[3]` 2 → 1.
- Code: `git revert` of the Round 14 commit; Round 13 (`ed5cfd84`) is untouched beneath it.

## Decisions waiting on the owner

1. Turn `FieldHud` on by default for development, or keep it as a trial.
2. Two-part or articulated rig for Otis and Frostfang.
3. Active bonus: A, B, C, or a real streak design.
4. Which ship direction to wire to the live ship.
5. Publishing the private QA experience, and a real phone test.
