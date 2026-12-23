# Round 13 ledger audit (2026-12-23)

Scope: BACKLOG.json (154 tasks, updated 2026-12-23), PROJECT_STATE.md, REQUIREMENTS.md, APPROVAL_QUEUE.md, ROUND_8 to ROUND_12 directives and the round 8 to 12 reports. Read only. No status was changed and nothing was run. The six T-R13-* tasks are left out of the lists below. The rows are read from the task text, not re-tested, so "stale" means the text disagrees with another file, not that the work was re-checked.

## 1. Count by status

| Status | Tasks |
|---|---|
| REVIEW | 45 |
| BLOCKED | 29 |
| DONE | 21 |
| READY | 19 |
| IN_PROGRESS | 16 (6 are T-R13-*) |
| DEFERRED | 11 (all have a written reason) |
| VERIFIED | 8 |
| PARTIAL | 5 |
| Total | 154 |

Not closed and not T-R13: 108 tasks, plus T-WORLD-004 (DEFERRED, its reason contradicts itself) = 109 listed below. Each is in one group only.

Totals by group: (a) owner 24, (b) other blocker 2, (c) ready 21, (d) REVIEW 28, (e) stale or contradictory 34.

## 2. Unfinished tasks

### (a) Blocked on the owner (24)

- T-OWN-001 Desktop handoff summary missing: export or paste it to docs/production/DESKTOP_HANDOFF.md (AQ-1).
- T-MS-007 Whole-game audit: waits on T-OWN-001.
- T-OWN-002 Ledger-check hooks: owner pastes the proposal from Decide-Now.md (AQ-3).
- T-BOARD-005 Collaborator setup, Admin.luau DeveloperUserIds: owner action (Handoff 13.1 to 13.3).
- T-BOARD-006 Five Studio plugins: owner approves the paid ones.
- T-BOARD-007 Sound picks (WardenAppear, Mount, Wiggle): owner supplies asset ids.
- T-LAUNCH-001 Publish the playtest fixes: owner runs `python3 -I tools/publish.py --apply` (AQ-5).
- T-LAUNCH-002 Release and rollback plan: owner answers its 13 open questions.
- T-LAUNCH-003 Cancel HF PRO (9 dollars a month): owner, after publish.
- T-LAUNCH-004 Open Cloud key hygiene, group, launch date, 16+ hold: owner action.
- T-LAUNCH-005 Second outside playtest: needs fixes live and testers.
- T-R9-QAPLACE Private QA experience: owner publishes build/qa_world0..3.rbxl from Studio (QA_EXPERIENCE.md).
- T-R9-MPQA Multiplayer and persistence QA: needs the QA experience and the owner's Clients and Servers click.
- T-R10-QA Cloud QA tests: same publish step.
- T-QA-011 Two real sessions (join notice, favourite): owner's live profile (B81).
- T-QA-018 Real low-end phone /perf at 1, 10, 25 aliens: owner runs it.
- T-PERF-001 Model LOD decision: needs the same phone scene.
- T-PERF-002 Client performance leftovers: need the /perf measure; phone for the final call.
- T-MS-005 Whole-roster playtest at scale: needs a real phone and a published place.
- T-MS-006 Owner review with side-by-side evidence: waits on T-MS-005.
- T-COLL-001 Gallery display slots: owner approves the new saved field.
- T-R6-PAY Paid-product audit: owner approves the StarterPack make-good; proof in a private server.
- T-R6-PERSIST Catch Rush across servers, shutdown: proof with real DataStores needs the QA experience.
- T-R12-ECONOMY Economy: owner decisions (city dim or rename, active bonus, cost pass) from the round 12 report.

### (b) Blocked on something else (2)

- T-RIG-001 FX sockets: effects check needs Studio and rigged models (T-MODEL-003 is in REVIEW).
- T-WORLD-003 Starter mount alien and mount slot UI: needs a model.

### (c) Ready, no blocker (21)

- T-QA-001 Studio queue, milestone 46: steps 4 to 6 left.
- T-QA-002 Playtime gifts: step 4 on real saves left.
- T-QA-003 Storage cap and Bay: remaining device sizes.
- T-QA-004 Cinematics: steps after skip and Legendary push left.
- T-QA-005 Music system: steps not yet run (by ear steps need a listener).
- T-QA-006 UI fit at iPhone SE and iPad: Friends panel and row faults left.
- T-QA-007 Alien list deltas, hardening: multi-client part left.
- T-QA-008 Model loader, real-currency links: unowned shop tiles left.
- T-QA-009 Rest of the 29 milestones: Mac session runs them.
- T-QA-012 Index and detail view: two text fits left.
- T-QA-014 Comfort settings: see Flashes and Shake by eye (a human looks).
- T-QA-016 Alien states: later steps of the state list.
- T-QA-017 State effect puffs: judge by eye, run /perf with flags.
- T-BOARD-001 Lighting style properties: probe done, switch left.
- T-WORLD-001 Neon Nexus pilot: sky glow, ground tiles, quest banner left.
- T-SAVE-001 Save layer: the low findings still open.
- T-MS-003 Milestone C: 46 uploads (B79) and in-game look behind Flags.CubeModels; upload script needs separate approval in auto mode.
- T-MS-004 Milestone D: close the not-seen lists under T-COLL, T-RIG, T-AUD rows.
- T-R8-WARDROBE36 Per-item trail and fanfare look on the ship.
- T-R8-MASTERYQA Studio reconnect check for Mastery Sets.
- T-R12-LAUNCH-VERIFY Set trails unseen; Streamers, Golden Rain weak; sound unheard.

