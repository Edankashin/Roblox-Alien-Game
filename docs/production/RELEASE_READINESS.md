# Release readiness (persistent; created Round 17, 2026-12-24)

Update this file every round. Do not replace it. Add a dated line under "Change log" when you change a row.

Evidence labels: **Studio observed** (seen in Studio), **automated test** (headless specs, `./tools/check.sh`), **simulation** (a model, not a player), **unverified** (not seen or run). A passing test is not a verified feature. No device, controller, real server or sound was checked in any round so far.

Priorities: **P0** data loss, purchase failure, security, progression-blocking. **P1** major usability, accessibility, performance, economy, visual. **P2** polish.

Sources: `reviews/2026-12-23_round16_report.md` (sections 9 to 16), `reviews/2026-12-24_economy_round17.md`, `reviews/2026-12-24_round17_isolation_audit.md`, `PROJECT_STATE.md`, `BACKLOG.json`, `PRIVATE_ALPHA_CHECKLIST.md`.

## 1. System by system

| System | Current evidence | Open defects |
|---|---|---|
| Saves and session locking | Automated test (save and receipt specs; round 16 check: 1,773 specs, 0 failed). Studio: saves ran with API access on. Unverified: real server shutdown, two-device join, force-quit, rejoin timing (scripts 3 and 6) | P0: none known. Unverified until run on a real server. P1: seven low findings of the 2026-12-09 audit (T-SAVE-001). P2: RTBF user-id pattern (T-SAVE-003) |
| Purchases and receipts | Automated test (ReceiptMath, ProductPolicy specs). `/receipt` simulator in Studio. Unverified: any real Robux purchase, refund, receipt redelivery. QA refuses prompts, so real receipts cannot be tested there at all | P0: none known; a real purchase path is untested end to end. P1: Starter Pack sells 5 spins without odds (T-SHOP-001, blocked); Boost products' live prices read from production ids |
| Catching | Studio observed: catches in the Round 16 playthrough, catch bar fixes. Automated test: capture math. Unverified: catch targeting on articulated Otis and Frostfang; phone and controller input | P1: a Rare escaped after six presses (may be bar timing); name and rarity shown twice during a catch. P2: wheel result line |
| Spawning | Automated test. Studio observed during play. Unverified: load with many players | P1: tutorial arrow can point at an alien on a cliff (hypothesis, unconfirmed) |
| Crew and income | Studio observed: first crew moment, "+N Scrap" pops from real income. Simulation: Round 17 calibrated model (`economy_round17.md`) | P1: income looked flat after the tutorial (+156 a minute with no passes); crew income at Thrusters 38% above the model |
| Ship parts | Studio observed: Ship panel whole rows at three sizes, Sprout Hopper on the live pad behind `Flags.ShipArt`. Automated test | P1: Sprout Hopper is green on green and small; wardrobe cosmetics not applied; part-snap effects at the old block. P2: "Light Up Neon Nexus" shows no change |
| Launch and travel | Studio observed: recap card, flight in Studio (no teleport). Unverified: real cross-world teleport (Studio cannot teleport), arrival title and sound in a real flight | P0 if teleport fails and strands progress: unverified (handler exists, `Launch.luau:413`). P1: camera pitch after a Studio flight, player left on the ship collider |
| Quests | Automated test. Studio observed in play | P1: Field Notes steps are large (T-R13-GAP-04, blocked). P2: Peddler banner over launch and panels |
| Gifts and spins | Studio observed: Gifts panel at 568x320 fixed. Unverified: spin odds on a device | P1: Gifts opens by itself after the fifth catch and is dense; paid-random items need odds and the region check, verified in code only |
| UI and HUD | Studio observed: 568x320, 667x375, desktop; two flag configurations load with 0 client errors. Automated: UI and locals lint | P1: Field HUD still behind a flag; Boost chip at 568x320; "Resting" overlay costs 6.6 ms a frame; 1024x768 and modern phone sizes not captured; notice over the goal plate fixed but only at one size. P2: recap card is plain |
| Onboarding | Studio observed: first screen, first catch 1:10, tutorial end about 6:10 (no passes). Round 17: see section 3 | P1: tutorial target on unreachable terrain; the first twelve minutes held, the wall after them is the problem |
| Audio | Automated: sound policy specs. Unverified: nobody has listened to any cue; rare, crew and arrival cues wired behind `Flags.FieldHud`; Sounds-at-0 only specs | P1: all cues need human listening; Sounds at 0 unseen. T-BOARD-007: missing sound picks (blocked) |
| Performance | Studio observed: `/perf` samples, one stacked-spawn test. Unverified: any phone (T-QA-018, blocked) | P1: no real-device frame data at all; "Resting" overlay 6.6 ms |
| Accessibility | Automated: specs for Reduced Motion, catch-bar redesign. Unverified: Reduced Motion and Sounds 0 in play; comfort settings effect on screen (T-QA-014); controller focus | P1: controller focus return (needs a real controller); flash rate of the capture bar (T-QA-015); text touching box edges (T-QA-021). P0 for a young audience: none known |
| Moderation and text filtering | Automated: player-text paths use the filter in code review. Unverified in a live server | P1: unverified until a real server run; pet names and signs are not features yet |
| Analytics | Automated: `AnalyticsMath` specs. Code read: AnalyticsService only, no HttpService. QA build never sends | P1: no real dashboard data exists; QA produces none. Milestone events not seen in a live dashboard |
| QA isolation | Code read (audit 2026-12-24): data stores, memory stores, messaging, products are per universe; teleports and prompts guarded by `Place.IsQaUniverse`. Unverified: no QA universe exists | P1: pass ownership is read from production pass ids in QA (audit row 13); P1: Studio play of a production-linked place writes production saves (`UseDataStoreInStudio`). P0 if the QA files are published over production: the guard turns QA mode off, so nothing leaks, but the owner must not choose the production experience |
| Economy balance | Simulation (Round 16 and 17 models). One genuine no-pass Studio run in Round 16: Thrusters done at about 11:50, then 44,256 Scrap short at +156 a minute (about 4.7 hours idle). One genuine Round 17 no-pass playthrough on a trial economy (Life Pod 10,000): the Life Pod was reached at about 19 minutes. Later walls: Nav Array, Engine Core, all of Worlds 2 and 3 (13 flagged in the Round 17 study) | P1: Life Pod price and later walls not applied to production; Crew Combo undecided. Details in section 3 |
| Art and models | Studio observed: Otis and Frostfang articulated variants load (15 and 9 parts), motion measured. Blind review scores 74 to 82, not 95 | P1: Otis at 40 studs is a small purple shape; two-part fallback exists but a forced load failure was not run; catch targeting on articulated models not done; most of the 46 models and worlds 4 to 7 unfinished (T-MS-003, T-MS-004). P2: ship art gaps |

