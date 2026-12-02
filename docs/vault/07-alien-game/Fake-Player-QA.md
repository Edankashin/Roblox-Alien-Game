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
