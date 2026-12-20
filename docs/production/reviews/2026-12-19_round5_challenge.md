# Round 5 challenge (persistence lane, round 6), 2026-12-19

Evidence kinds: **spec** (headless Luau, `./tools/test.sh`), **sim** (pure-module simulation inside a spec), **code** (reasoned from the source). Nothing here is a Studio, private-server or device test. Analyze: `analyze: clean`; tests: 1409 passed, 0 failed.

## Claim 1: Catch Rush prizes are never lost

Round 5 claimed a leaver is paid through `GrantOffline` and the rest waits in server memory. Broken in three ways, all fixed by one durable path.

| Case | Round 5 behaviour | Verdict | Now | Evidence | Prove live |
|---|---|---|---|---|---|
| Present at settle | `Gifts.GrantRewards`, saved by SaveSoon, leave save | holds | unchanged; a refused grant (no profile yet) now goes to the inbox instead of being dropped | code | Catch in a round, end it, rejoin: scrap is there |
| Left, offline, lock free | `GrantOffline` one UpdateAsync | holds, but had the retry loop only while this server lived | now inbox deposit (one UpdateAsync on a separate key), credited at the next join | code, spec | Leave mid-round, wait for settle, rejoin 1 min later: result popup and scrap |
| (c) Left and joined ANOTHER server | `GrantOffline` returned false (lock held); prize in this server's memory book; lost if they never return here | **broken, fixed** | inbox deposit needs no profile lock; the player's current server drains it within `PollSeconds` (90 s) | spec, sim, code | Two servers: leave in A during a round, join B, wait for A's settle; B credits within 90 s |
| (a) Shutdown before settle | tallies in memory, round never settled: every catch lost | **broken, fixed** | `settleForShutdown` (BindToClose and the first leave callback): ranks the round as it stands; present players credited before their leave save, away ones written to the inbox | code, spec (ShutdownRank) | Private server, start a forced round (`CatchRush.Force`), catch, shut the server down from the dashboard; rejoin: prize present |
| (b) Shutdown after settle, before the write lands | the `payAway` thread was killed with the server; book lost | **broken, fixed** | BindToClose waits (`ShutdownWaitSeconds` 22 s) for deposits still writing and retries the queue once; present players saved by the leave save | code | Same, shut down seconds after a round ends |
| Deposit store error | n/a | fixed | 3 attempts, then an in-memory retry queue (every 30 s, max 200), flushed at BindToClose | code | Hard to force; unproven |
| Server crash (not a clean shutdown) | prizes of a settled round up to 90 s old in unsaved profiles are lost | **unproven, cannot be fixed** | the autosave and 8 s SaveSoon bound it; a crash mid-round loses the tallies | code | none sensible |

Design of the inbox (`src/server/Services/RewardInbox.luau`, pure rules `src/shared/RewardInboxMath.luau`, numbers `src/shared/data/RewardInbox.luau`):
- DataStore `RewardInbox`, key `Inbox_<userId>`, value `{ v, entries = { [key] = { rewards, at, exp, reason, rank, catches } } }`. Written with UpdateAsync, so two servers depositing to one key serialise; no session lock involved. Entry key = settle time + job id + per-server counter + user id, so a retried deposit stores once. Expiry 7 days, at most 60 entries per user (oldest dropped), one entry per round, so 6 an hour at most.
- Drain (join + 6 s, then every 90 s for each present player, staggered, skipped when the GetAsync budget is under 12): read, then per live entry claim `inbox:<key>` in `profile.shop.receipts` and credit through `Gifts.GrantRewards` with no yield between, then `SaveNow`, then remove the entries from the inbox. Crash after save, before removal: the next drain finds the claim and removes without paying. Crash before the save: the claim died with the profile and the inbox still has it, so it pays once. Both are specs (`tests/RewardInboxMath.spec.luau`, "drain simulation").
- Budgets: a deposit is 1 UpdateAsync per away ranked player per round; a poll is 1 GetAsync per present player per 90 s (budget 60 + 10 per player per minute); a drain that credits adds one profile save and one inbox UpdateAsync.
- No MessagingService nudge: it adds a second budget and a second failure path for a prize that is not time critical; the 90 s poll and the join drain cover it.
- Memory-only Studio keeps the inbox in a table (a rejoin to the same server still drains).
- Early settle at shutdown, chosen over "keep it pending": pending tallies live only in memory, so they die with the server; a shutdown cannot be forced by a player, so paying on the standing ranking cannot be farmed. Below `ShutdownMinSeconds` (30 s of play) everyone ranked gets Participation, so a few seconds never pay a top prize.
- Known limits: an emptied inbox key stays as a tiny record (UpdateAsync cannot delete); the claim memory is 40 `inbox:` keys, so an entry whose removal keeps failing for 40 later claims could pay again (it would take 40 rounds, over 6 hours, with the store failing the whole time); `ReceiptMath.Prune` (Robux receipts, memory 100) counts every receipt key, so a profile with over 100 receipts can lose old `inbox:` claims first: same condition.
- Registration: `Services/RewardInbox.luau` is auto-loaded. It is not in `ORDER`, so it starts in the alphabetical tail after Dev; that is safe (CatchRush requires it directly, its OnLoaded hook only schedules a drain). Optional: add `"RewardInbox"` to ORDER right before `"CatchRush"`.
- Removed from CatchRush: the memory book and its data rows (`PendingSeconds`, `PendingMax`, `PaidKeyMemory`, `RejoinPaySeconds`). `PlayerData.GrantOffline`, `RushMath` book functions and `RushPayKey` remain (specs still pass) but CatchRush no longer uses GrantOffline.