## 2. Open defects by priority (summary)

**P0.** None known from play. These are P0-class risks that nobody has seen run: real teleport between places; save and rejoin on a real server; server shutdown (BindToClose); a real Robux purchase and receipt. Treat each as unverified, not as passing.

**P1.** The progression wall (economy); no real-device performance data; no controller test; no sound listening; Field HUD still behind a flag; Studio-in-production save risk; Starter Pack odds (T-SHOP-001); articulated model catch targeting; tutorial target on unreachable terrain; Otis readability at 40 studs; world 4 to 7 not built.

**P2.** Wheel result line; recap card look; "Light Up Neon Nexus" no visible change; Peddler banner placement; wardrobe cosmetics; streamer and trail particle art.

## 3. Round 17 economy (in progress)

| Item | Result |
|---|---|
| Genuine no-pass playthrough, Life Pod at 10,000 | Life Pod reached at about 19 minutes, against a 4.7 hour idle wall before (Round 16 second pass). One run, trial economy, dev build. Not a production value; not applied to production |
| Life Pod price trial (7,500 / 10,000 / 12,500 / 15,000 / 20,000 / control) | Two genuine Studio runs at 10,000 (dev flag `EconTrial`): Life Pod paid at 18:09 (lucky run) and 22:16 (unlucky run). Other prices read off the same balance curves: 7,500 = 18:09 / 18:45; 12,500 = 18:09 / about 25:30; 15,000 = 18:09 / about 29:00; 20,000 = about 21:40 / about 36:00; control 45,000 = about 39 / about 71 minutes, then 60 minutes of assembly. Not played on a device, not played by a person. Report section 2 |
| Crew Combo (no reward / 15 s / 30 s / 60 s) | Built at 30 s behind `EconTrial` (capped 1,500 / 2,500 / 5,000 per payout by world). Seen paying in both genuine runs (+60 to +708). The four lengths are compared only in the model (`reviews/2026-12-24_economy_round17.md`): 30 s adds about 25% Scrap to unbroken play and about 4% to a 25-minute-a-day player. Save persistence across a rejoin is not yet observed in a live server |
| Later walls (Nav Array, Engine Core, Worlds 2 and 3) | Simulation only: `reviews/2026-12-24_economy_round17.md` section 4. Applied behind `EconTrial` (`src/shared/data/EconomyTrial.luau`): World 1 Nav Array 30,000 and 6 shards, Engine Core 90,000; World 2 parts 50,000 to 150,000; World 3 parts 150,000 to 300,000; every assembly at most 35 minutes. Nothing past the World 1 Life Pod has been played |
| Longest interval without progress, quitting points | Run 1: about 4 minutes (waiting for a third night with the Scrap already in hand), then 6.5 minutes with no rain for Storm Shards. Run 2: about 5 minutes (waiting for Scrap after the ninth crystal). Quitting points: the wait for night, the wait for rain, a part assembling at x1.0 with no crew at its station. Report section 5 |

