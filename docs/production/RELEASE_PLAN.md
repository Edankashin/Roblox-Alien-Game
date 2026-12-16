# Release and rollback plan (T-LAUNCH-002, R-LAUNCH-007)

Status, 2026-12-16 (Decisions B83): the owner chose to release all six features at once (`CubeModels` too), so the flags are `true` in the repo and the staged order in section 3 is background. What still holds: section 4, schema 20 has no way back, so a rollback is this build with a flag set false, never an older build.

Earlier status: DRAFT for the owner. Written 2026-12-09 from the repo only. Nothing here is approved, published or turned on.
Facts below come from `src/shared/data/Flags.luau`, the grep of where each flag is read, `src/server/ProfileSchema.luau`, `src/server/Services/PlayerData.luau`, `docs/production/PROJECT_STATE.md` and `REQUIREMENTS.md`. Anything I could not establish is in section 6.

## 1. Ground rules (from the contract and CLAUDE.md)

- V5 contract: "no live publishing or production data". Ask the owner for "an action ... [that] requires external spend/account credentials/permissions, live publishing, production data/schema migration, substantive economy/rarity/spawn/mount/game design change".
- V5: "Do not modify live spawn tables, economy, mount eligibility, data schema, monetization or production deployment without authorization."
- V5: the four collection and celebration concepts are approved for development behind flags; "do not interpret that as permission to publish or change progression."
- V5: "Never overwrite live assets before verification and owner approval." Stage replacements behind the asset system or a development-only flag, with a rollback mapping.
- `Flags.luau`: every flag is `false` until the owner turns it on. They stay `false` in the repo. A flag is only turned on in a build the owner approves.
- Nothing is published without the owner. Today the owner runs `python3 -I tools/publish.py --apply`. The Mac uses `--saved` until the runtime model loader is approved (header of `tools/publish.py`).
- No paid spend (generator credits, subscriptions) without approval. R-LAUNCH-006 (cancel the paid generator plan after publish) is still open.
- Never invent asset ids. Saves and schema changes need approval. One currency, Scrap; never sold for Robux.

## 2. Flag table (all five flags in `src/shared/data/Flags.luau`)

All five are `false` today. Risk columns: P = player-visible, S = save-affecting, E = economy-affecting.

| Flag | Turns on | Depends on | P / S / E | Revert |
|---|---|---|---|---|
| `AlienIndex` | The unified Index: Codex with filter row, no tiles for uncaught Secrets, "caught" progress pill. Creates the `FavoritesChanged` event and `SetFavorite` function (`Services/Favorites`). Also changes `data/Panels` Codex pills and `client/State`. | Nothing else. No uploaded assets. No STUDIO-QUEUE item covers it (the queue has no Index heading). Needs a Studio check on a fresh profile, iPhone SE and iPad (unwritten). | P yes / S yes / E no | NOT a full revert. Set false and republish stops the UI and the remote. Stars already set stay in `profile.favorites` (see section 4). They are harmless data, but they stay. |
| `ShipCelebration` | The "SHIP COMPLETE!" presentation. Creates the `ShipComplete` event. Writes the receipt `profile.shipCelebrated[shipId] = true` (`Services/ShipCelebration` line 57). On the next join, a ship that was already complete gets one non-blocking notice. | Nothing required. Better with `AlienStates` (workers cheer; that part is skipped when it is off). No STUDIO-QUEUE item. Needs a Studio check with a real completed ship (multi-client for the cheer). | P yes / S yes / E no (it grants nothing) | NOT a full revert. Off stops the presentation. Receipts already written stay in the save. If it is turned back on later, those ships will not replay. |
| `AlienStates` | Per-alien presentation states (Idle, Move, Work, Capture, Celebrate and so on) in `RigAnimator`, `CampRenderer`, `Spectacle` (Capture squash), `StateFx`, and the `/state` dev command. Client-side only. | Procedural rigs in `World/RigAnimator` and `data/Rigs`. Does NOT depend on the 46 new models; they are not imported. Needs the phone frame-time number (open in PROJECT_STATE) and a many-aliens-on-screen check (backlog next task 4). No STUDIO-QUEUE item. | P yes / S no / E no | Yes. Set false and republish. Nothing is stored. |
| `AlienDetail` | The animated detail view of a caught Index entry ("Tap to inspect"). | `AlienIndex` must be on (`CodexScreen` gates it with `INDEX and Flags.AlienDetail`). Works better with `AlienStates` (inspect state). No STUDIO-QUEUE item. | P yes / S no / E no | Yes. Set false and republish. |
| `CollectionGallery` | The favourites gallery, opened from the Index (fifth button). | `AlienIndex` must be on (`CodexScreen` line 169 and 1247). Reads `profile.favorites`, so stars must exist; a gallery with no stars needs an empty state check. No STUDIO-QUEUE item. | P yes / S no (reads only) / E no | Yes. Set false and republish. The stars stay (they belong to `AlienIndex`). |

