# Ranked idea backlog (R-V5-025)

Written 2026-12-18 by a build worker; the coordinator merges it into the ledger. Ideas are for after launch. Nothing here is built, approved or measured.

## How to read this

- Rank is benefit over cost, highest first. Scores are 1 to 5 (benefit 5 = large; cost 5 = expensive). Rank score = benefit / cost.
- **Basis** says where the benefit claim comes from: a repo file (cited) or *judgment* (my reasoning, no evidence yet).
- Project rules hold for every idea: one currency, Scrap, never sold for Robux; no second premium currency; paid random items show per-item odds that sum to 100%, have no dud outcome and are hidden where `PolicyService.ArePaidRandomItemsRestricted` is true; the server decides every outcome; no punitive streaks, forced waits, manipulative scarcity or hidden odds (`MASTER_PROMPT_V5.md` section 5).
- **Owner approval: yes** for anything touching economy, rarity, spawn odds, monetization, saves, publishing or player-data collection. Those go to `APPROVAL_QUEUE.md`; the rest can ship as reversible polish.
- No live retention claim may be made without real cohort data (`MASTER_PROMPT_V5.md` section 10). Every success measure below uses only analytics the game already has (R-V5-026); none adds telemetry.

## Ranking

| Rank | Idea | Benefit | Cost | Score | Approval |
|---|---|---|---|---|---|
| 1 | First-ten-minutes funnel review and skippable early beats | 5 | 2 | 2.5 | partly |
| 2 | Funnel view from existing analytics | 4 | 2 | 2.0 | no |
| 3 | Reduced-motion and accessibility pass | 3 | 1 | 3.0 | no |
| 4 | Phone performance budget and far LOD | 4 | 3 | 1.3 | AQ-2 |
| 5 | Welcome Week tuning (save-for-next-session boosts) | 4 | 2 | 2.0 | yes |
| 6 | Planet-set completion reveals a guaranteed Legendary nest | 4 | 3 | 1.3 | yes |
| 7 | Ship-complete and Index moments polish | 3 | 2 | 1.5 | no |
| 8 | Alien of the Week (weekly rotation, then vaulted) | 4 | 3 | 1.3 | yes |
| 9 | Co-play Field Notes step | 3 | 2 | 1.5 | yes (AQ-13) |
| 10 | Capacity and cosmetic shop only (storage, camp decor) | 3 | 2 | 1.5 | yes |
| 11 | Photo mode for owned aliens | 3 | 2 | 1.5 | no |
| 12 | Offline-return summary clarity | 3 | 1 | 3.0 | no |
| 13 | Separate alert volume (AQ-12) | 2 | 2 | 1.0 | yes (save schema) |
| 14 | Home planet as visible record of progress | 4 | 5 | 0.8 | yes |
| 15 | Monthly themed overlay event (reuse worlds) | 4 | 4 | 1.0 | yes |
| 16 | Community goal counter weekend | 3 | 3 | 1.0 | yes |

The table is sorted by the judgment of rank, not strictly by score: ideas 3 and 12 score highest but are small, and idea 1 and 2 come first because every later experiment depends on knowing where players drop. Treat 1 and 2 as the gate for the rest.

## The ideas

### 1. First-ten-minutes funnel review and skippable early beats
- **Benefit (5).** "The first ten minutes decide D1"; tycoon hits front-load unlocks (`reports/Roblox alien collection game design.md`, retention section; `research_notes/Roblox alien collection game design/roblox_platform_trends.md`). The design already targets a Skip on the crash opener and a 30 s Hull Frame (R-WORLD-011).
- **Feasibility.** High: client and tutorial copy only for the review. Changing Hull Frame cost or timers is an economy change.
- **Cost (2).** Playtests with strangers plus small UI fixes.
- **Risk.** Over-guiding makes experienced players feel talked down to; mitigate with Skip everywhere.
- **Dependencies.** Idea 2 (to see the funnel); R-V5-024 scenario list.
- **Experiment.** Tester sessions (five strangers, screen recorded, with consent) before and after. Success: median time to first catch and to first assignment drops, and no tester stalls over 60 s without a prompt. Rollback: revert the tutorial commit; flags in `data/Flags` for any new beat.
- **Approval.** Copy, UI and Skip: no. Timers or costs: yes.

