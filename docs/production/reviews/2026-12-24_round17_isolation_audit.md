# Round 17 isolation audit: private QA experience versus production

Date: 2026-12-24. Read-only audit of `src/`, `tools/qa_projects.py` and the generated `qa.world0..3.project.json`. Nothing was run in Studio, published or sent. Every verdict below is from reading code, not from a server run. The QA experience does not exist yet, so none of this has been seen on a real server.

## What protects what

Two layers. Keep them apart.

**Platform fact (Roblox, not our code).** DataStores, OrderedDataStores, MemoryStores, MessagingService topics, developer products, passes and badges belong to one universe (experience). A new experience is a new universe. A server in it cannot read or write production saves, cannot hear production messages and cannot sell production products. This covers everything that is addressed by name inside the running universe.

**Our code.** `Place.IsQaUniverse` (`src/shared/Place.luau:40`): the Workspace attribute `QaBuild` is true, `game.GameId` is not 0 and is not 10769415131. It gates three things: teleport targets (`Place.luau:80-85`), Robux prompts (`Monetization.luau:700`) and dev commands (`Dev.luau:1225`). `Analytics.luau:46` has its own, looser rule (attribute set and not production, so an unpublished file also counts).

The code layer matters in exactly the places the platform does not help: things that name another universe or place by number (teleport place ids, product ids, pass ids).

## Verdict table

| # | Subsystem | Evidence | Verdict | Protection source | Risk |
|---|---|---|---|---|---|
| 1 | Player saves | `PlayerData.luau:11` `STORE_NAME = "PlayerData"`; `:584` `GetDataStore(STORE_NAME)`, default scope; `UpdateAsync`, session lock | Isolated by universe | Platform | None if the QA places are published into the new universe. See R1 for Studio |
| 2 | Social bank | `Social.luau:120` store "Social" | Isolated by universe | Platform | None |
| 3 | Reward inbox | `RewardInbox.luau:249`, `data/RewardInbox.luau:6` "RewardInbox" | Isolated by universe | Platform | None |
| 4 | Home inbox (visitor book) | `Visiting.luau:893`, `data/Visiting.luau:10` "HomeInbox" | Isolated by universe | Platform | None |
| 5 | Leaderboards | `Leaderboard.luau:73` `GetOrderedDataStore(LeaderboardMath.StoreKey)`, base name "Catches" (`data/Leaderboard.luau:7`) | Isolated by universe | Platform | None. QA boards start empty |
| 6 | MemoryStore | `Visiting.luau:885` sorted map "HomeServers" | Isolated by universe | Platform | None |
| 7 | MessagingService | `Admin.luau:248` publish, `:387` subscribe, `Dev.luau` subscribe; topic "AlienAdmin" (`data/Admin.luau:11`) | Isolated by universe | Platform | None. Admin messages sent in QA never reach production |
| 8 | Mail and gifts across servers | `Mail.luau` has no store call of its own (grep: no DataStore/Memory/Messaging). Letters live in the profile; away-player rewards go through RewardInbox and HomeInbox (rows 3, 4) | Isolated by universe | Platform | None |
| 9 | Cross-world teleports | `Launch.luau:89,125` and `Visiting.luau:477,486,704` all call `Place.PlaceIdFor`. In QA it returns the QA universe's own places named "QA World n" from `AssetService:GetGamePlacesAsync` (`Place.luau:49-69`), else 0. `data/Worlds.luau:24-26` hold production place ids (73774874008460, 93842567264184, 112829778258240; World 3 is 0) and are never read in QA mode | Isolated by code | Our code | Medium: a misnamed or missing QA place means "not live" and no flight (R8). A guard failure would send players to production. The guard is two conditions on the universe id, so it holds when the experience is a different universe |
| 10 | Rejoin and visit teleports | `Afk.luau:212` teleports to `game.PlaceId` (self). `Visiting.luau:439` `ReserveServer(placeId)` where placeId is from `PlaceIdFor` | Isolated by code | Our code, plus platform for reserved servers | Low |
| 11 | Robux prompts | `Monetization.luau:700`: QA returns `NotLive` before any prompt. Prompt calls at `:733,735` are unreachable in QA | Isolated by code | Our code | Low. If the guard is off (production id), prompts open as production |
| 12 | Receipts | `Monetization.luau:878` sets `ProcessReceipt`. Products in `data/Shop.luau:34-54` carry production ids. They do not exist in a new universe, so Roblox cannot deliver a receipt for them | Isolated by universe | Platform | Low. Real receipt recovery cannot be tested in QA at all (only `/receipt` simulation) |
| 13 | Game pass ownership read | `Monetization.luau:466,514` `UserOwnsGamePassAsync(userId, productionPassId)`. `Flags.StudioNoPasses` is skipped outside Studio (`:450`) | **NOT isolated (read only)** | Neither | Medium for testing, none for production data. Roblox may answer from the account's inventory, so an account that owns production passes may get pass perks in QA. I could not verify this behaviour here. It would contaminate no-pass economy tests |
| 14 | Product price display | `client/UI/LivePrice.luau:37` `GetProductInfo(productionId)` reads production prices. Read-only | Unknown (read only) | n/a | Low. The shop shows NotLive in QA; a read changes nothing |
| 15 | Analytics | `Analytics.luau:46-50`, `AnalyticsMath.Mode`: a QA build never sends. Lines print as "[QA, not sent]". Only `AnalyticsService` is used (`:18`) | Isolated by code (events not sent at all) | Our code | None for production. Cost: **QA produces no dashboard data**. The old checklist said QA events land in the QA dashboard. That was wrong |
| 16 | HttpService | Only `GenerateGUID` (Economy 908, Catching 335, Spawner 262, Materials 111, HomeBuild 121, Mail 75, Dev 610). No `GetAsync`, `PostAsync`, `RequestAsync`, no webhook | Isolated (no outside calls) | Our code | None |
| 17 | Dev commands | `Dev.luau:1225` enabled in Studio or QA only; `:124` answers `AdminData.DeveloperUserIds` only outside Studio | Isolated by code | Our code | Low. Studio answers anyone in the test |
| 18 | Studio playtest saves | `Config.luau:61` `UseDataStoreInStudio = true`; `PlayerData.luau:579` | Isolated by universe, **only if the open file is the QA place** | Platform | **Medium (R1).** A Studio play of a place that belongs to the production universe writes production saves with a real account. An unpublished QA file (GameId 0) fails the QA check and runs as production code with no DataStore (in-memory) |
| 19 | Economy trial values in QA | `tools/qa_projects.py:19,34`: QA projects set `EconTrial = true` and `FieldHud = true` in `ReplicatedStorage.DevFlags` | Not a leak, a difference | Our code | Low. QA economy is the trial, not production. Testers must be told |
| 20 | `/perf` on phone | `client/World/PerfProbe.luau:53-55` now allows `QaBuild`. The server answers developer ids only | Works in QA | Our code | Low. Older notes saying "Studio only" are out of date |

