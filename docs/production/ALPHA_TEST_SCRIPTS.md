# Private alpha test scripts (Round 16, 2026-12-23)

Where each can run: **Studio** = Studio today (single client, or Test tab > Clients and Servers local test); **QA** = needs the published private QA experience (owner publishes first). Do not buy anything with real Robux anywhere. Results go in the table at the end of each script.

Common setup: owner account in QA has dev commands (`/scrap`, `/world`, `/receipt`, ...); testers do not. Field HUD is on in QA builds. A second tester account should own no passes.

## 1. Real mobile performance (QA, phone required)

Update Round 17: `/perf` now also starts in a QA build (`PerfProbe.luau:53`) and answers developer ids only; the Roblox built-in stats work for any tester.

Device classes: (A) low-end: 3 GB RAM or less, an older iPhone SE / budget Android; (B) mid: iPhone 11 to 13 class or mid Android; (C) tablet: any iPad.
Targets: median frame under 33 ms (30 fps) on A, under 22 ms on B and C; 95th percentile under 50 ms; no frame over 100 ms while catching; the game does not crash or reload in 15 minutes; memory stays under the device's limit (no "out of memory" kick).

Steps:
1. Join QA World 1 on the phone. In the Roblox menu > Settings > turn on Performance Stats (FPS, memory, ping) overlay.
2. Stand in the camp for 60 s. Note FPS and memory.
3. Walk through Meadow, Forest and Cave for 3 min. Note the lowest FPS and where.
4. Do 5 catches (capture bar). Note FPS during the bar and the reveal.
5. Open Shop, Index, Ship panels; note any stutter.
6. Rotate the phone (if supported), lock and unlock the screen, return to the game.
7. Optional Studio baseline on the Mac: `/perf 30` in Studio chat prints p50, p95, p99 and slow-frame count (slow = over 33 ms; default 10 s, max 60 s). Compare phone to this.
Expected: targets above; the HUD readable at 568x320 (no clipped Boost chip); every button at least thumb size.

| Device | OS | Camp FPS | Walk min FPS | Catch FPS | Memory | Crash? | Pass/Fail |
|---|---|---|---|---|---|---|---|

## 2. Two-player interactions (Studio local test, then QA)

Studio: Test tab > Clients and Servers > 2 players. QA: two accounts on two devices.
1. Both join World 1. Expected: each sees the other's character and each has an independent profile.
2. Both stand near one wild alien. Player A starts the catch; B tries to catch the same alien. Expected: the server allows one catch; the other gets a clear "already being caught" or the alien disappears; no duplicate alien or double Scrap.
3. Both collect the same node at once. Expected: one wins, the other sees it gone; Scrap counts match the server.
4. A sends a visit (`/visit`) or opens the Mail; B receives it. Expected: the item arrives once.
5. Check the leaderboard shows both after catches (`/lb flush` as owner).
Pass if no duplicate rewards, no desync of alien state, no errors in the output.

| Step | Result | Notes |
|---|---|---|

## 3. Saving and rejoining (Studio memory only; real saves need QA)

Studio saves go to memory unless Studio API access is on for a published place; use QA for real saves.
1. Play 5 minutes: catch 3 aliens, spend some Scrap, note Scrap and alien count.
2. Leave through the Roblox menu > Leave. Rejoin within 1 minute. Expected: Scrap and aliens match; the session lock is released by the leave save (the profile loads, no "data locked" wait beyond a few seconds).
3. Leave mid-catch (capture bar open). Rejoin. Expected: no Scrap lost beyond the unfinished catch; no alien duplicated; no half-state.
4. Join the same account from two devices at once. Expected: the second join waits or kicks per the session lock; no two sessions write the profile.
5. Force-quit the app (phone) mid-play, rejoin after 1 and after 5 minutes. Expected: last autosave is present (autosave every `Config.AutosaveSeconds`); the lock expires and the profile loads.
6. Rejoin and check the offline gain (dev cap 4 h at 50% in this build; release value 1 h).

| Step | Expected | Actual | Pass/Fail |
|---|---|---|---|

## 4. Cross-world travel (QA only; Studio cannot teleport)

Needs the four QA places named `QA World 0..3`.
1. From World 1, complete the ship (owner: `/complete`) and launch. Expected: arrival in QA World 2 (not production), arrival title plays, profile intact.
2. Check the place id with the owner command or the Studio client console: `game.PlaceId` is a QA place, not 93842567264184 or 112829778258240.
3. Fly back home (World 0), then to World 3. Expected: world content matches.
4. Make a teleport fail (rename a place temporarily or use a world with no place): Expected: a toast, the player stays, no lost progress (Launch `TeleportInitFailed` handler).
5. Visit a friend's home (`/visit`). Expected: reserved server of the QA home place.

| Route | Expected place | Actual place id | Profile OK | Pass/Fail |
|---|---|---|---|---|

## 5. Multiplayer Catch Rush (QA, 2+ players; Studio partly)