### 2. Funnel view from existing analytics
- **Benefit (4).** Needed for R-V5-026; without it every other idea is guesswork. Basis: judgment, and the master prompt's analytics clause.
- **Feasibility.** High if the existing `AnalyticsService` events cover first catch, assign, ship, world 2. Gaps are listed, not filled with new telemetry.
- **Cost (2).** A script that reads exported counts; no game change.
- **Risk.** Small cohorts mislead; label counts, never infer retention without D1/D7 data.
- **Dependencies.** Real player cohort data (owner exports from the Creator Dashboard).
- **Experiment.** Success: a one-page funnel with counts per step and dates. Rollback: none needed (read only).
- **Approval.** No, provided no new event is added. A new event is a data-collection change: yes.

### 3. Reduced-motion and accessibility pass
- **Benefit (3).** Comfort settings are part of V4 (R-V4 series); AQ-17 notes camp workers and companions ignore Reduced motion. Basis: judgment plus AQ-17.
- **Feasibility.** High.
- **Cost (1).** Make two renderers read the existing setting; check colour-blind rarity (shape or label beside colour).
- **Risk.** Very low.
- **Dependencies.** None.
- **Experiment.** Success: with the setting on, no looped bob in camp (Studio step: toggle, watch camp for 30 s); iPhone SE and iPad screenshots show rarity labelled without colour. Rollback: revert commit.
- **Approval.** No (a new saved setting would be yes; AQ-17 reuses the existing one).

### 4. Phone performance budget and far LOD
- **Benefit (4).** A game that drops frames loses the stranger in minute three. Basis: judgment; R-PERF-001 asks for 30 FPS on a lower-end phone, and no number exists yet.
- **Feasibility.** Medium: needs a real phone.
- **Cost (3).** Profiling, a lighter far LOD for the 46 split models, a triangle cap decision (AQ-2).
- **Risk.** Lower detail could undo the board-accurate look; keep the hero mesh for close views and the detail view.
- **Dependencies.** Owner's phone and AQ-2; R-MODEL-004.
- **Experiment.** Success: p50 at least 30 FPS at 25 and 50 nearby aliens on the phone, recorded with the MicroProfiler. Rollback: LOD switch in data, off by default.
- **Approval.** Triangle cap: yes (AQ-2).

### 5. Welcome Week tuning (save-for-next-session boosts)
- **Benefit (4).** Research: boosts "players want to fully use and save until their next session" are the return hook; seven days by days played, not streaks (`docs/GAME_DESIGN.md` section 11, citing the report).
- **Feasibility.** High: values live in `data/Gifts`.
- **Cost (2).** Data edits plus tests.
- **Risk.** Gift value inflates the economy; Day 7 egg must show odds (already required).
- **Dependencies.** Idea 2 for the day-2 return count.
- **Experiment.** Success: share of players who open a second session within 7 days is higher for the changed gift order than for the current, on real cohorts. Rollback: restore the old `Gifts` table (one file).
- **Approval.** Yes (economy).

### 6. Planet-set completion reveals a guaranteed Legendary nest
- **Benefit (4).** Two deterministic layers protect players who never roll well; completing a planet's Rares reveals a Legendary nest (`reports/Roblox alien collection game design.md`, rarity section; `research_notes/Roblox alien collection game design/collection_rarity_mechanics.md`).
- **Feasibility.** Medium: new server spawn path.
- **Cost (3).**
- **Risk.** Players may camp the nest; cap per day and keep it a single encounter.
- **Dependencies.** Verified spawn code and Index set progress.
- **Experiment.** Success: more players finish a planet's Rares (counts) with no rise in negative feedback. Rollback: Config flag off.
- **Approval.** Yes (spawn odds, rarity).

### 7. Ship-complete and Index moments polish
- **Benefit (3).** Short, skippable celebration is in the objective; features are built behind flags (R-COLL series, BUILT-UNVERIFIED). Basis: judgment.
- **Feasibility.** High after the Studio multi-client check.
- **Cost (2).**
- **Risk.** Celebration length; keep a Skip and honour Reduced motion.
- **Dependencies.** Studio verification of the six flagged features.
- **Experiment.** Success: five testers skip or finish the celebration without confusion; no duplicate reward on rejoin. Rollback: flag false in `data/Flags`.
- **Approval.** No (no reward added).

### 8. Alien of the Week
- **Benefit (4).** Every Grow a Garden record was an event; weekly exclusives that leave after seven days (`docs/GAME_DESIGN.md` section 12, citing the report).
- **Feasibility.** Medium: one species, one date switch, vault afterward.
- **Cost (3).** Needs a model that passes review.
- **Risk.** Scarcity pressure on children; the brief forbids manipulative scarcity. Fix: show a countdown only in a calm line, return the alien later, never sell it for Robux.
- **Dependencies.** Reviewed models; server clock.
- **Experiment.** Success: more weekly active catchers with unchanged complaint counts. Rollback: stop the rotation, the alien stays catchable.
- **Approval.** Yes (spawn, rarity).

