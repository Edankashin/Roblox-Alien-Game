# Round 9 report (R-ASK-018), 2026-12-20

Evidence classes:
- **Studio:** a solo play test on this Mac, real server code, memory-only profiles.
- **Headless:** `./tools/check.sh`, which passes at 7d006a6a.
- **Not done:** real Roblox servers, multiplayer, physical devices.

There are no real-phone results in this report. Nothing was uploaded or bought, and the production experience was not touched.

## 1. Private testing environment: waiting on one owner step

- **No existing tool can create the experience.**
  - Open Cloud has no "create experience" endpoint.
  - The Studio MCP's own guidance says that publishing a place is the user's File → Publish to Roblox. Its Open Cloud tool cannot upload a place file.
  - Desktop control was declined, so I did not use it.
- **Studio is the only application involved.** No Finder, browser, files or credentials are needed.
- **Separation (built and tested headless):**
  - A new experience has its own Universe ID, so DataStores, MemoryStores, messaging, analytics and badges are all separate from production.
  - QA builds (`build/qa_world0..3.rbxl`) are the production code plus a `QaBuild` attribute. QA mode needs that attribute and a universe that is neither 0 nor production (10769415131).
  - In QA mode:
    - teleports go only to the universe's own "QA World <n>" places;
    - Robux prompts are refused;
    - dev commands answer the developer ids only.
  - No code makes outside HTTP calls.
- **Steps:** `docs/production/QA_EXPERIENCE.md` has the exact owner steps (about 5 minutes), the record table and the rollback.
- **Link:** none yet, until the experience is published.

## 2. Persistence results

- **Real servers: none yet.** This needs the QA experience.
- **Studio solo:** profiles are memory-only, so a rejoin can't be proven.
- **Purchase make-good (Studio server, `/receipt` simulator):**
  - each separate duplicate payment adds 3 Steady Hands and 5 Speed Burst;
  - a replay of the same PurchaseId adds nothing;
  - a make-good cut off by a disconnect or a refused part is delivered once;
  - Scrap never moves.

  Headless specs cover a save failure, two sessions at once and a rejoin.

## 3. Multiplayer results

- **None yet.** The Studio tools start solo play only.
- A server with several clients starts from Studio's Test tab: Clients and Servers, 2 players, Start. That's an owner click, after which I can drive both clients.

## 4. World 3 progression

| Step | Status | Evidence |
|---|---|---|
| Arrival, Dot intro, first catches, worker, Tinker repair, first module, Codex | Done (round 8) | round 8 report |
| All 13 species spawn on the server | Done | console list; `r9_media/05_*` (overlapping at spawn) |
| Warden: a real 3-round catch of Hephaestron pays **HephaestronCore** (not WardenCore) | Done | this session's catch log |
| Final module and ship complete: all 5 parts on the pad, Ship 100%, the celebration prompt | Done (timers skipped with `/complete`) | `r9_media/06_w3_ship_complete.jpg` |
| Onward destination | World 4 (Emberfall) is not built, so the launch says "not published". World 3 is the current end of content. | console |
| Regression across worlds | `tests/WorldRegression.spec.luau` checks the Warden core for every world with modules. `tools/tests/test_world_regression.py` checks camp slots and array orientation. Both fail for any future world added without them. | CI |

## 5. All thirteen species

All 13 have World 3 rows, spawn tables, effects, animation families and recipe stubs, and all spawn in Studio.

| Species | Tier | Art status |
|---|---|---|
| Dot | Common | **Placeholder** (DEV ART) |
| Nori | Common | **Placeholder** |
| Benny | Common | **Placeholder** |
| Mags | Uncommon | **Placeholder**, now pale with a light (night fix) |
| Lou | Uncommon | **Placeholder** |
| Otis | Rare | Dev Part model (candidate) |
| Vivi (Voltwisp) | Rare | **Placeholder**; Vivi is Voltwisp's display name, with no new species |
| Kevin | Epic | Earlier uploaded cube model plus a dev candidate |
| Kenshi | Epic | Dev Part model (candidate) |
| Atlas | Legendary | Dev Part model; World 3 config with no scenery attached |
| Gryph | Legendary | **Placeholder**, Rooftop Chase |
| Hephaestron (Hepha) | World Warden | **Placeholder**; the Index shows the full name |
| Thothbyte | Cosmic | **Placeholder**, Meteor Shower only |