Rounds start every 600 s of the wall clock for 90 s; warning chip 30 s before (`data/CatchRush.luau`). Owner can force with `/rush [end | in N]`.
1. Two players join the same server. Owner types `/rush in 20`. Expected: the countdown chip appears for both.
2. A catches 3, B catches 1 during the round. Expected: ranks and rewards: rank 1 500 Scrap and 1 spin, rank 2 300, rank 3 200; equal catches rank the one who got there first.
3. A third player with 0 catches gets nothing. A fourth with 1 catch past rank 3 gets Participation 50.
4. A player leaves mid-round: Expected: paid into the inbox, collected on next join (RewardInbox).
5. Run again with `/rush end` mid-round: Expected: settles once, no double pay.

| Player | Catches | Expected reward | Actual | Pass/Fail |
|---|---|---|---|---|

## 6. Server shutdown (QA only; Studio only partially)

BindToClose (`PlayerData.luau:634`): marks shutdown, saves every player (25 s deadline), waits for in-flight loads; Catch Rush settles early and writes away players to the inbox.
Trigger (menu names may differ slightly, check on screen): Creator Hub > the QA experience > Analytics or Servers > Live Servers > pick the server > Shut down; or Creator Hub > the experience > Configure > Servers > shut down all servers (Roblox also offers this when publishing an update). Studio alone cannot test saves at shutdown.
1. Join QA, catch 2 aliens and earn Scrap, with a second player also playing.
2. Start a Catch Rush round with `/rush in 5`; shut the server down mid-round.
3. Rejoin both accounts. Expected: both profiles show the last Scrap and aliens; Rush reward appears in the inbox or paid once (Participation if play under 30 s, else by rank).
4. Check the output log for "released" and no `UpdateAsync` errors.

| Step | Expected | Actual | Pass/Fail |
|---|---|---|---|

## 7. Purchase receipt recovery with test data only (Studio, plus QA with `/receipt`)

Never spend Robux. QA refuses real prompts (Monetization.luau:700), so Robux receipts cannot be generated there at all, which is correct.
What can be exercised:
- Headless: `./tools/test.sh` runs `tests/ReceiptMath.spec.luau`, `ProductPolicy.spec.luau`, `ShelfMath.spec.luau`, `RushPayKey.spec.luau` (the pure decisions).
- Studio or QA (owner account): `/receipt <itemId> [first|dup|retry|partial|leave|dupretry|dupleave|duppartial]` runs a fake receipt through the real ProcessReceipt handler (`Dev.luau` receiptSim). Use `ScannerPulse1` or `SpeedBurstx5`.
 1. `/receipt SpeedBurstx5 first`: expected PurchaseGranted, gear added once.
 2. `/receipt SpeedBurstx5 dup`: same PurchaseId again: expected granted without granting twice.
 3. `retry`: the first answer NotProcessedYet then the repeat grants once.
 4. `partial`: a part is refused (full cap): expected owed and delivered later (deliverPending).
 5. `leave`: the buyer leaves mid-grant; on rejoin the same receipt grants once.
- `/buy <itemId>`: grants as if a receipt arrived, for UI checks.
Cannot be tested without real Robux and must not be done: a real developer-product purchase, a real game-pass purchase, a refund, Roblox's own re-delivery of an unprocessed receipt after server restart, price display from Roblox, Premium payouts. Studio's own "test purchase" prompt is simulated and not representative; do not use a production product id for it in a published place.

| Command | Expected | Actual | Pass/Fail |
|---|---|---|---|

## 8. Controller accessibility (Studio with a controller; real controller is the owner's)

Bindings (`init.client.luau:2365-2384`, `CaptureBar.luau:813`, `Reveal.luau:472-479`): A / Space = catch and reveal confirm; X / E = action; B = close panel (and reveal dismiss); Return also confirms reveal.
1. Plug a controller into the Mac, Studio Play. Walk with the left stick; camera with the right.
2. Near a node or station press X. Expected: the action fires; the key hint matches the controller glyph where shown.
3. Start a catch; press A on the bar. Expected: the same as Space.
4. On the reveal card press A (confirm), then trigger another reveal and press B. Expected: dismiss.
5. Open Shop/Index/Ship; navigate with the D-pad or stick; press B to close. Expected: close from every panel; focus never lost; no silent button.
6. Open a panel and press X: should not fire the world action behind it.
Pass if every flow is completed without keyboard or mouse.

| Flow | Button | Expected | Actual | Pass/Fail |
|---|---|---|---|---|


---

# Round 17 short checklists (2026-12-24)

Each item: action, expected result, pass/fail box. Run in the published private QA experience unless marked Studio. Write notes in the margin of your copy, or send them in chat. Never buy anything. Sections 1 to 8 above stay as the long scripts.

## 9. Ten-minute phone test

Use a phone with Roblox installed and the QA experience open. Turn on the Roblox Performance Stats overlay first (menu, Settings). Time with a clock.

