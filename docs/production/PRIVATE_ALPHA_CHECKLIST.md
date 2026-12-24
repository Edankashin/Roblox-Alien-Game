# Private alpha readiness checklist (Round 16, 2026-12-23)

Scope: the separate experience "Catch an Alien - Private QA" (never published). Production universe 10769415131 must not be touched. Publishing needs the owner's own action and separate permission ("Never publish QA without separate permission").

Status key: READY (evidence in the repo), NEEDS OWNER (only the owner can do or confirm it), NOT READY.

## Summary table

| Area | Status | Evidence |
|---|---|---|
| Build | READY | `python3 -I tools/qa_projects.py --check` passes; `rojo build qa.world1.project.json -o build/qa_world1.rbxl` builds (2.5 MB). All four QA projects carry `QaBuild = true` and the `DevFlags` folder (`FieldHud = true`, constant `QA_FIELD_HUD`). Worlds 0 to 3 only. |
| Isolation (data) | READY by construction, with two low risks | see below |
| Access settings | NEEDS OWNER | Playability and audience are set in Studio / Creator Dashboard; no tool here can read or set them before publishing |
| No monetization live | READY in code, NEEDS OWNER to confirm in the dashboard | `Monetization.luau:700` refuses every Robux prompt in QA (answers NotLive); a new experience has no products or passes |
| Rollback | READY | Make the experience Private or archive it in Creator Dashboard; delete `qa.*.project.json` and `tools/qa_projects.py` to remove QA mode; production builds unchanged |
| Revert-before-release dev values | NOT READY (by design, alpha only) | listed below; none may reach production |
| Known bugs | listed below | |

## Build

- Four builds from `qa.world0..3.project.json` (Starhaven, Verdant Wilds, Frostbyte, Neon Nexus). Regenerate with `python3 -I tools/qa_projects.py` after any change to `home/default/world2/world3.project.json`; `--check` fails when stale. CI/local check does not yet run `--check` (suggest adding it to `tools/check.sh`; not my file).
- Build all four before publishing: `rojo build qa.worldN.project.json -o build/qa_worldN.rbxl` (N = 0..3). Only world 1 was built this round, as a smoke test.
- Interface under test: Field HUD ON (`FieldHud`). ShipArt stays OFF.
- Dev values currently in the tree that also ship in the alpha build (they are in `src/`, so QA has them): `CandidateModels.Enabled`, `ActiveBonus.Enabled`, `CityAlive.Blackout`, `Config.OfflineCapSeconds` 14400 (release value 3600), `Modules.DevScrapScale[3]` 2 (release 1). Source: `PROJECT_STATE.md` lines 20 and 238. Testers must be told offline progress and World 3 Scrap are not at release values, so economy feel is not final.

## Isolation: is QA test data separate from production?

Verdict: yes. A new experience has its own universe, and every persistent store the code uses is addressed by name inside the universe the server runs in. Nothing is keyed by a hard-coded production universe or place id except the guard itself and the production teleport table, which QA mode never reads.

Evidence:

