# Definition of done for this release (R-V5-028)

Written 2026-12-18 from the ledger (`REQUIREMENTS.md`, `BACKLOG.json`, `PROJECT_STATE.md`, `APPROVAL_QUEUE.md`, `RELEASE_PLAN.md`). A feature is not done because a file exists, code compiles or an agent says so (`MASTER_PROMPT_V5.md` section 10). State uses only: **met**, **partly**, **not met**. "Met" needs evidence that someone can open.

## A. Requirements and ledger

| # | Item | How verified | State |
|---|---|---|---|
| 1 | Every old and new requirement has a row and a status | Read `docs/production/REQUIREMENTS.md`; count rows by status | partly: rows exist; V5 has 4 UNKNOWN (R-V5-005, -008, -013, -022), others UNKNOWN in R-ASK, R-AUD, R-GAME, R-LAUNCH |
| 2 | No task left the backlog without a written disposition | `python3` count of `BACKLOG.json` by status; every REVIEW and BLOCKED row names a reason | partly (R-V5-007, -008): 28 REVIEW, 20 BLOCKED, 11 DEFERRED, 17 READY |
| 3 | Ledger files named in V5 exist | `ls docs/production` | partly (R-V5-007): no DECISIONS or PLAYTEST_REPORT file yet |
| 4 | Root CLAUDE.md links the V5 contract | Read `CLAUDE.md` "Production ledger" | met (R-V5-006) |
| 5 | Package check passes | `cd media/alien-production-v4 && python3 verify_package.py` | met (R-V5-002, R-V5-003 DONE-VERIFIED) |
| 6 | Ranked idea backlog and approval queue | `docs/production/IDEAS.md`, `APPROVAL_QUEUE.md` | met once IDEAS.md is merged (R-V5-025); queue is current to 2026-12-16 |

## B. Species and models

| # | Item | How verified | State |
|---|---|---|---|
| 7 | Per-species status from evidence, not from reports | `docs/production/MODEL_MANIFEST.json`; sheets in `media/models-v3/<Alien>/`; `reviews/` | not met (R-V5-021, R-MODEL-001): review 3 gave 5 pass, 36 fix, 5 redo, mean 69.3 of 100 |
| 8 | Pilot gates: silhouette IoU at least 0.90, ratios within about 5%, landmark error at most 3% | `tools/voxel/hand/score.py`, `gate.py` | partly (R-V5-017, -018) |
| 9 | Independent reviewer with the V4 rubric on actual renders | `docs/production/reviews/*.md` | partly (R-V5-019): reviewer noise about 7 points |
| 10 | Geometry check on all 46 | `python3 tools/voxel/hand/geomcheck.py` | met (passes 46, 2026-12-09; rerun after any recipe change) |
| 11 | Rig split into moving parts | `media/models-v3/rig_rows.json`, `reviews/rig_parts_table.md` | partly (R-MODEL-005): 44 of 46; Kevin and Levi have none |
| 12 | Roblox import proof with a real uploaded asset | Upload one model (AQ-16), load it in Studio, screenshot | not met (R-MODEL-006): asset ids still 0 |
| 13 | Triangle cap decided and models fit | `AQ-2`; count triangles in the manifest | partly (R-MODEL-004): all 46 under 4,000, four lose parts at that cap |
| 14 | Species audio | Owner answer B83 | met as waived (R-AUD, AQ-4): ships without species sounds |

## C. Worlds

| # | Item | How verified | State |
|---|---|---|---|
| 15 | Every world at least 8.5 of 10 against its board, three fresh reviewers | Reviewer scores in `PROJECT_STATE.md` Now; pictures under `media/redesign-2026-12/` | not met (R-WORLD-018): round 9 scores 7 to 8 |
| 16 | Worlds 4 to 7 built and reachable | Studio walk of each world | partly (R-WORLD-007, built, not signed off) |

## D. Code, regression and playtest

| # | Item | How verified | State |
|---|---|---|---|
| 17 | Analysis and unit tests clean | `./tools/analyze.sh` prints `analyze: clean`; run the test runner | met at commit `992b1222` (1253 tests); rerun on the release commit |
| 18 | Scenario coverage (new player to ship, returning player, full inventory, failed capture, reconnect and so on) | Studio multi-client test per R-V5-024 list; results written to a playtest report | partly (R-V5-023, -024): no `PLAYTEST_REPORT.md` |
| 19 | Security and exploit audit items closed | `tools/` audit notes; AQ-6 (secret row replicated), AQ-14 (tap timing) | partly (T-SEC-001 and AQ-14 open) |
| 20 | Six flagged features verified in Studio (Index, detail, gallery, ship celebration, cube models, animation states) | Studio multi-client run, iPhone SE and iPad screenshots, rejoin test | partly (R-COLL, R-V4: BUILT-UNVERIFIED) |
| 21 | Save changes tested against a real data store, fresh and old profile | Method in AQ-15; Studio check of both profiles | not met (AQ-15 open; schema 20 has no way back) |

## E. Performance

| # | Item | How verified | State |
|---|---|---|---|
| 22 | 30 FPS on a real lower-end phone at 1, 10, 25 and 50 nearby aliens; p50, p95, memory, draw calls | MicroProfiler on the phone; numbers in a perf note | not met (R-PERF-001, BLOCKED: needs the owner's phone) |
| 23 | Before and after comparison | `media/models-v3/overview_export.jpg`, blind A/B results under `reviews/` | partly: models have it, game performance has none |

## F. Release

| # | Item | How verified | State |
|---|---|---|---|
| 24 | Release and rollback plan approved | `docs/production/RELEASE_PLAN.md` (R-LAUNCH-007) | partly: draft; rollback is a flag false, schema has no way back |
| 25 | Waiting playtest fixes published | Owner runs `python3 -I tools/publish.py --apply` (AQ-5) | not met |
| 26 | Funnel and retention measured only from real cohorts | `IDEAS.md` idea 2; export from Creator Dashboard | not met (R-V5-026): no cohort data in the repo; no retention claim allowed |
| 27 | Final report separates completed, tested, staged, blocked, awaiting approval, with paths and next action | Report file written at stop | not met |
| 28 | Owner review pack (pictures, scores, open questions with recommendations) | Pack under `docs/production/` or `media/` | not met |

## Tally

Items 1 to 28: **met 6** (4, 5, 6, 10, 14, 17), **partly 13** (1, 2, 3, 8, 9, 11, 13, 16, 18, 19, 20, 23, 24), **not met 9** (7, 12, 15, 21, 22, 25, 26, 27, 28).

## Only the owner can close

1. Phone performance numbers on a real phone (item 22; R-PERF-001).
2. Publish the waiting fixes and the six-feature build (item 25; AQ-5).
3. Approve or reject the schema 20 step and the real data store check (item 21; AQ-15).
4. Triangle cap (AQ-2) and uploading one model to prove the import path (item 12; AQ-16).
5. The Desktop handoff summary (AQ-1; R-V5-004, R-ASK-001).
6. Economy, spawn and monetization questions: AQ-10, AQ-13, AQ-19 and every "approval: yes" idea in `IDEAS.md`.
7. Sign-off that worlds and models are good enough where reviewers' scores plateau (items 7 and 15).
8. Supply cohort data for the funnel (item 26).