| Min | Action | Expected | Pass | Fail |
|---|---|---|---|---|
| 0:00 | Join QA World 1. Do not touch anything for 20 s | A guide alien is on screen; one clear goal line; the game does not freeze. Write down the first FPS | [ ] | [ ] |
| 0:30 | Walk with the thumb stick, turn the camera | Movement smooth; stick does not drift; no button is under your thumb by accident | [ ] | [ ] |
| 1:30 | Catch your first alien (tap, timing bar) | Bar readable; one tap = one result; hit, miss and perfect each give a clear cue | [ ] | [ ] |
| 3:00 | Finish the first crew step | You can tell what changed and what to do next | [ ] | [ ] |
| 4:00 | Open Ship, Shop, Aliens, close each | Text not cut off or touching edges; every button thumb-sized; close works by the X and by tapping outside | [ ] | [ ] |
| 5:00 | Open Gifts (spin wheel) | Numbers and labels visible; odds readable | [ ] | [ ] |
| 6:00 | Walk to another area. Note lowest FPS and where | Over 20 FPS on a low-end phone, over 30 on a mid phone | [ ] | [ ] |
| 7:00 | Rotate the phone, lock the screen 10 s, unlock | The game returns; no crash; HUD fits | [ ] | [ ] |
| 8:00 | Catch 2 more. Watch for heat, stutter, battery drop | No freeze over 1 s | [ ] | [ ] |
| 9:00 | Leave through the menu, rejoin | Scrap and aliens as you left them | [ ] | [ ] |
| 10:00 | Stop. Write down | Device and OS; lowest and typical FPS; any stutter spot; any button that missed your thumb; any unreadable text; any moment you did not know what to do; did sound work | [ ] | [ ] |

## 10. Controller checklist

Plug in or pair a controller, then press any button so Roblox switches to gamepad mode. Studio or QA.

| Action | Expected | Pass | Fail |
|---|---|---|---|
| Move with the left stick, look with the right | Both work; no drift | [ ] | [ ] |
| Walk to a Scrap node or station, press X | The action runs; the prompt shows the controller glyph, not a key letter | [ ] | [ ] |
| Start a catch, press A when the marker is in the zone | Same result as Space or a tap | [ ] | [ ] |
| Catch bar: press A with no target, then at the wrong moment | Clear miss cue; no crash | [ ] | [ ] |
| Reveal card: A confirms; trigger another, B dismisses | Both work; focus not lost | [ ] | [ ] |
| Press X to open the Ship panel | Panel opens; one control is highlighted | [ ] | [ ] |
| Move the highlight with the D-pad and stick | It moves to each row and button; no dead end | [ ] | [ ] |
| Press B to close the Ship panel | Panel closes; **focus returns** to where it was (not empty) | [ ] | [ ] |
| Repeat open and close for Shop, Aliens, Gifts, Settings | Each opens, navigates, closes with B | [ ] | [ ] |
| With a panel open, press X | The world action behind the panel does not fire | [ ] | [ ] |
| Look for a button you cannot reach or a silent button | None | [ ] | [ ] |

Write down: controller model, any screen where focus was lost, any prompt that showed a key letter.

## 11. Two-player checklist

Two accounts on two devices (or Studio Test, Clients and Servers, 2 players). Account B owns no passes. Owner account types `/rush` commands.

| Action | Expected | Pass | Fail |
|---|---|---|---|
| A and B join QA World 1 | Each sees the other; separate profiles | [ ] | [ ] |
| Both go near one wild alien; A catches it | Only A gets it; B sees it gone or "already being caught"; no duplicate, no double Scrap | [ ] | [ ] |
| Both reach one Scrap node together | One wins; Scrap totals match | [ ] | [ ] |
| Owner types `/rush in 20`; both see the chip | Countdown on both screens | [ ] | [ ] |
| Catch Rush: A catches 3, B catches 1 | Rank 1 = A, rank 2 = B; rewards as `data/CatchRush.luau` | [ ] | [ ] |
| Second round: B leaves mid-rush | A's rush ends normally; B's reward waits in the inbox and arrives once on rejoin | [ ] | [ ] |
| A visits B's home (`/visit` or friend list) | A arrives; B sees A; no trade or gift is possible (no trading in the game) | [ ] | [ ] |
| A leaves, rejoins after 1 minute | Scrap and aliens match; no "data locked" wait over a few seconds | [ ] | [ ] |
| A completes a ship part and flies to the next world | A lands in a QA place (not production); profile intact; B is not moved | [ ] | [ ] |
| Both fly, then try a world with no QA place | A toast, players stay, no lost progress | [ ] | [ ] |
| Owner shuts the server down while both play (Creator Dashboard, Servers) | Both rejoin with last Scrap and aliens; a rush reward is paid once | [ ] | [ ] |

Write down: any desync (one player sees what the other does not), any error text, any wait over 10 s.