### (d) Waiting in REVIEW (28)

Closed by the owner's playthrough or publish checklist:
- T-R5-SEC1, T-R5-SEC2, T-R5-ECON, T-R5-UI, T-R5-REL: done in b4e01d0d; close on the owner checklist in the release-readiness report.
- T-WORLD-006 Verdant against its board: owner playthrough (7.5 of 10).
- T-WORLD-007 Frostbyte against its board: owner playthrough (8).
- T-WORLD-008 Neon, Pearlreef, Dreamdrift: owner playthrough.
- T-WORLD-009 Emberfall, Eclipse, Starhaven: owner playthrough.

Closed by a Studio look or a named step:
- T-MS-002 Milestone B: the unseen steps listed in docs/TESTING.md "Alien states".
- T-R6-ECON Progression analysis: build the top three; the Wardrobe and Mastery pieces are below.
- T-R6-WARDROBE Wardrobe: flag, trail, fanfare look on the real hull.
- T-R6-MASTERY Mastery: Codex star UI look.
- T-R7-WARDROBE Wardrobe finish: remaining visuals check.
- T-R7-MASTERY Mastery finish: Codex card item left.
- T-RIG-002 Effects re-hung for new models: remaining species look.
- T-RIG-006 Blink for cube models: seen shut with a far camera; final look.
- T-QA-015 CaptureBar flash zone: see a near miss with Flashes on and off.
- T-QA-020 Settings footnote: one look at iPhone SE.
- T-QA-021 Text touching box edges: judged acceptable; coordinator can close.
- T-QA-022 Event chip on iPad: a second look after the fix.
- T-BOARD-003 deadcode and perf_report tails: coordinator closes.
- T-COLL-003 Collection analytics: needs a live event check.

Closed by an independent model review:
- T-MODEL-001 Part volumes: Zapfinch front and layered fan left.
- T-MODEL-003 Rig split at pivots: Levi has no part; in-game look.
- T-MODEL-007 Benchmark record: 11 cells unrecorded.
- T-MODEL-008 Landmark error: not done; needs landmarks per board.
- T-MODEL-010 Kevin, Levi, Yuki, Radish at the 5,500 cap: no blind vote, Yuki and Radish unchanged.

### (e) Stale or contradictory (34)

Models superseded by the Round 11 adoption (T-R12-MODELS DONE says the owner adopted both on 2026-12-23; the Round 13 directive confirms):
- T-R11-OTIS, T-R11-FROSTFANG BLOCKED "package not in ~/Downloads" vs PROJECT_STATE Round 12 "package verified (58 of 58), copies in reference/".
- T-R10-OTIS (IN_PROGRESS), T-R10-FROSTFANG, T-R9-FROSTFANG, T-R9-OTIS (BLOCKED), T-R8-MODELMETHOD (IN_PROGRESS), T-R8-OTIS (READY): all point to methods or candidates the Round 11 models replace.
- T-R7-OTIS, T-R7-GEOM REVIEW: candidates and scores from round 7, older than the adopted models; close with a disposition.
- T-MODEL-006, T-MODEL-009 BLOCKED "waits on part volumes" vs AQ-7 (B78: nine weak models accepted as they are) and T-MS-003.
- T-R6-MODELS REVIEW "rescore the nine changed models (sheets in progress)": unchanged since 2026-12-19.

World 3 rows superseded by T-R9-W3ROSTER DONE (13 species) and T-R9-W3PATH DONE:
- T-R5-W3 (IN_PROGRESS), T-R6-W3SYS (IN_PROGRESS, "Left: Tinker job...": the round 8 report shows the Tinker repair working), T-R8-W3-CORE, T-R8-W3-ROSTER (IN_PROGRESS), T-R6-W3ROSTER (BLOCKED, "started", and blocked on the Round 7 file that T-R7-ROSTER marks superseded).