| Subsystem | Finding (file:line) | Isolated? |
|---|---|---|
| Profiles | `PlayerData.luau:40` store "PlayerData", `:583` GetDataStore(STORE_NAME), default scope; per universe | Yes |
| Other DataStores | "Social" `Social.luau:39`; "RewardInbox" `data/RewardInbox.luau:6`; "HomeInbox" `data/Visiting.luau:10`; ordered "Catches_<period>" `Leaderboard.luau:73`, `data/Leaderboard.luau:7` | Yes, per universe |
| MemoryStore | map "HomeServers" `Visiting.luau:885` | Yes, per universe |
| MessagingService | topic "AlienAdmin" `data/Admin.luau:11`, `Admin.luau:248,387` | Yes, per universe: production servers cannot hear QA and vice versa |
| Analytics | `AnalyticsService` only, `Analytics.luau:16,122` | Yes, QA events land in the QA experience's dashboard |
| HTTP / webhooks | `HttpService` used only for `GenerateGUID` (Economy, Catching, Materials, HomeBuild, Mail, Spawner, Dev); no `GetAsync/PostAsync/RequestAsync` anywhere in `src` | Yes, no external endpoint |
| Teleports | All world teleports go through `Place.PlaceIdFor` (`Place.luau:80`); in QA mode it returns the QA universe's own "QA World n" places via `GetGamePlacesAsync` (`Place.luau:49-69`), else 0 (not live). `Afk.luau:212` teleports to `game.PlaceId` (self). `Visiting.luau:439` ReserveServer uses the QA place id | Yes |
| QA mode guard | `Place.luau:41`: attribute QaBuild and GameId not 0 and not 10769415131 | Yes. If a QA file is published over production, the guard turns QA mode off (acts as production); no dev commands |
| Purchases | `Monetization.luau:700`: QA refuses PromptPurchase with NotLive. Product ids in `data/Shop.luau:34-54` and pass ids are the production ones, but a prompt is never opened in QA. `ProcessReceipt` is set (`:878`) yet no receipt can arrive for products that do not exist in the QA universe; an unknown product answers NotProcessedYet (`:553-619`) | Yes (see risk R3) |
| Dev commands | Registered in QA (`Dev.luau:1224`), answer `AdminData.DeveloperUserIds = {1492992374}` only (`Dev.luau:124`) | Yes; only the owner account |

Risks (severity):

| # | Risk | Severity | Note / action |
|---|---|---|---|
| R1 | A Studio playtest of a place linked to the production universe with Studio API access on writes the real production DataStore (`Config.UseDataStoreInStudio = true`, `Config.luau:61`). Not a QA issue, but the owner must never open a production place in Studio with a real account and play. The QA files are unpublished (GameId 0) until published, then use the QA universe | Medium | Tell the owner: play-test only from the QA experience; check the Studio title bar shows the QA experience name |
| R2 | Pass ownership is read from Roblox by production pass id (`Monetization.luau:466`, `checkPasses`). Pass ownership is account-wide, so a tester who owns a production pass is granted its effect in QA (read-only; nothing is bought or written to production). Test accounts with no passes see the unpaid state | Low | Use a second account that owns nothing for unpaid-flow tests; note owner account may show passes as owned. `Flags.StudioNoPasses` only works in Studio |
| R3 | Receipt recovery cannot be exercised for real in QA: no products exist, prompts are refused. Only the `/receipt` simulator runs the real handler | Low (by design) | See ALPHA_TEST_SCRIPTS.md script 7 |
| R4 | `/perf` does not work on a phone: `PerfProbe.Start` returns outside Studio (`PerfProbe.luau:53`) and the Dev comment says Studio only. The "real mobile performance" test needs Roblox's own stats instead | Medium (test gap) | Change needed in files I do not own: allow `/perf` when `Place.IsQaUniverse()` (Dev.luau command is already registered in QA; PerfProbe.Start needs `or Workspace:GetAttribute("QaBuild")`). Only the owner account may type it |
| R5 | Dev commands are owner-only, so other testers cannot use `/scrap`, `/world` to skip progress. Slower tests | Low | Optionally add tester ids to `data/Admin.luau` DeveloperUserIds (not my file; the list also gates the live `/admin` panel in production, so use a QA-only list instead) |
| R6 | The `DevFlags` folder sets only flags named in `Flags.luau`; it replicates to clients. Harmless, but any attribute named like a flag overrides it | Low | none |
| R7 | The alpha carries dev economy values (offline cap, World 3 Scrap x2) | Low | tell testers |
| R8 | Teleport target places must be named exactly "QA World 0".."QA World 3" in the QA universe; a misnamed place silently means "not live" and no flight | Medium | Owner checklist step 7 |
| R9 | Memory/Data store budgets are separate, so a stress test cannot starve production; but BindToClose test shuts down QA servers only | None | |

## Access settings

- NEEDS OWNER. Required: Playability = **Private**, not "Friends" and not unlisted; no groups or collaborators other than tester accounts. Testers are given access through Creator Dashboard > the experience > Permissions (collaborators) or through a private-server link for a Public-but-unlisted experience (not recommended).
- Verify the audience: (1) Creator Dashboard > Experience > Settings > Permissions shows Private; (2) open the experience page in a logged-out browser or a non-invited account: it must show "This experience is not available" or the access screen; (3) send back the screenshot.
- Team can check after publishing, without the owner: a read-only Open Cloud universe GET (needs a permitted key; not done here).