Notes from the grep:
- `Flags.AlienIndex` is read in `Services/Favorites`, `data/Panels`, `client/State`, `UI/CodexScreen`. `Flags` is shared, so the server and client must be the same build. Never turn a flag on in one place only.
- No flag is read by anything that touches Scrap, catches, spawns, timers, purchases or odds. None is economy-affecting.
- No flag depends on an uploaded asset id. The 46 new models (Milestone C) are not part of any flag; they are not reviewed, rigged, imported or approved.

## 3. Recommended turn-on order

Gate before any stage: the pre-release checklist (section 5) is done, the owner has approved the build, and the previous stage has run long enough to read a signal (the owner decides how long; unknown, see section 6).

**Stage 0: ship the branch with all five flags false.**
- What it does: puts the code live while nothing new shows. It is NOT free of save effects: schema version is 20 and migration v20 adds `favorites` and `shipCelebrated` to every save that loads, flags or not (section 4).
- Checks first: analyze clean; the whole existing test list; `publish.py --dry-run`; Studio check of one fresh profile and one old profile loading; owner approval of the schema bump (this is a schema change).
- Roll back if: load errors, `ERR_LOAD` kicks, anything in the player data warn lines, or a drop in joins.

**Stage 1: invisible plumbing and cosmetics with no save writes: `AlienStates`.**
- Client only, no save field, easy to revert.
- Checks first: Studio multi-client test with many aliens on screen; phone frame time on a real phone (open item); the StateFx effects respect the comfort settings; `/state` still dev-only.
- Roll back if: frame time drops on phones, visible animation glitches (aliens stuck in a state, effects after despawn), or script errors from `RigAnimator`.

**Stage 2: the Index: `AlienIndex`.**
- First flag that writes a save field (stars). Needs the Stage 0 schema already live and stable.
- Checks first: Index on iPhone SE and iPad; Secrets show no tile until caught; filters work; star and unstar; leave and rejoin keeps the stars; rate limit on `SetFavorite` (`Config.FavoriteRatePerSecond`).
- Roll back if: wrong counts, a Secret revealed, star writes failing, or save warnings.

**Stage 3: views of the Index: `AlienDetail`, then `CollectionGallery` (one at a time).**
- Read-only over saves. Needs Stage 2 live.
- Checks first: open and close on touch; detail view cost with `AlienStates` on; gallery empty state; both on iPhone SE and iPad.
- Roll back if: the view traps the player (no close), frame drops, or crashes in `CodexScreen`.

**Stage 4: `ShipCelebration` last.**
- Writes a receipt per ship and also shows a notice to players whose ship was already complete. That notice reaches existing players, so it is the most visible surprise.
- Checks first: finish a ship in Studio on a fresh profile and on an old profile whose ship is already complete; skip works; multi-client cheer cap; no Scrap or item is granted.
- Roll back if: the presentation repeats, blocks input, or fires for the wrong ship.

Why this order: no flag today is an economy or paid-item flag, so "save or economy last" means the save writers go after the client-only flag and the one with a join-time notice goes last. If the owner prefers, `ShipCelebration` can go before the Index; it does not depend on it.

## 4. Rollback procedure

Who decides: the owner (Ethan). The coordinator session recommends; it does not publish. Only the owner holds the Open Cloud key and runs `publish.py --apply`.

**Step A: stop the harm without a republish, if possible.** Nothing in the repo reads a remote switch; the flags are in a shared Luau table. So there is no live kill switch. Every flag change is a republish. (Open question 3.)

**Step B: revert a flag.** Set the flag false in `src/shared/data/Flags.luau`, run analyze, publish through the owner's normal path. Then the feature is gone for new sessions. Open servers keep the old build until they restart or are shut down (open question 4).

**Step C: revert a whole published version.** In Roblox Creator Hub, open the experience, then the place, then Version History, pick the last good version and Revert (or republish it). Do this for each place that was published (World 1, World 2, Home). The three places are separate; revert all that changed. Known live versions on 2026-11-05: World 1 v135, World 2 v8, Home v7. The owner should note the current live version numbers before every release (open question 5). `publish.py` prints `versionNumber` in its response; record it in the log.

