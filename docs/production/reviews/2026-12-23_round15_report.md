# Round 15 report, 2026-12-23 (R-ASK-024)

**Read this first: the instructions file was missing.** `~/Downloads/Catch-an-Alien-Round-15.md` did not exist when the round was requested, twice. This round therefore ran from the owner's message alone: a first-time playthrough without shortcuts, fixes for what it found, a persistent record, and this package. If the file holds other work, that work has not been done.

Media: `docs/production/reviews/r15_media/` (`before/`, `after/`, `video/`). The persistent record: `docs/vault/02-how-we-work/Round-Playbook.md`.

## The short version

- I played a fresh save with **no chat commands** from the first screen to the second area: first catch (a miss, then a hit), three wreck plates, the first ship part, four more catches including a Rare, the walk to Starhollow Forest and the first quest claim. About eight minutes of play.
- That found **ten faults** that Round 14's staged saves had hidden. Nine are fixed and seen working in Studio; one is fixed in code and seen at one size only.
- The controller test skipped in Round 14 is done. Result: a controller player could catch, then was **stuck on the reveal card**, and could not collect, build or close a panel. All four now work.
- One of my own changes **broke the whole client** (no interface at all). Found in Studio, fixed, and a lint now guards against it.
- CI passes: `check: all of CI's steps pass`, 1662 headless tests, 0 failed.
- Everything is behind `Flags.FieldHud` (off in the tree). Nothing was published, uploaded or spent.

## How it was played

Studio, one client, the Field UI switched on. Walking was scripted along the game's own waypoint; presses were real clicks and key events by instance path. Catch taps could not be timed by sight through the tools, so they were blind: about half landed, which showed hit, miss and retry honestly but says nothing about how the timing feels in the hand.

## What a first-time player met, and what changed

| # | Found (before frame) | Change | Seen after |
|---|---|---|---|
| 1 | A miss showed "Miss!" while the moving marker had already drifted into the stripes, so the picture contradicted the word (`before/03`) | A tick stays on the bar where the tap landed, red for a miss | Yes (`after/03`) |
| 2 | A near miss showed two messages, "So close!" and "Miss!" (`before/10`) | One message | Yes (`after/03`) |
| 3 | Ship row read "0/3 Wreck Plate, Collect parts" while I held all three (`before/08`) | "Pay, then add your 3", then "You have all 3. Tap Add!" | Yes (`after/08a`, `08b`) |
| 4 | "Walk to the ship" when no ship stands there, only a pad; three instructions in one sentence (`before/07`) | "Go to the landing pad and tap Build to start the Hull Frame." | Yes (text read in play) |
| 5 | Two toasts stacked over the Aliens panel header (`before/12`) | Toasts wait while a panel is open; pickups and "need more Scrap" still show at once | Yes (`after/12`) |
| 6 | Objective card said only "Claim" (`before/16`) | "First Friends done! Tap to claim" | Yes (`after/16`) |
| 7 | After the tutorial nothing said what the ship needs; I stood 13 studs from Glowroot with no pointer (`before/18`) | Card reads "Thrusters: find 4 Glowroot", counts down, and the marker points at the nearest one | Yes (`after/16`; counted 4 to 3 and re-pointed) |
| 8 | Chip "Crew x1.25" beside a Ship panel saying "Crew x1.0" (two different things) | Chip reads "Boost x1.25" | Yes |
| 9 | Controller: stuck on the reveal; A did not Collect, Build or Launch; nothing closed a panel | A or B continues, X places; X or E presses the green button; B closes a panel. Footer names the keys | Yes, by controller key events |
| 10 | Need line lost its last word at 568×320 (`after/16b`) | Text shrinks instead | Yes (`after/16c`) |

Not changed, by choice: the claim still needs a second tap inside Quests; Pay and Add are still two taps. Both are transaction flows and I left them alone.

## The failure I caused

Adding key bindings to the reveal put eight new local variables into a file that was already at Luau's limit of 200 in one scope. Analysis and all tests passed; in Studio the client loaded with no interface at all (`after/00_FOUND...`). Fixed by hanging the new state off the existing module table. `tools/lint_locals.py` now runs in the local `check.sh` and fails when a file passes its recorded ceiling. It is not yet in the GitHub workflow: the push was refused because this login may not edit workflow files, so I left that file alone (one line for the owner to add: `python3 tools/lint_locals.py`). It is a blunt count, not a compiler: the off-line Luau rejects files Studio runs, so it could not be used as the judge.

## Tested, and how

| Check | Result | Where |
|---|---|---|
| Full CI | Passes; 1662 tests, 0 failed, 106 specs | Local |
| New specs | `NotifyHold` (6 cases), `ShipNeed` (7), `ModuleQueue.HeldHint` (4) | Headless |
| Fresh-save playthrough, no shortcuts | Completed to the second area, twice (before and after the fixes) | Studio |
| Controller buttons | A, B, X all do their job | Studio, synthetic key events |
| 568×320 | Need line whole; claim card wraps to two lines and fits | Studio device simulator |
| Flags restored | Both `false` in the tree | Checked after every build |

One shortcut was used, once: `/tutorial 99` in the last session, only to reach the need line quickly for the phone-size frame. No judgment about onboarding rests on that session.

## Not tested

- A real controller. The key events reached the game as keyboard input, so the footer showed the keyboard wording; the controller wording has not been seen.
- Whether a held toast replays after the panel closes. "Hull Frame complete!" did not reappear; it had probably aged past the 20 s limit, but I did not confirm that.
- Flag-off regression in Studio this round (the new code is gated, and CI passes, but I did not open a flag-off place again).
- Past the second area without shortcuts. The next ship part costs 2,000 Scrap and 4 Glowroot; I had the Scrap after eight minutes.
- 667×375 and tablet for the new lines. A real phone. A real server.

## Remaining criticisms (first-time view)

1. **The first alien is hard to see.** A small green Moop beside a green banner post and a lantern, with the avatar standing on it and a label, a "!" sign and a distance arrow stacked above (`before/02`).
2. **The catch screen says the name twice** and the instruction never mentions that gold beats green.
3. **The Ship panel wastes its space.** Two and a half module rows, then a large "Frostbyte, NEXT" card, Star Chart and Optimize, on a player's first open.
4. **The price jump is steep.** Part one costs 60 Scrap, part two 2,000.
5. **A finished ship part can pass without any message** if a panel is open for long (a side effect of fix 5). It deserves its moment when the panel closes.
6. **At 568×320 the Boost chip is cut off** by the tracker column on the right (`after/16c`), and "Catch Rush 0/0" still shows before any catch.
7. **The first hull is a flat teal block** (`after/12b`).
8. **No button hints.** X and E work but the green button does not show which key presses it.
9. **The yellow beam on the landing pad** is wide and opaque and blocks the view near the pad.
10. **Night falls about four minutes in**, which makes the dimmed catch screen very dark.

## My recommendations

1. Send the Round 15 file, or confirm this round covered it.
2. Turn `FieldHud` on by default for development. Two rounds of fixes now sit behind it and the old interface has all ten faults above.
3. Next round, in this order: the first-alien staging (1), a key hint on the action button (8), the Ship panel's first-open layout (3), then the phone chip clash (6).
4. Make "play a fresh save with no commands" a standing step of every round. It took eight minutes and found more than the previous round's whole staged pass.

## Rollback

`Flags.FieldHud = false` (already the committed value) turns off every change in this round except two that are flag-independent and harmless: the new lint and the new string keys. `git revert` of the Round 15 commit removes those too.