## 4. Readiness by stage

### Personal testing (owner plays alone in Studio)

Blocking items: none.
Verdict: **ready.** Development builds exist (`tools/dev_build.sh`). Do not press Play in a place linked to the production universe (saves are real).

### Private alpha (a few invited testers, private QA experience)

Blocking items:
1. The QA experience is not published (owner only; `PRIVATE_ALPHA_CHECKLIST.md`).
2. Access (Private) and zero products are unverified until the owner sends screenshots.
3. No real-phone, controller or two-player run exists.
4. Pass ownership no longer reaches QA: `Monetization.checkPasses` returns at once in the QA universe (fixed 2026-12-24, code read only until a QA universe exists).
5. The owner has not approved any tester accounts.
Verdict: **not ready.** Becomes **ready with conditions** once items 1 and 2 are done and the testers are told that QA runs the trial economy, no purchases work and analytics are not sent.

### Closed beta (invited, public-facing build, real saves, real Robux)

Blocking items:
1. Everything under private alpha, run and passed.
2. Real server evidence for saves, session locking, shutdown and teleport.
3. A real-device performance pass on a low-end phone.
4. Real Robux purchase and receipt path tested by the owner in a controlled way.
5. Economy values chosen and applied (Life Pod price, Crew Combo) and a second genuine playthrough.
6. Field HUD decision made and the production configuration run after the last change.
7. Starter Pack odds issue resolved (T-SHOP-001).
8. Controller focus and Reduced Motion verified.
Verdict: **not ready.**

### Public soft launch

Blocking items:
1. Everything under closed beta.
2. Dashboard data from the beta: retention, funnel, crash and save-failure counts.
3. Moderation and text-filter behaviour seen on a live server.
4. Sound listened to and signed off.
5. Rollback and publish procedure rehearsed (`RELEASE_PLAN.md`); dev values reverted (offline cap, World 3 scale, candidate models, active bonus, `DevFlags` folder absent).
6. Compliance checks for paid random items (odds, `PolicyService`) seen on a live server.
Verdict: **not ready.**

### Full release

Blocking items:
1. Everything under soft launch, with a measured retention result.
2. Worlds 4 to 7 built, or the release scope reduced in writing.
3. Complete model set at the agreed quality, or a written decision to ship the current set.
4. Support, update and live-ops plan.
Verdict: **not ready.**

## Change log

- 2026-12-24 (Round 17): file created. Round 17 economy rows left as placeholders for the coordinator.