**Step D: saves written by the newer version. What the code does today.**
- `ProfileSchema.lua` `SCHEMA_VERSION = 20`. Migrations run in order from the saved version up to 20, one entry per bump. There are no "down" migrations.
- `isFromTheFuture`: a save whose `version` is higher than the running code's version is refused. `PlayerData` `tryLoad` cancels the `UpdateAsync` and returns `"newer"`; `onPlayerAdded` stops retrying at once and kicks the player with `ERR_NEWER`. The save itself is not changed.
- A save is written at the new version as soon as any server on the new code loads and saves that profile. Flags do not matter: migration v20 runs on load whatever the flags are.
- So: if the live game before this release is on a schema lower than 20, reverting the place to that old build locks out every player whose save was loaded and saved by the new build. They cannot join until the new build is back. This is the single biggest rollback risk. The only safe rollbacks after Stage 0 are: (a) republish the new build with the flag(s) false (keeps schema 20), or (b) a fix-forward.
- The new fields are additive (`favorites`, `shipCelebrated`), so a "fix-forward" is simple. A down-migration or a change of the loader to tolerate newer saves is a schema change and needs owner approval. Not written, not proposed in code here.
- Session locking: `lockIsHeldElsewhere` uses `Config.SessionLockSeconds`. After a rollback, players who were mid-session on a server may meet "locked" for up to that long. The loader retries (`Config.LoadRetries`).
- Mixed versions during an update: the "newer" kick also hits a player who hops to an old server during the rollout. Shut down old servers (Creator Hub, Restart servers) after a publish so everyone is on one build.

**Post-rollback checklist.**
1. Confirm in Creator Hub that each place shows the intended version.
2. Join with a test account that has a new-version save; check it loads (not `ERR_NEWER`).
3. Join with a fresh account.
4. Check the output for `[...] load attempt ... failed` and `release save failed` warns.
5. Write to `PROJECT_STATE.md`, `APPROVAL_QUEUE.md` and `docs/vault/08-log/YYYY-MM-DD.md`: what was rolled back, versions, time, signal that triggered it.
6. Put the flag state in the repo back to all `false` and say so in the log.
7. Keep the player report text honest: no claim that data was lost or kept without checking.

## 5. Pre-release checklist (from the repo's rules)

- [ ] Owner has approved this build in writing (a line in `APPROVAL_QUEUE.md`).
- [ ] `./tools/analyze.sh` prints `analyze: clean`. Unit tests pass (last record: 1253 at `992b1222`).
- [ ] `python3 -I tools/publish.py --dry-run` passes.
- [ ] Studio multi-client test (the Two-player test section of `docs/STUDIO-QUEUE.md`), including leave and rejoin (R-PERF-008 is BLOCKED: needs a published place).
- [ ] Every changed screen checked at iPhone SE and iPad sizes (device emulator).
- [ ] Paid random items: per-item odds sum to 100%, no dud outcome, hidden where `PolicyService.ArePaidRandomItemsRestricted` is true. R-LAUNCH-008 says "not re-audited this pass", so audit `data/Shop.luau` first. Scrap is never sold for Robux.
- [ ] No invented asset ids: every id in the build comes from a real upload. The 46 models are not in this release.
- [ ] No keys, tokens or secrets in the repo or the vault.
- [ ] Live version numbers of all three places written down before publishing.
- [ ] Flags in the repo still `false` after the build.
- [ ] Log written under `docs/vault/08-log/`.

## 6. Open questions for the owner

1. What schema version is the live game on today? Live was published 2026-11-04 from `685f4c5`; this branch is at 20 and I did not read the old value (no git commands allowed). If live is below 20, a plain revert to it kicks players with `ERR_NEWER`. Unknown.
2. Do you approve the schema bump to 20 (migration v20, additive fields `favorites` and `shipCelebrated`) going live in Stage 0?
3. Do you want a live kill switch (for example a flag read from a remote config) in place of a republish? Not in the repo today. That would be new work and needs your approval.
4. After a publish, do you shut down old servers, or let them age out? Unknown.
5. Who records the live version numbers before each release, and where? Latest in the repo is v135, v8, v7 from 2026-11-05; the later state is unknown.
6. How long should each stage run before the next, and how many players are enough to read a signal? The game is public but has few players; the 16+ hold (R-LAUNCH-003) still limits who joins.
7. What measured signal counts as "roll back" for frame time on phones? No phone number exists yet (PROJECT_STATE blocker).
8. Is the V5 "owner review with proposed release order" (Milestone F) the place where you approve this order?
9. Are `AlienStates` and the new Index OK to show to current testers without a notice?
10. Does `ShipCelebration`'s one-time notice for already complete ships need your sign-off? It reaches existing players.
11. Which places get each stage: World 1 only, or World 2 and Home as well? Unknown.
12. The queue file has no Studio job for any of the five flags. Do you want the coordinator to add one (it would go into `docs/STUDIO-QUEUE.md`)?
13. Open Cloud key hygiene (R-LAUNCH-005) is UNKNOWN. Confirm scopes and expiry before the next `--apply`.
