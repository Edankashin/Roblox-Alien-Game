# Private QA experience (Round 9 constraints, rewritten Round 17, 2026-12-24)

Status: **not created yet.** Only the owner can create it. No tool here can: Open Cloud has no "create experience" call, and the Studio tools cannot upload a place file. The documented route is Studio's File, Publish to Roblox As.

The owner's numbered steps are in `docs/production/PRIVATE_ALPHA_CHECKLIST.md` (section "Owner steps"). This note says what the experience is and records the result.

## Constraints (unchanged since Round 9)

- Do not overwrite production. Never pick the production experience in a publish dialog.
- Not public. Playability must be Private.
- Verify the access settings after publishing, with a screenshot.
- No external testers without the owner's approval.
- No paid products, passes or subscriptions in it. No real purchases.
- Record ids, access settings, build revision and rollback below.

## What makes it separate

- A new experience has its own Universe ID. DataStores, MemoryStores, MessagingService topics, developer products and passes are per universe (a Roblox platform fact). Test saves cannot touch production saves, and production servers cannot hear QA messages.
- The four builds are the production code plus the Workspace attribute `QaBuild`, written by `tools/qa_projects.py` into `qa.world0..3.project.json`. A server is in QA mode only when that attribute is set and `game.GameId` is neither 0 nor 10769415131 (`src/shared/Place.luau:40`). In QA mode:
  - Teleports go only to this universe's own places named `QA World 0` to `QA World 3`. Production place ids are never read.
  - Robux prompts are refused (`Monetization.luau:700`). Receipts are tested with `/receipt`, a simulation.
  - Analytics events print and are not sent (`Analytics.luau:46`).
  - Dev chat commands answer the developer id list only.
- Nothing in the game calls an outside web service.
- The QA builds carry `FieldHud = true` and `EconTrial = true` (the development economy, not production values).
- Full audit with file and line evidence and the one item that was not isolated (pass ownership read; closed in code the same day, see the audit's addendum): `docs/production/reviews/2026-12-24_round17_isolation_audit.md`.

## IDs: nothing to paste into code

`src/shared/data/QaPlaces.luau` holds only the guard (production universe id), the attribute name and the place-name prefix `"QA World "`. The game finds the four QA place ids by name at run time. So the owner only has to **name the four places exactly** `QA World 0`, `QA World 1`, `QA World 2`, `QA World 3`.

The ids are still recorded here (for checks and rollback). The owner sends them in chat; the team fills the table.

## Record (fill in after publishing)

| Field | Value |
|---|---|
| Universe ID | |
| QA World 0 place id | |
| QA World 1 place id | |
| QA World 2 place id | |
| QA World 3 place id | |
| Playability / audience (screenshot saved at) | |
| Collaborators / groups | |
| Products, passes, subscriptions (must be none) | |
| Build revision (git commit of the four built files) | |
| Date and who published | |
| Private link | |

## Multiplayer in Studio (any time)

Studio Test tab, Clients and Servers, 2 players, Start. The team drives both clients with the Studio tools (see two-player checklist in `ALPHA_TEST_SCRIPTS.md`).

## Rollback

- Experience: Creator Dashboard, the QA experience, set Private or Archive. Its stores go with it. Production is untouched.
- Code: delete `qa.*.project.json` and `tools/qa_projects.py`, or set `QA_FIELD_HUD = False` / `QA_ECON_TRIAL = False` and rerun `python3 -I tools/qa_projects.py` to drop only those switches.
- If a QA file was ever published over production by mistake: the guard acts as production (no prompts refused, no dev commands). Republish the production build with the release tooling (owner action).