Nine of 13 are placeholders and none is visually complete. The Codex Neon page now counts 13. A separate bug was fixed: the page count used to include uncaught Secrets.

## 6. Frostfang and Otis

| Method | Blind V5 score | Mean IoU | Triangles |
|---|---:|---:|---:|
| (b) hull | 62 to 66 | 0.919 | 1,692 |
| **(e) hull + hand head** | **74, 76** | 0.917 | 3,550 |
| (f) long tusks, depth | 67 | 0.917 | 3,768 |
| (g) three-quarter carve | 72 | 0.917 | 3,694 |

- Three strategies in the silhouette-carving family have levelled off at about 75. Each reviewer names the same flaw: the three-quarter head is a box with a face on it.
- Per the directive, I stopped iterating that family.
- **Strategy (h)**, a primitive-sculpted head voxelized onto the (b) body, is running now. Its result and blind review will follow.
- **Otis is blocked:** no validated method exists to apply to it yet.
- Sheets: `media/models-v3/Frostfang/r8_method/Frostfang_methods_sheet_{e,f,g}.png` and `Frostfang_head_closeup_{e,f,g}.png`.

## 7. Wardrobe visual verification

No change since round 8:
- all 36 items visibly change the ship in Studio;
- the trail and fanfare run through a real lift;
- **each trail and fanfare still needs a check by eye.** Not done this round.

## 8. Outstanding model and animation work

- Real art for nine World 3 placeholders.
- Frostfang (h).
- Otis rebuild.
- Rigs for Hephaestron and the new species (they have none; the effects check exempts them).
- The dev Part models are 1,000 to 4,400 parts each. They are for looks only and are not shippable.

## 9. Remaining production blockers

- QA publish and multiplayer (owner clicks, section 1).
- Model fidelity: about 76 against 95.
- Placeholder art.
- World 4 not built.
- Real-device tests.
- The publish of production itself (R-LAUNCH-*), which is the owner's call.

## 10. Assessment: complexity, repetition, opportunities

- **Repetition is the real problem, not waiting** (`2026-12-20_idle_time.md`).
  - No module ever forces a wait in continuous play.
  - The 40 to 60 minute gaps are about 90% the same catch loop, with one Field Notes step about every 44 minutes.
- **The casual player can't progress.**
  - At 30 minutes a day, World 2 doesn't finish within 7 days, because of the 1-hour offline cap.
  - This is the most important design finding of the round. I recommend raising the cap (owner decision).
- **City comes alive** (`r9_media/01`–`04`):
  - It works and is cheap: 35 parts, 5 lights, per player, behind a flag.
  - My first Studio look at stage 4 washed the street white, so I toned the lights down.
  - Critique: in an always-night neon city, most things already glow, so "lit" reads weakly against "dark". It would land harder if the district started visibly dim (a darker material on existing street props until stage 1).
  - Recommendation: tie it to more, smaller Field Notes steps before rolling it out to other worlds.
- **Complexity:** the game now carries many overlapping meta systems (Peddler, Catch Rush, showers, daily quests, Mastery, Wardrobe, gifts, playtime, Habitats, visiting, mail). Each is fine on its own. Together they crowd a new player's first hour. Hide most of them until World 2.
- **My own earlier decisions, challenged:**
  - The round 8 Scrap make-good was rightly replaced.
  - Leaving the rest-screen tally as it was (round 8) is still fine.
  - Keeping five Field Notes steps per world now looks wrong, given the repetition data.
