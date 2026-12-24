# Private QA experience (Round 9, R-ASK-018 section 3)

Status: **not created yet**. It waits for the owner's on-screen step below. No tool here can create it: Open Cloud has no "create experience" call, and the Studio MCP cannot upload a place file. The documented route is Studio's File → Publish to Roblox.

## What makes it separate

- It is a **new experience**, so it gets its own Universe ID. DataStores, MemoryStores, MessagingService topics, analytics and badges are all per universe. Test saves cannot touch production saves, and production servers cannot hear QA messages.
- QA builds (`build/qa_world0..3.rbxl`, from `qa.world*.project.json`) are the production code and approved models plus the Workspace attribute `QaBuild`. A server is in QA mode only when that attribute is set **and** its universe is neither 0 nor production (10769415131). In QA mode:
  - Teleports go only to this universe's own places named `QA World 0` … `QA World 3`. Production place ids are never read.
  - Robux purchase prompts are refused. Receipts are tested with `/receipt`, a simulation.
  - The dev chat commands (`/scrap`, `/world`, `/receipt`, …) answer the team's developer ids only.
- Nothing in the game sends HTTP to any outside service (no webhooks).
- No paid products, game passes or badges are created in it.

## Owner steps (Roblox Studio only, about 5 minutes)

1. In Roblox Studio, open `build/qa_world1.rbxl` from the repo folder.
2. File → **Publish to Roblox As…** → **Create new experience**.
   - Name: `Catch an Alien - Private QA`.
   - Creator: your own account, the one that owns the production experience.
   - Leave genre and devices at their defaults. Do not tick anything that makes it public.
3. When the dialog asks for the place name, use `QA World 1`.
4. Open `build/qa_world0.rbxl`. File → Publish to Roblox As… → pick **Catch an Alien - Private QA** → **Add a new place** (or "Create new place") named `QA World 0`. Repeat for `qa_world2.rbxl` (`QA World 2`) and `qa_world3.rbxl` (`QA World 3`).
5. In Studio: File → Game Settings → Permissions. Check that Playability is **Private** (only you), and that no collaborators or groups are added. Under Security, turn on **Enable Studio Access to API Services**, so Studio play tests in these files use the QA DataStores.
6. Tell Claude "QA published". Claude then reads the ids from the open file (`game.GameId`, `game.PlaceId`), checks the universe's visibility through Open Cloud, records everything below, and starts the tests.

Do not use File → Publish to Roblox (without "As") on these builds, and never pick the production experience in the dialog.

## Multiplayer in Studio (owner click, any time)

Studio's Test tab → Clients and Servers → 2 players → Start. Claude drives both clients from there with the Studio tools (catches near each other, the same catch from two players, simultaneous collection, receipts).

## Record (filled in after publishing)

| Field | Value |
|---|---|
| Universe ID | |
| QA World 0 place id | |
| QA World 1 place id | |
| QA World 2 place id | |
| QA World 3 place id | |
| Playability / audience | |
| Build revision (git) | |
| Private link | |

## Round 16 audit and update (2026-12-23)

- The QA projects now also carry the `ReplicatedStorage.DevFlags` folder with `FieldHud = true` (`QA_FIELD_HUD` in `tools/qa_projects.py`; set it False and rerun `python3 -I tools/qa_projects.py` to test the shipped interface). `qa.world1.project.json` builds with Rojo to `build/qa_world1.rbxl` (checked, not opened or published).
- Isolation verdict and the risk list: `docs/production/PRIVATE_ALPHA_CHECKLIST.md` (section Isolation). Test scripts: `docs/production/ALPHA_TEST_SCRIPTS.md`.
- Correction to the text above: `/perf` is Studio only (`PerfProbe.Start` returns outside Studio), so it does not run in the published QA experience. Phones use Roblox's own performance stats instead (see the scripts).
- Correction: dev chat commands in QA answer `Admin.DeveloperUserIds` only (one id), so other testers cannot type them.
- Still not published. Publishing needs the owner's own action and separate permission.

## Rollback

- Code: everything is behind the `QaBuild` attribute, which only `qa.*.project.json` sets. Deleting those four files and `tools/qa_projects.py` removes QA mode. Production builds are unchanged.
- Experience: Creator Dashboard → the QA experience → make it Private or archive it. Its DataStores die with it, and production is untouched.
