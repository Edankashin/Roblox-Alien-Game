# Round 8 milestone report (R-ASK-017), 2026-12-20

Evidence classes, kept apart as the directive asks:
- **Studio (single client, memory-only profiles):** Roblox Studio play test on this Mac, dev build `dev.world3.project.json`. Real server code, real remotes, real catch scoring. No DataStore (Studio cannot reach one for an unpublished place), so save and rejoin are not proven here.
- **Headless:** `./tools/check.sh` (strict analysis, Luau specs, Python tests, lints). Passed at commits ac187472 and 459d06f1.
- **Not done:** real devices, multiplayer, persistence on a published place, Catch Rush across servers. Each needs a published test place; see section 9.

Nothing was uploaded, published or bought. Every model shown is a local dev Part model or a placeholder.

## 1. Playable World 3 progress

The World 3 core loop runs end to end in Studio:

| Step | Result | Evidence |
|---|---|---|
| Arrival (`/world 3`) | Neon Nexus loads: 341 props, Rooftops and Server Farm biomes, 10 key-material nodes, Field Notes with 5 steps, Hephaestron as Warden | console |
| Dot intro | The traffic light blinks out of step, and a reserved Dot hops to the catch spot (-12,-10) | `r8_media/01_dot_intro_spot.jpg` |
| First catch | Dot, Mags and Kevin caught by real server-scored catches (Perfect; Kevin after one miss). The first-catch analytics fired at 197 s | console |
| Worker | Dot sits at the Gadget Nook (+60 Scrap/min) | `02_dot_gadget_nook.jpg` |
| Confirmed work event | A real TinkerRepair 29 s later: "Dot fixed a circuit. The signs are glowing!", and the sign row lights 3, then 5 | `03_tinker_repair_toast.jpg` |
| Resources | Data Shards collected from real nodes on foot (the server checks distance; TooFar refusals seen and respected) | console |
| Ship repair | Circuit Hull: 5 Data Shards in, 200,000 Scrap paid, a 120 s assembly, then Ship 10% and the hull visible on the pad | `06_circuit_hull_built.jpg`, `05_mags_placeholder_hud.jpg` (HUD "Ship 10%") |
| Codex | Dot registered (Neon 1/4, Codex +50 Scrap) | `07_codex_neon.jpg` |
| Progression | World 3 quest "Lights On 1/10" on the HUD; balance sim reaches the last module in 5.3 h (3 seeds) | `tools/balance.py` |
| Save, rejoin | **Not proven.** Profiles are memory-only in Studio. The Tinker station is a plain `stations` row that the schema already carries, and ProfileSchema specs pass. | needs a published test place |

Two bugs were found in the walk and fixed (B86, B87):
- The Warden catch always paid WardenCore, so World 2's Frost Engine and World 3's Nexus Engine could never be finished.
- World 2 and 3 modules had no camp slot, so a repair showed nothing on the ship.

Ordinary progression needs no Epic, Legendary chase, Cosmic, weather, mount or parkour. Every gating material is an "Any" node on the Rooftops floor. The Holo Pod takes Surge Cells (B89).

## 2. The 13 World 3 aliens

| Alien | Tier | Status |
|---|---|---|
| Dot | Common | Live row and Tinker intro. Placeholder shape (DEV ART) |
| Nori | Common | Not added |
| Benny | Common | Not added |
| Mags | Uncommon | Live row. Placeholder ball (DEV ART) |
| Lou | Uncommon | Not added |
| Otis | Rare | Existing species. Dev Part model (4,416 parts); geometry rebuild waits on the method (section 5) |
| Vivi | Rare | Not added. Voltwisp and Raiju still to reconcile |
| Kevin | Epic | Live row. Earlier uploaded cube model (2026-12-14) plus a dev Part model. New signature "Iris" |
| Kenshi | Epic | Existing species. Dev Part model; Studio showed it sideways once, but the file faces +Z (a test was added; `EXTRA_YAW` is the hook if it recurs) |
| Atlas | Legendary | Existing species. Dev Part model. World 3 staging with no scenery attached: not done |
| Gryph | Legendary | Not added (Rooftop Chase) |
| Hephaestron | World Warden | Live row, shown as "Hepha" (B88), no model (DEV ART). The Warden catch now pays HephaestronCore |
| Thothbyte | Cosmic | Not added (Meteor Shower) |

## 3. Dot, Mags and Kevin in the world

- Dot: `01_dot_intro_spot.jpg`, `02_dot_gadget_nook.jpg`.
- Kevin: `04_kevin_server_farm.jpg`, a white eyeball with purple and yellow rings, in the Server Farm.
- Mags: `05_mags_placeholder_hud.jpg`, where it is the dark ball at the back. It is a placeholder, and it reads badly at a distance at night. This is a real art gap.

## 4. First catch through first ship repair

See the table in section 1. Order of events from the console:
1. CircuitHull paid (Sink 200,000).
2. ModuleComplete CircuitHull, FirstModuleSeconds 151.
3. Catch Dot, perfect.
4. Codex +50.
5. FirstCatchSeconds 197.
6. Tinker repair toast.

## 5. Frostfang method comparison

Full study: `2026-12-20_model_method_study.md`. Sheets: `media/models-v3/Frostfang/r8_method/Frostfang_methods_sheet.png` (reference, previous, r7 and three new methods in six views) and `..._components.png`.