## Production ids hard-coded in the repo

| Where | What | In QA |
|---|---|---|
| `src/shared/data/QaPlaces.luau:19` | `ProductionUniverseId = 10769415131` (the guard) | Correct as is. Do not change |
| `src/shared/data/Worlds.luau:24-26` | place ids for worlds 0, 1, 2 (World 3 is 0) | Never read in QA mode |
| `src/shared/data/Shop.luau:34-54` | product ids 37170..., 3721127003, 37184997xx; pass ids 2013608394 to 2037728282 | Prompts refused; ownership read (row 13) |
| `tools/release.py`, `tools/diagnose_join.py` | production universe or place ids | Publish and diagnostic tools. Must never be pointed at the QA experience, and the QA files must never be passed to them |
| Dev tools | `tools/publish.py`, `tools/upload_assets.py` | Out of scope; not read in this audit |

## What QA needs instead

QA needs **no id pasted into code**. `QaPlaces.luau` holds only the guard (production universe id), the attribute name `QaBuild` and the place-name prefix `"QA World "`. The four place ids are discovered at runtime by name through `AssetService:GetGamePlacesAsync`. The owner's step is therefore to name the four places exactly `QA World 0` to `QA World 3`.

The Universe ID and four Place IDs still have to be recorded, in `docs/production/QA_EXPERIENCE.md` (Record table), for the team's checks and for rollback. They are not read by the game.

## Gaps and recommended code changes (not made; outside this task)

1. Row 13: add a QA no-pass switch. `StudioNoPasses` only works in Studio. A QA-only equivalent (skip `checkPasses` when `Place.IsQaUniverse()`, optionally allow a tester-id allow list) removes the doubt. Needs the owner of `Monetization.luau`.
2. Row 18: a start-up warning in Studio when `game.GameId` equals the production universe and `UseDataStoreInStudio` is true would make a production Studio session visible. Needs the owner of `PlayerData.luau` or `Config.luau`.
3. Row 15: if the owner wants real QA dashboards, QA analytics would need to send. That is a decision; it also puts test data in the QA experience's own dashboard only, not in production.
4. Add `python3 -I tools/qa_projects.py --check` to the CI/local check (not done; not my file).

## Not verified

- No QA universe exists. Everything above is read from code.
- `UserOwnsGamePassAsync` with a pass id from another universe: assumed to answer by account, not verified.
- `GetGamePlacesAsync` returns only the current universe's places: Roblox documentation behaviour, not tested here.
- Whether a Studio-published place named differently still resolves: the code requires the exact "QA World n" prefix; a trailing space or different case would silently fail.

## Addendum, same day (coordinator)

- Row 13 is closed in code: `Monetization.checkPasses` now returns at once when `Place.IsQaUniverse()` (it prints one line saying so). No production pass id is read in a QA place, so every QA player is a no-pass player. This is a code change read and analysed, not yet seen running in a QA universe (none exists).
- Diagnostics are wired (`docs/production/QA_DIAGNOSTICS.md`) and were seen printing in Studio: join, milestones, catch attempts and results, client and server frame-time summaries. They only print; nothing leaves the server.