Round 10 to 12 rows against later reports:
- T-R11-QUEUE PARTIAL "Ship panel not seen in Studio" vs round 12 report (queue card seen) and T-R12-QUEUE-CANCEL DONE.
- T-R10-CELEBRATE PARTIAL "no stats card, no skip" vs T-R11-LAUNCH-UI DONE.
- T-R11-LAUNCH-FX PARTIAL "not re-captured" vs round 12 report (real launches re-captured); fold into T-R12-LAUNCH-VERIFY.
- T-R8-REPORT READY "start" vs round8_report.md and T-R9-ZIP DONE.
- T-R6-ROADMAP REVIEW "started": no content since 2026-12-19.

Rows whose question is already answered:
- T-INT-001 "owner's decision to turn the flag on" vs AQ-18 and PROJECT_STATE "six features are on (B83)".
- T-SAVE-002 vs AQ-15 (B81) and its own note: all cases pass.
- T-SEC-001 vs AQ-6 (accepted, B82).
- T-SHOP-001 vs AQ-19 (spins swapped, B82); the live product description is still the owner's.
- T-OWN-004 vs AQ-8 to AQ-14 (settled, B82).
- T-BOARD-002 vs AQ-13 (settled).
- T-AUDIO-002 vs AQ-12 (settled).
- T-WORLD-002 "already built on 2026-12-03" (its own note).
- T-MODEL-002 vs AQ-2 (B80 cap 4,000, 5,500 for four).
- T-R7-RECEIPTS vs round 8 report (all 8 /receipt cases seen).
- T-WORLD-004 DEFERRED: its own note says "the row was wrong".

Other: PROJECT_STATE Round 12 says "Awaiting owner: adopt as leading candidates", but T-R12-MODELS says adopted; PROJECT_STATE "active-play bonus not built" is now T-R13-ACTIVE-BONUS.

## 3. Requests with no backlog task

1. ROUND_8_DIRECTIVE section 4: "Explain why the current review is using 80 as a passing score and distinguish preliminary acceptance from production-quality review." No task, and the round 8 report has no such passage.
2. ROUND_9_DIRECTIVE section 4: "Investigate supported Studio teleport testing and use it where applicable." The only teleport hit is T-R5-SEC2 (MoveGuard).
3. ROUND_9_DIRECTIVE section 5: "Investigate why the Codex currently displays Neon 1/4 and ensure the eventual denominator is correct." Round 8 report notes the overall count stays 0 until World 3 is marked built; no task.
4. Round 9 report: "Hide most of them [meta systems] until World 2" and "tie it to more, smaller Field Notes steps". PROJECT_STATE lists them as proposed owner decisions; neither is in BACKLOG or REQUIREMENTS.
5. Round 8 report design criticism: "The rest screen adds up every Scrap gain, not just income." Noted low priority; no task.
6. Round 12 report, queue: "a part ordered ahead with only the Scrap paid ... cannot be cancelled". Recorded only inside the DONE task T-R12-QUEUE-CANCEL.
7. Round 12 report, critical note 4: "a full, greyed 'Add Glowroot' button stays on a part that is already paid and assembling."
8. Round 12 report, critical note 5: "World labels draw through the HUD" (Peddler plate behind the Shop and Aliens buttons).
9. Round 12 report: "'The Peddler has landed!' banner over a launch ... Open."
10. Round 12 report, critical note 3: "Streamers, Golden Rain and the pale trails need their own particle art." The row T-R12-LAUNCH-VERIFY only notes them as weak.
11. Round 12 report, ship art: "Recommended: B first [Part-built ships] ... then A." T-R12-SHIP-ART is DONE with no follow-up row for building the ships.
12. Round 12 report, critical note 6: "The final assembly is still two hours" after the lights-on step.

## 4. Ten most valuable next items (favouring player-visible value, no owner input)

1. Close the (e) group with written dispositions (34 rows): the ledger is the contract and stale rows hide real gaps.
2. Hide the greyed "Add" button on an already-paid assembling part: players see it on every part.
3. Hide world labels (Peddler plate) behind the HUD: it shows in every screenshot and during play.
4. Fix the Peddler banner over a launch: it breaks the biggest celebration moment, and it was seen once.
5. Give Streamers, Golden Rain and the weak trails their own particle art: two of five fanfares and three of six trails are not worth their price.
6. Allow cancel of a Scrap-only ordered part: today Scrap stays committed with no way back.
7. Hide the late meta systems until World 2: the round 9 report says they crowd the first hour.
8. Run the small Studio checks in (c) that need no human eye (QA-001, 002, 003, 004, 007, 008, MASTERYQA, WARDROBE36): each closes a row.
9. Build the Part-built Frostbyte ship first: the strongest proposal, a clear upgrade over the slab, box and ball ship in every launch.
10. Check the Codex denominator for World 3 before it opens: players read the 0 / 34 count the day World 3 ships.