## No monetization live

- Code: QA refuses Robux prompts (`Monetization.luau:700`). Shop shows items as not live.
- NEEDS OWNER to confirm in Creator Dashboard > Monetization of the new experience: no developer products, no passes, no subscriptions; Settings > Monetization: Paid Access off, Private Servers off or free.
- Never use real Robux in QA. Never copy production products into it.

## Rollback

1. Creator Dashboard > QA experience > make Private, or Archive. Data stores die with it.
2. Code: delete `qa.*.project.json` and `tools/qa_projects.py`; or set `QA_FIELD_HUD = False` and regenerate to drop only the Field HUD.
3. If a QA file was ever published over production by mistake: the guard acts as production; republish the production build from `release` tooling (owner action).

## Known bugs and gaps (from PROJECT_STATE and this audit)

- Field HUD is new: first-open Ship panel layout, Boost chip clipped at 568x320, key hint on the action button (T-R15-NEXT).
- Not done in earlier rounds: real controller test, held-toast replay, 667x375 and tablet for the new lines, play past module 2 without shortcuts, glow at 40 studs (27 px), real device, real server.
- "Light Up Neon Nexus" completes but shows no visual change.
- `/perf` unavailable on a phone (R4).
- Headless tests: see the report; failures seen at audit time belonged to other workers mid-edit.

## Exact owner actions

### (a) Needs the owner physically

1. On the Mac, open Terminal in the repo and run (or ask the team to run before the owner arrives): `python3 -I tools/qa_projects.py --check`, then `rojo build qa.world0.project.json -o build/qa_world0.rbxl` and the same for worlds 1, 2, 3.
2. Open Roblox Studio, File > Open from File > `build/qa_world1.rbxl`.
3. File > **Publish to Roblox As...** > **Create new experience**. Name `Catch an Alien - Private QA`. Creator: your own account. Place name `QA World 1`. Do not tick anything that makes it public. Never choose the production experience.
4. Open `build/qa_world0.rbxl`, File > Publish to Roblox As... > choose **Catch an Alien - Private QA** > add a new place named exactly `QA World 0`. Repeat for `qa_world2.rbxl` (`QA World 2`) and `qa_world3.rbxl` (`QA World 3`).
5. Home > Game Settings > Permissions: set Playability to **Private**; remove any groups or collaborators you did not intend. Security: enable **Studio Access to API Services** (only if you will play-test saves from Studio).
6. In a browser, Creator Dashboard > the QA experience > Monetization: confirm no products, passes or subscriptions exist. Settings > Basic: confirm it is not listed publicly.
7. Creator Dashboard > QA experience > Places: confirm four places named exactly `QA World 0`, `QA World 1`, `QA World 2`, `QA World 3`.
8. Send back: the Universe ID, the four Place IDs (Studio command bar: `print(game.GameId, game.PlaceId)` in each open file, or from the dashboard URLs), a screenshot of Permissions showing Private, and a screenshot of the Places list.
9. Later: play on a real phone (a low-end and a mid-range device), with a controller, and with a second account (see ALPHA_TEST_SCRIPTS.md).

### (b) Authorizations needed in words (reply in chat)

- "QA published" (the trigger the team waits for in `QA_EXPERIENCE.md`).
- Permission for the team to read the published experience's ids and visibility (read-only Open Cloud).
- Which tester accounts may be invited and whether they may be given the owner-only dev commands in QA.
- Permission to add the `/perf` change and a QA-only developer list (files outside this round's scope).
- Confirmation that the alpha may carry the dev economy values listed above.

### (c) Things the team can do without the owner

- Regenerate and build all four QA projects; keep `--check` green.
- Add `/perf` for QA and a QA-only tester list (needs the file owners).
- Studio single-client and local "Clients and Servers" runs of scripts marked Studio in ALPHA_TEST_SCRIPTS.md (the coordinator controls Studio).
- Run headless specs for receipts and saves (`./tools/test.sh`).
- Prepare the revert list for release (the five dev values).