## Claim 2: Saves survive failure, overlap, teleport, shutdown

| Question | Verdict | Evidence | Notes / prove live |
|---|---|---|---|
| Load fails or is locked | holds | code, SaveGate spec | 6 tries 5 s apart, then a kick with a message; nothing is written |
| Two servers, lock steal timing | holds | code, spec | Every write refreshes `lock.time`; autosave 90 s vs lock 600 s (6.7x). Server B can take the key only after A's writes failed 600 s; A then refuses (Locked), and kicks after 2 refused saves. Data loss bound: what A earned after its last good write (up to 10 min of outage). Prove: two private servers, block A (cannot without a proxy) so unproven in practice; the gate itself is specced |
| Launch teleport | holds | code | `Launch.teleportLater` calls `SaveNow` before `TeleportAsync`. It ignores the answer: a failed save still teleports, and the leave save is then the only net (3 tries). Suggest in Launch: retry `SaveNow` once, abort the teleport when both fail (not my file) |
| Destination wait | holds | code | Source keeps the lock until its leave save clears it; destination retries 6 x 5 s, so a slow leave save of over 30 s kicks the arriving player with ERR_LOCKED (rejoin works once the lock clears) |
| Sudden shutdown deadline | **broken, fixed** (3 gaps) | code | (1) a player joining after BindToClose began loaded a profile nobody released, locking the key for 10 min: now refused; (2) a load still running at BindToClose was missed by the wait loop: `loadsInFlight` is waited for and a late load is released at once; (3) autosave and SaveSoon kept spending the UpdateAsync budget during the 25 s window: both stop at `shuttingDown`. Budget: 60 + 10 x players UpdateAsync per minute against one save per player, one retry each; a server of 20 players is fine, 50 with an exhausted budget may not all finish (unproven) |
| Deadline value | unproven | code | BindToClose waits 25 s (hard-coded in PlayerData, should move to Config); Roblox kills at 30 s. Prove: private server with 10+ test accounts, shut down, check each profile and the lock is cleared |
| Real DataStores | unproven | none | Studio runs memory-only. Owner proof: private server, `Config.UseDataStoreInStudio` off, play, leave, rejoin elsewhere; watch the output for `SAVE AT RISK` and `save refused` |

## Claim 3: MoveGuard has no false positives

| Case | Verdict | Evidence | Where handled |
|---|---|---|---|
| Glider | no implementation exists (`Gear.Glider` multiplier 1.0, no flight code; `GlideStudsPerSecond` 70 is a placeholder) | code | When it ships, set the real speed in `data/MoveGuard`; a client-driven glide is inside the 85.5 studs/s cap, a server impulse needs `MoveGuard.Allow` |
| Climbing, TrussPart, ladders, walls | none in code or props (grep) | code | Roblox climbing is about 16 studs/s, inside the cap. Mount traversal `Climb` has `speedScale` 1 |
| Mounts | holds | spec | Top legit speed = 16 x 2.24 (best mount) x 1.5 (speed burst) + 24 (train) = 77.8, x1.1 = 85.5, specced against the data tables |
| Knockback and flings, geysers, vents, launch pads | none exist server-side (no impulse, no VectorForce, no Explosion in `src/server`; geyser and vent props are scenery). If added: a client-side impulse up to about 135 studs of rise in one second passes; faster ones flag | spec | `tests/MoveMath.spec.luau` "pushes": 90 studs/s for 1 s and a 60 studs/s shove pass, 250 studs/s flags, and flags nothing after `MoveGuard.Allow`. Rule for w2-geyser and w4-vent: any server-driven launch above about 120 studs/s calls `MoveGuard.Allow(player, 2)` before it |
| Server teleports (Dev, shortcuts, hover train, visiting, respawn, launch) | holds | code | No server code moves a character except respawn (auto Allow 3 s) and flights (paused). Shortcut lifts and hover decks are client-moved at 6 and 24 studs/s, covered by the cap (specced lift) |
| Seats, vehicles | none in code (only the SpawnLocation) | code | |
| Phone latency | partly holds | spec | Bucket holds 1 s of top speed (about 90 studs). A real top-speed run (53.8 studs/s) survives a 1.5 s stall; a 2.2 s stall overshoots by about 28 studs: flagged, but now only a soft refusal |
| Cost of the 6 s refusal | was real: position actions (catch start, material pickup, Peddler buy, shortcut node) answer `Moving` | code | The client has no text for the reason `Moving` (grep: no client or strings hit), so an honest player's tap does nothing visible: a silent tap. Needs a string and a toast in the owner of those client handlers |
| Fix chosen | **changed** | spec | `MoveMath.RefuseSeconds`: overshoot under 40 studs (a lag burst) is refused 2 s; over 40 (a teleport) or a second flag within 20 s is refused 6 s. A "two flags before refusing" rule was rejected: it lets every exploiter teleport once and act in the same frame (CanAct samples first), which is the exact attack the guard exists for |

## Needs a file I do not own
- `init.server.luau` ORDER: optional `"RewardInbox"` before `"CatchRush"`.
- `Launch.luau` `teleportLater`: act on the `SaveNow` result (retry once, abort on failure).
- Client/strings: a keyed string and a toast for the `Moving` reason of Catching, Materials, Peddler and Shortcuts.
- `Config.luau`: move the 25 s BindToClose wait out of PlayerData.
- Any new server-driven launch (geyser, vent, launch pad, glider): call `MoveGuard.Allow` first.