Why the side and rear views failed:
- r7 is 10% too narrow (side IoU 0.67 against 0.81 for the old export).
- The eyes sit 8 points low and the nose 10 points low.
- The tusks are 1.8 times too far apart.
- r7 takes no colour from the board.
- The old pipeline streaked front colour onto the sides.
- The board's orthographic views disagree with each other by about 3 px per cube.

Mean silhouette IoU:

| Method | Mean IoU |
|---|---|
| Previous export | 0.74 |
| r7 | 0.73 |
| (b) calibrated hull | 0.92 |
| (c) components | 0.73 |
| (d) hybrid | 0.84 |

## 6. Scores (independent blind reviewers on RUBRIC_V5)

Two reviewers scored the sheets without seeing the study, the IoU table or earlier scores.

| Method | Reviewer A | Reviewer B | Worst defect (both agree) |
|---|---|---|---|
| Previous export | 53 | 45 | Holey silhouette; the tusks are a yellow slab |
| r7 hand build | 57 | 42 | Flat face, no ears, stub tusks, sparse mane |
| (b) calibrated hull | **66** | **66** | Face is mush; tusks and ears lost |
| (c) components | 58 | 50 | Lumpy, narrow front; face mush |
| (d) hybrid | 64 | 58 | Face mush, streaky three-quarter view |

Both reviewers rank (b) first. Both say no method passes the signature check, because none has the long pale sabre tusks or a readable face. Both recommend the same change: hull for volume, plus a separately built head with hand-placed tusks, eyes, brows, nose and ears at the board's measured positions (+10 to +14 points estimated).

The method changes accordingly. Pure hand builds and component-only builds are dropped as the base. The best is still about 66 against the 95 target, and this report does not lower that standard. My view: 95 is not reachable from these boards, whose own views disagree, so measured IoU of at least 0.90 is the hard gate and the rubric score is the guide.

## 7. Earlier unfinished requirements

| Item | Status |
|---|---|
| R-ASK-016 Option 1 World 3 | In progress (sections 1 and 2) |
| Don't upload the 21 recolours | Held; nothing uploaded |
| RadarMk1Unlock not repeatable, local receipts only | Done: 8 Studio receipt scenarios pass (B85) |
| Otis optimisation | Under the cap since round 7; geometry rebuild waits on section 5 |
| Wardrobe | 36 of 36 visible on the ship in Studio. The trail and fanfare emitter run through a real lift. Each trail and fanfare still needs a check by eye |
| Mastery and Sets | Headless specs pass (combined Sets pay once; a page with no reward stays unclaimed). Studio reconnect check not done |
| Star 1 luck | Documented and verified: 1.05x on non-Common shares, Rare 15% to 15.75%, cap 8, not +5 points (`2026-12-20_star1_luck.md`) |
| Gifted and hatched stars | Studio-checked in round 7; the same rule applies |
| Mobile, cross-world saves, Catch Rush across servers | Not done (needs devices and a published place) |
| R-PERF-008 rejoin, R-PERF-010 phone profiling, R-LAUNCH-* | Still BLOCKED on publishing, which is the owner's call |
| R-ASK-001 / R-V5-004 Desktop handoff | Still BLOCKED (owner action) |

## 8. Blockers

- **Save and rejoin, multiplayer, devices and cross-server Catch Rush** can't be proven without a published test place. Studio has no DataStore or MemoryStore here.
- **Model quality:** 66 against 95. Section 5 gives the next method. It costs a per-alien head build.
- **Nine World 3 aliens** have no rows yet: Nori, Benny, Lou, Vivi, Gryph and Thothbyte, plus Atlas staging, Hephaestron art and Mags art. Undercity has no species yet.
- **Performance:** the dev Part models have 1,000 to 4,400 parts each. They are for looks only and must not ship.

## 9. Actions that need the owner

- Whether to make a **private test place** (an unlisted copy) for save, rejoin, multiplayer and phone checks. That would be a publish, so it waits for your approval.
- Whether the Radar make-good stays at **1,500 Scrap** or switches to Steady Hands plus Speed Burst (see B85).
- Whether **"Hepha"** is the right short name for Hephaestron, or the 10-character rule should change.
- Vivi: keep it as a new alien, or fold it into Voltwisp or Raiju?

## 10. Independent assessment

- **Good:**
  - World 3's loop is real, not a mock-up: real catches, a real worker event, real nodes and a real module.
  - The walk found two progression-breaking bugs that tests missed, and both are fixed.
  - The make-good logic survives every failure case I could simulate.
- **Weak:**
  - World 3 is still mostly placeholder. Dot and Mags are shapes, and Mags reads badly at night.
  - Over half the roster is missing.
  - Models are about 30 points from the target. The blind reviews show the face is the problem every time, not the volume.
- **Design criticisms:**
  - The 1,500 Scrap make-good is a Robux-to-Scrap path in all but name, which conflicts with the one-currency rule.
  - The rest screen adds up every Scrap gain, not just income, so in Studio it inflated with the simulated make-goods. In live play a resting player gains only income. Low priority, noted.
  - The overall Codex count ("Species caught 0 / 34") stays at 0 in World 3 until World 3 is marked built. That is correct now, but confusing on the day World 3 opens unless the flag flips with it.
- **Next, in order:**
  1. Frostfang hull with a hand head, then re-review blind.
  2. Apply it to Otis.
  3. Add the remaining six World 3 species as DEV ART rows.
  4. Studio Mastery reconnect check.
  5. A test place, if you approve it.
