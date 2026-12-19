---
tags: [alien-game, qa, testing]
aliases: [Fake players, Leave-at-the-worst-moment audit]
up: "[[Alien-Game]]"
---
# Fake-player QA and the leave-at-the-worst-moment audit, 2026-12-02

Ethan asked for four fake players (a speedrunner, an exploiter, a button-mashing kid, a bored player who quits when nothing happens) and for the game to be left at the worst possible moments, then everything lost fixed. The cloud cannot run Roblox and the headless runner only loads `src/shared`, so five Sonnet agents played by **reading the real server and client code**, each reporting file and line. Every finding below that was fixed was checked in the code first. The real-client half (leave in Studio's multi-client test, the emulator) is a Mac job: [[Overnight]] job 83.

## Fixed (2026-12-02)

| Found by | What | Fix |
|---|---|---|
| leave audit | A Legendary, Cosmic or Secret catch waited up to 180 s for the autosave; a server crash lost it | `Catching` saves at once for `Config.SaveNowCatchTiers` |
| leave audit | Launch changed the world in memory and teleported with no save | `Launch.teleportLater` saves before `TeleportAsync` |
| leave audit | The referral bank and the visitor inbox were emptied in the store, then credited in memory only | `Social.collectBank` and `Visiting.drainInbox` save after crediting |
| leave audit | Leaving mid-Warden fight started the 15-minute horn cooldown (a disconnect punished like a lost fight) | `Quests`: leaving reopens the horn with no cooldown |
| leave audit | A lure spent on an encounter the player left was gone | `Catching`: given back on leave (a played-out miss keeps it spent) |
| leave audit | A code was marked used before its rewards; a failed payout burned it | `Codes`: unmarked when the payout fails |
| speedrunner | Launch ignored `built`: finishing World 2's ship moved the profile to World 3, which has no place | `Launch`: `NoNextWorld` for an unbuilt world |
| speedrunner | The horn could be sounded again after the Warden was caught: a second Warden and a second Core | `Quests`: the horn refuses once its objective is done |
| kid | Reopening a panel during its close tween hid the card while the dim and input lock stayed up (also a blind capture bar) | `Builder.close` ignores a cancelled tween |
| kid | A failed `CaptureHit` call left the bar and HUD stuck until respawn | `init.client` `sendTap` in a pcall, ends the capture |

Safe as built (the agents checked): Robux receipts (idempotent, saved before Granted, retried on rejoin), every reward claim (check and write in one yield-free update, so a leave during any reveal keeps the result), spins, the Peddler, eggs, mail, gifts, Dev commands (Studio only), Admin (server-side id check), argument validation on the handlers read, no remote that edits another player's home.

## Open, need a call (in [[Decide-Now]] or the next build)

- **Answered: the T3 Scrap wall** ([[Decisions]] B60, the Hull Frame now 60 Scrap). Was: After the first catch a new player holds about 60 Scrap; T3 asks for the Hull Frame at 300 (`data/Modules`). Nothing grants Scrap in the tutorial, and the Welcome Pack's 300 opens only after T6. About 4 minutes of grind right after the first catch, made worse by B59's harder catch. Options: Hull Frame to 60, a 300 Scrap welcome grant at T2, or the Welcome Pack at T2.
- **A failed first catch** (bored): about 1 in 3 blind first tries fail all three sweeps, then a 20 s wait. Option: the T2 trainee cannot flee.
- **Dead waits** (bored, speedrunner): the Hull Frame's 60 s assembly at T6; the 6.2 s module camera pan, unskippable, five times; the 4.5 s crash opener replays on every rejoin until the first plate.
- **Kid**: Fuse All has no confirm and eats seated workers; Release's double-tap confirm falls to a mash (no minimum gap); the quick reveal card sits on the Catch button for 1.6 s and a tap opens Aliens; Scrap buys in the Shop have no confirm; silent taps while a Fuse is pending.
- **Exploiter**: a bot can stamp every tap at the zone centre (the server only logs suspicion); the Peddler's free 500 Scrap bundle can be farmed by hopping servers (no per-profile cap); any remote call counts as activity, so an AFK bot keeps full income; no server check on teleporting to spawns and nodes.
- **Leave audit, needs Studio**: a crash still loses up to 180 s of ordinary progress (autosave), a same-server fast rejoin race, and BindToClose with a lock held elsewhere silently stops saving.

## Round 2 (Mac session, 2026-12-02): four Sonnet players on the current tree

Four agents again by reading the code (speedrunner, exploiter, little kid, bored quitter), told to skip what round 1 fixed. Log: [[2026-12-02]].

**Fixed in this round**

| Who | What happened | Fix |
|---|---|---|
| Kid | Reroll sits under Claim on a daily card; a tap swapped a finished, unclaimed quest and threw the reward away | the server refuses a finished quest (`Done`), toast "That one is done. Claim it!" (`Services/DailyQuests`) |
| Kid | the action button turns from Build to Launch the moment the ship completes; a mashed tap flew the player away | Launch asks first, the second tap 0.4 to 4 s later launches (`Config.ConfirmTapMin/MaxSeconds`) |
| Kid | Fuse all fired on one tap, permanent | the same tap-again confirm, saying how many spare aliens go. Seen in Studio: a double tap only asks; a second tap a second later fused 8 |
| Kid | Release's second tap had no minimum gap, so a double tap released | `Storage.ConfirmMinGapSeconds` 0.5 |
| Kid | the quick reveal card landed on the Catch button and its tap opened Aliens | the card sits above Catch (`Reveal.QuickBottom` 0.62) |
| Kid | five taps on a Scrap buy bought two or three; a second tap could ask for a Robux prompt again under the opening dialog | `Shop.TapCooldownSeconds` 0.6, `Shop.PromptHoldSeconds` 2 |
| Speedrunner | a capture call that failed on the client left the server's encounter open: every retry refused `Busy` for 30 s, silently | the client cancels on the failure branch and on `Busy`, and toasts ("Try again!", "Someone else is catching that one") |
| Speedrunner | the first-gift pop needed the tutorial to pass through step 6 exactly; a Hull Frame done early jumps 5 to 7 and the pop never came | the pop fires on any jump past its step |
| Speedrunner | a crash opener refused while another sequence ran never called back, and the HUD stayed hidden all session | `CameraDirector.CrashLanding` calls `onDone` on that branch |
| Bored | a failed first catch (about one in three) left 20 s with nothing to do | `Config.TutorialSpawnRespawnSeconds` 5 |
| Exploiter | polling `GetProfile` counted as play, so a bot never rested | `Get*` and `Mark*` remotes are not activity (`Afk.PassiveRemotePrefixes`). A bot can still fire the activity ping; this only removes the free ride |

**The exploiter found no free-Scrap, free-pass or double-claim hole**: every claim marks and pays inside one update, prices and rewards come from data, receipts are idempotent, Dev is Studio-only and Admin is id-gated.

**Open, for Ethan or a later job**

- **Perfect-timing catch bot (highest value).** The server judges a tap from the client's own time stamp (inside a 0.45 s window), and the zone and ticker are sent at the start, so a script can hit Perfect every time. Fix: judge on the server's arrival time minus a fixed lag, and downgrade Perfect when the suspicion tally trips. It changes how the bar feels on a slow phone, so it needs a Studio feel test first.
- **The Peddler's free bundle** (500 Scrap, price 0) can be taken once per server: the "bought" book is in memory. Fix: price it above 0, or remember the day in the save (a schema step).
- **Teleport:** the distance checks use the client's own position. Fix: a server-side speed check that refuses catch, collect and Peddler remotes for 3 s after an impossible move.
- **Invite farming with alts:** up to 50 inviter rewards (about 25,000 Scrap and 100 spins). Fix: pay both sides only after the invitee's first catch and ten minutes of play.
- **A receipt that grants in parts** could repeat the first parts on Roblox's retry (not triggerable by a client).
- **Pacing (the bored player):** the first reward is the first catch at 60 to 90 s; the opener is up to 19 s before any input (Skip appears after 1 s); the Hull Frame builds for 60 s; Thrusters cost 2,000 Scrap, 10 to 15 minutes of a quiet loop with rewards only at 5 and 10 minutes; the ship first flies after 4 to 6 hours. Suggestions: a small Scrap pop on each of the three Wreck Plates, the Hull Frame at 25 to 30 s, the first-join flyover cut to 6 s, a bigger 5-minute playtime gift.
- **Small:** buttons that are busy do not dim (only Fuse does); taps before the capture bar starts are swallowed and the next one is a miss.

## Leaving at the worst moment (2026-12-02)

No certain loss on a normal leave (audit plus a live mid-catch leave in Studio). Fixed: crash window (autosave 90 s, `PlayerData.SaveSoon` after spins, Peddler buys, codes and claims) and the lure refund order (`PlayerData.OnReleasing`). Open: the ten-minute lock after a server crash; the true rejoin tests on the published place. Details in [[2026-12-02]].

## Round 3 (2026-12-02): the four players LIVE in Studio

Sonnet agents driving the running game through the Studio MCP (real mouse clicks, remotes fired from the client), one at a time.

- **Hacker (live).** 29 remotes fuzzed with negative, zero, fractional, NaN, huge, string and table arguments; 30-call parallel bursts on ShopBuy, Spin, every claim, Release and Fuse; made-up and replayed capture tokens. Nothing for nothing, every burst paid once, no server error.
- **Kid (live), fixed.** (1) The second tap of a mash on Claim, Pay or a menu row landed on the panel's dim and closed the panel: every dim now ignores a tap within `Panels.StrayTapSeconds` (0.45) of the tap before it (`Builder.strayTap`). (2) Tap-again confirms were beaten by mashing (14 aliens fused): a tap inside `Config.ConfirmTapMinSeconds` (0.8) now restarts the wait, so only a tap after a pause confirms; the storage bay (2,500 Scrap) got the same ask. (3) Six fast taps bought three lures: `Shop.TapCooldownSeconds` 1.2. Re-checked live with real clicks: 8 fast clicks on Fuse only ask; Quests stays open under 4 fast Claims and 3 fast menu taps; one tap outside after a pause still closes; the bay asks, then spends.
- **Bored player (live).** First input at about 7 s (5 s crash cinematic), first plate soon after, first catch and first Scrap (a Rare, +480) at about 77 s, then income ticking. No stretch over 10 s without a hint apart from the opener.
- **Speedrunner (live).** The opener cannot be skipped (about 12 s until the camera is free); Menu, Shop and Aliens are hidden during the tutorial, so nothing can be opened out of order; dying before or during a catch recovers (the bar stays up for the 5 s the character is dead, then closes).
- **Open.** The ship's Build button did nothing on two clicks before any plate was collected (no panel, no toast): not reproduced by me, needs a look. The capture bar stays open while the character is dead. Two "Infinite yield possible" warnings at client start (SoundHorn, CodexChanged: the client asks before the server has made them; harmless).

**Real leave-and-rejoin (2026-12-02, real saves):** three worst-moment leaves (reward plus mid-catch plus a buy in flight; right as a catch lands; with the Robux prompt open) and a fast rejoin each time: nothing lost, nothing doubled. Details in [[2026-12-02]].


## Round 4 (2026-12-19): the four players live on the redesign build, plus a leave audit

Owner, 2026-12-19: "run the play through agents I mentioned before and check it out yourself". Build: World 1 at f4c8cdd4 (`build/qa_world1.rbxl`). Sonnet agents drove the running game through the Studio MCP one at a time; a code-reading agent audited the server changes since round 3 for leave-at-the-worst-moment losses; the coordinator played the first two minutes itself.

**Fixed (cef05226)**

| Who | What | Fix |
|---|---|---|
| leave audit | BindToClose counted only `GetPlayers()`: a player who left just before the last-player close could still be mid-save when the process ended (session lost, lock held 10 min) | `PlayerData` BindToClose also waits while `releasing` is not empty, inside the 25 s deadline |
| leave audit | Outposts collect and upgrade, Materials collect, Companion token, Field Notes claim and Seasons claim waited up to 90 s for the autosave | `PlayerData.SaveSoon` after each |
| bored player | The tutorial trainee fled twice on a first try; the first catch landed at 2:35 | trainee encounters get `Config.TraineeZoneBonus` (zones x1.6) |

**Held up**: kid (Twig Lure, spin, gift claim, Fuse, Release, storage bay, Field Notes claim mashed: each paid or spent once, every confirm held); hacker (about 2,640 fuzzed calls and 30-call bursts on every claim and buy: nothing for nothing, nothing twice, no server error); speedrunner (every out-of-order call refused with a reason, falling out of the map respawns, death mid-catch recovers through the client's CaptureCancel on respawn); leave audit (claims check and write in one yield-free update; Warden, launch, receipts, mounts, offline and timed builds safe).

**Open**

- Fixed after the phone pass (this commit): "Catch 3 more" now points at the nearest wild alien (`waypoint = "wild"`); the action button stands left of Roblox's touch jump button (it sat on it on an iPhone SE; `HudData.Action`); every place pins `StarterGui.ScreenOrientation` to LandscapeSensor (the portrait breakage the phone pass found cannot be reached on a phone). Checked live on the iPhone 7 simulator: Collect clears the jump circle; the Moop step does show its marker ("Moop 61m"); the trainee was caught first try with blind taps.
- Goals the player cannot see: the wreck plates sit in Verdant's new flora; the dark Moop sits next to the dark rat; the dead `CrashShip` at (-42, 7, -58) looks like the ship while the build pad is at (0, 0.5, -20).
- The Peddler's first visit lands about 80 s in and leaves before a new player can afford anything (the schedule is server-wide, so a per-player hold needs a design).
- Catch Rush: a player who leaves before the round ends loses the prize by design (a call for Ethan).
- Receipts that grant in parts, the Peddler's free bundle per server, and teleport trust: still open from round 2.
- Small: the Menu drop-down covers the Scrap pill; Aurora weather blows out the ground on a phone; night and rain come in the first five minutes; `ClaimHabitatIncome` answers nil when nothing is owed.
- Phone pass (iPhone 7, iPhone 16 Pro Max, iPad, landscape): Menu drop shows 3 of 9 rows on an SE (scrolls); the Peddler's edge marker draws over the left button column; the Aliens footer faces are 17 px tall on an SE (hit areas 44 px); Shop's pass card clips at the right edge; iPad Day 7 "Egg" cut to "Ega". The Menu drop does not cover the Scrap pill on any device tried.