### 9. Co-play Field Notes step
- **Benefit (3).** Social structure research favours shared, visible collections (`research_notes/Roblox alien collection game design/multiplayer_social_structure.md`).
- **Feasibility.** Medium. **Cost (2).**
- **Risk.** Single players feel locked out; AQ-13 recommends "faster with a party", not required.
- **Dependencies.** AQ-13 answer.
- **Experiment.** Success: completion time lower with a party, equal-or-better solo completion rate. Rollback: step table row removed.
- **Approval.** Yes (game design change).

### 10. Capacity and cosmetic shop only
- **Benefit (3).** "Keep randomness in the free loop and sell certainty, capacity and cosmetics" (`reports/Roblox alien collection game design.md`, monetization section). Sub-50 Robux items convert best (same report, as cited there).
- **Feasibility.** High. **Cost (2).**
- **Risk.** Capacity gates that feel punishing; keep the free cap generous. Starter Pack spins (AQ-19) must pass the paid random items rule first.
- **Dependencies.** AQ-19; playtest results (R-WORLD-014: shop only after playtest).
- **Experiment.** Success: purchases are cosmetic or capacity only, with no complaint about fairness. Rollback: remove the product from the shop table.
- **Approval.** Yes (monetization).

### 11. Photo mode for owned aliens
- **Benefit (3).** The detail view already exists behind a flag; a clean frame invites sharing. Basis: judgment.
- **Feasibility.** High, client only. **Cost (2).**
- **Risk.** Secret aliens must not leak; take photos only of owned aliens.
- **Dependencies.** `AlienDetail` flag verified.
- **Experiment.** Success: no secret leak in a test with an unowned Secret. Rollback: flag.
- **Approval.** No (no data leaves the device).

### 12. Offline-return summary clarity
- **Benefit (3).** Return is "always a chest and often a snapped-on part" (`docs/GAME_DESIGN.md` section 11). A clear first screen on return reinforces it. Basis: judgment.
- **Feasibility.** High. **Cost (1).** Strings and layout.
- **Risk.** None beyond screen clutter.
- **Dependencies.** None.
- **Experiment.** Success: testers name what they earned after one look. Rollback: revert strings.
- **Approval.** No (numbers unchanged).

### 13. Separate alert volume (AQ-12)
- **Benefit (2).** Comfort; today alerts follow effects volume.
- **Feasibility.** Medium (new saved setting, schema step). **Cost (2).**
- **Risk.** Save migration; only after AQ-15 is settled.
- **Experiment.** Success: new profile and old profile both load. Rollback: schema has no way back, so ship only with a flag.
- **Approval.** Yes (saves). Recommendation in the queue is "not now".

### 14. Home planet as visible record of progress
- **Benefit (4).** Bloxburg's house is "a visual record of progress" (`reports/Roblox alien collection game design.md`, social section). **Cost (5).**
- **Feasibility.** Low until worlds reach 8.5 and models pass.
- **Risk.** Scope creep; second persistent state in saves.
- **Experiment.** Success: players visit their home planet in sessions after the first week (counts). Rollback: hide the entry point.
- **Approval.** Yes (saves, new mechanic).

### 15. Monthly themed overlay event
- **Benefit (4).** Theme layered over existing worlds (`docs/GAME_DESIGN.md` section 12). Basis: report.
- **Cost (4).** Sky, decor, quest track, two or three aliens.
- **Risk.** Seasonal mutation odds must be shown and cosmetic; no paid luck.
- **Experiment.** Success: event-window sessions per player rise and the quest track completes for most active players. Rollback: end the window; keep the cosmetics owned.
- **Approval.** Yes.

### 16. Community goal counter weekend
- **Benefit (3).** Live record attempts are the Admin War pattern (`docs/GAME_DESIGN.md` section 12). **Cost (3).**
- **Risk.** Needs a global counter service and a player base large enough to matter.
- **Experiment.** Success: goal met with no server errors. Rollback: stop the counter.
- **Approval.** Yes (new mechanic, global state).

## Not recommended

- Login streaks, forced waits, pay-to-skip timers, paid luck boosts, a second currency, stealing from other players. These conflict with the brief, with `CLAUDE.md` or with the research (`reports/Roblox alien collection game design.md`, social section).
