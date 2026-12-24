# Private alpha checklist (rewritten Round 17, 2026-12-24)

Scope: the separate experience "Catch an Alien - Private QA". It is not published yet. Production universe 10769415131 must not be touched. Details: `QA_EXPERIENCE.md`. Isolation evidence: `reviews/2026-12-24_round17_isolation_audit.md`.

## Owner steps (the only things left)

Steps marked **OWNER ONLY** cannot be done by the team. Total time: about 15 minutes. Do them in this order.

1. Team step, not owner: when the owner says "ready to publish", the team builds four files and says when they are in `build/`: `qa_world0.rbxl`, `qa_world1.rbxl`, `qa_world2.rbxl`, `qa_world3.rbxl` (the team can do this step: `python3 -I tools/qa_projects.py --check`, then `rojo build qa.worldN.project.json -o build/qa_worldN.rbxl`).
2. **OWNER ONLY.** In Roblox Studio: File, Open from File, pick `build/qa_world1.rbxl`.
3. **OWNER ONLY.** File, **Publish to Roblox As...**, **Create new experience**.
   - Name: `Catch an Alien - Private QA`.
   - Creator: your own account.
   - Place name: `QA World 1`.
   - Do not tick anything that makes it public. Never pick the production experience.
4. **OWNER ONLY.** Open `build/qa_world0.rbxl`. File, Publish to Roblox As..., pick **Catch an Alien - Private QA**, then add a new place named exactly `QA World 0`. Do the same for `qa_world2.rbxl` (`QA World 2`) and `qa_world3.rbxl` (`QA World 3`). Spelling, capital letters and the space matter. The game finds the places by this name.
5. **OWNER ONLY.** Set it private. In Studio: Home tab, Game Settings, Permissions, Playability = **Private**. Remove any group or collaborator you did not intend. Or in a browser: Creator Dashboard, the experience, Settings, Permissions.
6. **OWNER ONLY.** Check monetization. Creator Dashboard, the experience, Monetization: no developer products, no passes, no subscriptions. Settings: Paid Access off.
7. **OWNER ONLY.** Record the ids.
   - Universe ID: the number in the dashboard URL (`.../experiences/<number>/overview`), or in Studio's command bar run `print(game.GameId)`.
   - Place IDs: Creator Dashboard, the experience, Places; each place's URL has its number. Or in each open file run `print(game.PlaceId)`.
8. **OWNER ONLY.** Take two screenshots: the Permissions page showing Private, and the Places list showing the four names.
9. **OWNER ONLY.** Send back in chat: the Universe ID, the four Place IDs, the two screenshots, and the words "QA published".

Optional, later, owner only: play on a real phone (ALPHA_TEST_SCRIPTS.md section 9), with a controller (section 10), with a second account (section 11). Add testers only with the owner's approval, through Dashboard, Permissions, collaborators.

**No code edit is needed.** `src/shared/data/QaPlaces.luau` takes no ids. The team writes the ids into the Record table in `QA_EXPERIENCE.md`.

## What the team does after step 9 (no owner action)

- Fill the Record table; read-only check of the experience's visibility if a permitted key exists.
- Run the first server tests (join, save, rejoin, travel). Result goes in the vault log.

## Constraints that stay in force

- Do not overwrite production. Not public. Verify access settings (step 5 and 8). No external testers without approval. No paid products. No real purchases. Record ids, access, build revision and rollback in `QA_EXPERIENCE.md`.
- Never open a production place in Studio and press Play with a real account: `Config.UseDataStoreInStudio = true` writes production saves. Play only from the QA experience. Check the Studio title bar shows `Catch an Alien - Private QA`.

## Status

| Area | Status | Evidence |
|---|---|---|
| Build | Ready, not run this round | `tools/qa_projects.py --check` gate; four projects carry `QaBuild`, `FieldHud`, `EconTrial` |
| Isolation | Ready by code reading; not seen on a server | audit file above |
| Access settings | Owner only | step 5, 8 |
| No monetization | Code refuses prompts; dashboard check is owner only | `Monetization.luau:700`; step 6 |
| Pass ownership in QA | Fixed in code 2026-12-24, unverified live | `Monetization.checkPasses` returns at once when `Place.IsQaUniverse()`, so no production pass is read and every QA player is a no-pass player. Confirm on the first QA session: the server log prints the skip line |
| Analytics | QA events are not sent (they print) | `Analytics.luau:46`. QA gives no dashboard data |
| Diagnostics | `/perf` allowed in QA for developer ids (`PerfProbe.luau:53`) | other instrumentation: `MEASUREMENT_PLAN.md` |
| Rollback | Ready | `QA_EXPERIENCE.md` |

## Known differences from production (tell testers)

- QA runs the development economy (`EconTrial = true`), offline cap 14400 s (release 3600), World 3 Scrap x2 (release x1), Field HUD on. Feel is not final.
- Dev chat commands (`/scrap`, `/world`) answer the developer id only.
- Robux buttons show "not live". Nothing can be bought.

## Known bugs and gaps

- Field HUD: Boost chip at 568x320, key hint on the action button, first-open Ship panel layout.
- Not done: real controller, real phone, real server, listening to sound, catch targeting on articulated Otis and Frostfang, tutorial arrow to an alien on a cliff.
- "Light Up Neon Nexus" completes with no visible change.
- Full defect list by priority: `RELEASE_READINESS.md`.

## Rollback

1. Creator Dashboard, the QA experience: set Private or Archive.
2. Code: delete `qa.*.project.json` and `tools/qa_projects.py`.
3. If a QA file was published over production by mistake: the guard acts as production; the owner republishes the production build.
