# Owner playtest feedback

The central record of the owner's own playtesting feedback (R-ASK-027, 2026-12-24). Every item the owner reports is
filed here the same turn, under one of the ten categories below, and keeps its ID for good.

## How this file works

- **ID**: `OF-<category code>-<number>`, for example `OF-BUG-001`. Numbers count up inside a category and are never
  reused, even when an item is closed or merged. A merged item stays in place with `Status: DUPLICATE of <ID>`.
- **Priority**: `P0` data loss, purchase failure, security or a progression block; `P1` major usability,
  accessibility, performance, economy or visual problem; `P2` polish and enhancements. The same scale as
  `RELEASE_READINESS.md`. The owner's own word on priority wins over the coordinator's reading.
- **Status**: `NEW` (filed, not looked at) → `TRIAGED` (cause or plan known) → `IN PROGRESS` → `FIXED, NOT VERIFIED`
  (code changed, not seen working in play) → `VERIFIED` (seen working in play by the coordinator) → `OWNER CONFIRMED`
  (the owner saw it and agrees). Also `WON'T DO` (with the owner's agreement only), `DUPLICATE`, `NEEDS OWNER`
  (a question back to the owner) and `PRESERVE` (for things the owner likes: a standing rule, not a task).
- **Implementation history**: one dated line per event, appended, never rewritten: filed, triaged, each commit that
  touched it (short hash), each check and what it showed, each owner reply.
- The owner's words are quoted exactly in **Owner said**. The coordinator's reading goes in **Reading**, labelled as
  such.
- Items from a package digest also carry the package's own id (`O01` to `O22` for Round 18) in the title, so either id finds them. Each item separates the owner's observation, the verified cause, the proposed fix, the build, the evidence and the owner's retest; a change can be ready for review without being owner-approved.
- Items that become work also get a `BACKLOG.json` task whose id is written in the item.

### Item template

```
### OF-XXX-000: short title
- Priority: P1
- Status: NEW
- Session: S1 (2026-12-24, build/owner_default.rbxl)
- Where: world, screen or moment
- Owner said: "exact words"
- Reading: the coordinator's interpretation, if any is needed
- Backlog: T-...
- Implementation history:
  - 2026-12-24 filed
```

## Playtest sessions

| Session | Date | Build | Configuration | Notes |
|---|---|---|---|---|
| S2 | 2026-12-25 | `build/owner_r18_default.rbxl` | World 1, fresh in-memory save, no passes; FieldHud, EconTrial, StudioNoPasses, Round18 on | The Round 18 first-play pass. Played by the owner 2026-12-25; eight criticisms filed from the Round 19A directive (OF-GAME-004, OF-UI-006, OF-VIS-003, OF-WORLD-006 to 008, OF-ALIEN-002, OF-SND-003) |
| S1 | 2026-12-24 | `build/owner_default.rbxl` (commit `51156a5f` plus `dev.ships.project.json`) | World 1, fresh in-memory save, no passes; FieldHud, EconTrial (Life Pod 10,000, Crew Combo 30 s), StudioNoPasses on; articulated models ("art"); ShipArt off | Prepared and verified; awaiting the owner's first feedback |

## Summary

| ID | Title | Category | Priority | Status |
|---|---|---|---|---|
| OF-UI-001 | O01: Unexplained Play underfoot, landing pad and Go message | UI and controls | P1 | VERIFIED |
| OF-GAME-001 | O02: No sense of location or purpose | Gameplay | P1 | VERIFIED |
| OF-VIS-001 | O03: Blue-gray UI lacks appeal | Visual design | P1 | AWAITING OWNER |
| OF-VIS-002 | O04: Yellow square currency | Visual design | P1 | VERIFIED |
| OF-UI-002 | O05: Coordinates and plus/line unclear | UI and controls | P1 | VERIFIED |
| OF-UI-003 | O06: Collection looks plain | UI and controls | P1 | TRIAGED |
| OF-GAME-002 | O07: First reveal lacks excitement | Gameplay | P1 | VERIFIED |
| OF-UI-004 | O08: Optimize unclear | UI and controls | P1 | FIXED, NOT VERIFIED |
| OF-UI-005 | O09: Fuse empty state unhelpful | UI and controls | P1 | FIXED, NOT VERIFIED |
| OF-WORLD-001 | O10: Picnic Table, Triage Bench and Glow Flower unclear | World design | P2 | FIXED, NOT VERIFIED |
| OF-WORLD-002 | O11: Tents smaller than player and props crowd each other | World design | P1 | VERIFIED |
| OF-WORLD-003 | O12: Rectangular trees, blank cliffs, flat lawn | World design | P1 | AWAITING OWNER |
| OF-WORLD-004 | O13: Wreck and large structure unrecognizable | World design | P1 | AWAITING OWNER |
| OF-WORLD-005 | O14: Confirm Wreck Plate label | World design | P2 | FIXED, NOT VERIFIED |
| OF-ALIEN-001 | O15: Arbitrary spawns | Alien designs | P1 | TRIAGED |
| OF-SND-001 | O16: Inappropriate floating | Sound and animation | P1 | AWAITING OWNER |
| OF-GAME-003 | O17: Common catch timing too hard, especially Pip | Gameplay | P1 | FIXED, NOT VERIFIED |
| OF-BUG-001 | O18: Proximity seems to force catch | Bugs | P0 | VERIFIED |
| OF-BUG-002 | O19: No catch exit | Bugs | P0 | VERIFIED |
| OF-SND-002 | O20: Possible rain travels sideways too fast and only appears on surfaces | Sound and animation | P2 | TRIAGED |
| OF-PROG-001 | O21: Storm Shard unclear | Progression | P2 | FIXED, NOT VERIFIED |
| OF-PROG-002 | O22: Weak early motivation | Progression | P1 | AWAITING OWNER |
| OF-GAME-004 | Overall purpose of the game still unclear to a new player | Gameplay | P1 | AWAITING OWNER |
| OF-UI-006 | Objective icon looks extremely basic and is incorrectly positioned | UI and controls | P1 | AWAITING OWNER |
| OF-VIS-003 | UI lacks professional artwork | Visual design | P1 | AWAITING OWNER |
| OF-WORLD-006 | Map feels too small | World design | P1 | AWAITING OWNER |
| OF-WORLD-007 | Outer map excessively open | World design | P1 | AWAITING OWNER |
| OF-WORLD-008 | Environment lacks meaningful exploration | World design | P1 | AWAITING OWNER |
| OF-ALIEN-002 | Aliens appear randomly placed in fields | Alien designs | P1 | AWAITING OWNER |
| OF-SND-003 | Ground-based creatures appear to float | Sound and animation | P1 | AWAITING OWNER |
| OF-WORLD-009 | Edge in 11 to 16 s may still feel too small; scale targets to evaluate | World design | P1 | AWAITING OWNER |
| OF-WORLD-010 | Terrain part count: ratio misreported, optimise terrain cost | World design | P1 | AWAITING OWNER |
| OF-ALIEN-003 | Habitats must not guarantee a Rare or better alien | Alien designs | P1 | AWAITING OWNER |
| OF-GAME-005 | How to Play entry in the Menu | Gameplay | P1 | AWAITING OWNER |
| OF-VIS-004 | Compare against Opening.png, Outer-loop.png and Shuttle.png on real screenshots | Visual design | P1 | AWAITING OWNER |

## Bugs (`OF-BUG`)

### OF-BUG-001 (O18): Proximity seems to force catch
- Priority: P0 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O18; the owner's original words were not supplied): "Proximity seems to force catch. Reproduce with inputs logged and require an intentional press."
- Verified cause: Space and controller A (jump) were bound to start a catch; a touch-down on an alien started one; the target was re-picked at press time; nothing re-armed after a panel closed.
- Fix made (behind `Flags.Round18`): Only a fresh E / X / tap on the Catch pill starts a catch, on the alien the prompt named (`CatchGate`, `init.client`).
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Play log 2026-12-25: 32 s in range with no start, Space only jumped, E started (`after/catch_input_log.txt`).
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-BUG-002 (O19): No catch exit
- Priority: P0 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O19; the owner's original words were not supplied): "No catch exit. Add a reachable, penalty-free cancel with immediate control recovery."
- Verified cause: No exit existed in the capture bar.
- Fix made (behind `Flags.Round18`): Leave button plus Q, Backspace and controller B; the server cancels with no reward, no penalty and no re-roll; a 0.75 s lock stops an accidental restart; re-entering within 120 s resumes the same catch.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/02_capture_bar_with_leave.jpg`; log shows cancel, `start_refused reason_locked`, then `resumed_true`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

## Visual design (`OF-VIS`)

### OF-VIS-001 (O03): Blue-gray UI lacks appeal
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: IN PROGRESS
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O03; the owner's original words were not supplied): "Blue-gray UI lacks appeal. Use the chosen cream, plum and mint console with consistent visual hierarchy."
- Verified cause: The HUD used the blue-grey block kit.
- Fix made (behind `Flags.Round18`): Cream and plum console kit (`UI/ConsoleKit`, `Theme.Console`) on the objective plate, Scrap counter, Catch pill, Menu pill, Skip and the discovery card. The capture bar, Leave button and every panel still use the old kit (Round 19).
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/01_first_view.jpg`, `docs/production/reviews/r18_media/compare/first_view__before_after_concept.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status IN PROGRESS (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-VIS-002 (O04): Yellow square currency
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O04; the owner's original words were not supplied): "Yellow square currency. Identify it first. For Scrap prototype a beveled gold mechanical token with bolt cutout, orange edge and plum silhouette, legible at actual HUD size."
- Verified cause: The Scrap icon was a placeholder square (`iconSquare` in `buildScrapPill`).
- Fix made (behind `Flags.Round18`): A drawn Scrap token (orange coin with a hex hole).
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/01_first_view.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-VIS-003: UI lacks professional artwork
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "The UI lacks professional artwork."
- Reading: Console kit pieces and icons are built from rectangles and strokes. The owner also wrote: "Do not imitate professionally illustrated graphics using crude arrangements of rectangular UI elements." Follows OF-VIS-001.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

### OF-VIS-004: Compare against Opening.png, Outer-loop.png and Shuttle.png on real screenshots
- Priority: P1 (owner feedback on the Round 19A interim report; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: none (written feedback of 2026-12-25 on the Round 19A interim report, R-ASK-030; not from a play session)
- Where: World 1 (Verdant)
- Owner said: "The supplied Opening.png and Outer-loop.png are important visual targets. Compare them directly against actual Studio screenshots. Do not assume that successful server checks mean the visual implementation is satisfactory. Inspect the illustrated icons at actual gameplay size. Compare your existing icon against Shuttle.png. Independently critique the terrain, vegetation, lighting, environmental composition, creature placement, UI and overall polish. Implement targeted improvements following that review."
- Reading: Extends OF-VIS-003 and OF-UI-006.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A resume message (`docs/production/ROUND_19A_DIRECTIVE.md`)

## UI and controls (`OF-UI`)
- 2026-12-26: matched before/after shots, Shuttle.png used as supplied, independent critique filed (scores 3 to 7 of 10; lighting, plateaus, bare lawns worst). Plum silhouettes and far sea added after it. Remaining gaps in the report section 9. AWAITING OWNER.

### OF-UI-001 (O01): Unexplained Play underfoot, landing pad and Go message
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O01; the owner's original words were not supplied): "Unexplained Play underfoot, landing pad and Go message. Record initial route and starting place. One understandable next action."
- Verified cause: The yellow-green square was the `CampSpawn` SpawnLocation; "Go" was tutorial string TUT_3_FIELD; no "Play" text exists in the repo (it was Studio's own). The world also streamed in under the player for about six seconds.
- Fix made (behind `Flags.Round18`): Spawn pad hidden on the client; the loading screen now stays until the crash arrival is ready; the objective plate replaces the "Go" banner.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/arrival_normal.mp4`, `docs/production/reviews/r18_media/after/arrival_sheet.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-UI-002 (O05): Coordinates and plus/line unclear
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O05; the owner's original words were not supplied): "Coordinates and plus/line unclear. Trace intent, move diagnostics out of player view, explain actionable controls."
- Verified cause: The heading strip showed degrees; the plus badge was the key-hint plate.
- Fix made (behind `Flags.Round18`): Compass hidden under the flag; a keycap ("E") sits inside the Catch pill and is hidden on touch.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/01_first_view.jpg`, `docs/production/reviews/r18_media/after/13_667x375_first_view_touch_menu.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-UI-003 (O06): Collection looks plain
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: TRIAGED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O06; the owner's original words were not supplied): "Collection looks plain. Larger portraits, selected 3D preview, working state and mastery, protect secret identities."
- Verified cause: Not changed this round.
- Fix made (behind `Flags.Round18`): Planned for Round 19 (`ROUND_19_21_PLAN.md`).
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: none
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status TRIAGED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-UI-004 (O08): Optimize unclear
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: FIXED, NOT VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O08; the owner's original words were not supplied): "Optimize unclear. Show actual changes before committing. Use Best Crew only if accurate."
- Verified cause: "Optimize" reseated the whole crew with no explanation.
- Fix made (behind `Flags.Round18`): Renamed "Auto-assign", with a preview of every move and Apply / Cancel (`CrewPlanMath`).
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Unit tests only; not opened in play this round.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status FIXED, NOT VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-UI-005 (O09): Fuse empty state unhelpful
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: FIXED, NOT VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O09; the owner's original words were not supplied): "Fuse empty state unhelpful. Explain requirements, outcome, missing count and consumption."
- Verified cause: The Fuse tab said nothing when empty.
- Fix made (behind `Flags.Round18`): An explanation of what fusing needs and gives; a protected alien asks for confirmation.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Unit tests only; not opened in play this round.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status FIXED, NOT VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-UI-006: Objective icon looks extremely basic and is incorrectly positioned
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "The objective icon looks extremely basic and is incorrectly positioned."
- Reading: The console objective plate's icon is assembled from UI frames and sits off its plate. Owner decision 8; the package supplies a transparent spaceship icon.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

### OF-UI-007: Console interface on every submenu, secondary screen and state
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: every panel
- Owner said: "Extend the approved interface design to every submenu, secondary screen and interactive state."
- Reading: Carries T-R19 forward.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`)

## Gameplay (`OF-GAME`)

### OF-GAME-001 (O02): No sense of location or purpose
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O02; the owner's original words were not supplied): "No sense of location or purpose. Establish crash, planet, crew and repair goal in the opening."
- Verified cause: Nothing named the place or the goal.
- Fix made (behind `Flags.Round18`): Crash arrival (4.6 s, skippable), then the plate: "Verdant / Your ship needs repairs." then "Catch your first alien."
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/arrival_normal.mp4`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-GAME-002 (O07): First reveal lacks excitement
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O07; the owner's original words were not supplied): "First reveal lacks excitement. Apply F to first discoveries and a quick repeat treatment."
- Verified cause: The first catch ended on the generic reveal.
- Fix made (behind `Flags.Round18`): First-discovery card: NEW DISCOVERY stamp, name plate, rarity, reward, Continue and View crew; per-species motion (Moop leaves, Otis scan). Repeats get a small toast.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/03_discovery_card_moop.jpg`, `docs/production/reviews/r18_media/after/11_568x320_discovery_moop.jpg`, `docs/production/reviews/r18_media/after/12_568x320_discovery_otis_preview.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-GAME-003 (O17): Common catch timing too hard, especially Pip
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: FIXED, NOT VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O17; the owner's original words were not supplied): "Common catch timing too hard, especially Pip. Demonstrate easier timing at actual input speed and ask owner to judge feel."
- Verified cause: Common window was about 150 ms a pass (tutorial 240 ms).
- Fix made (behind `Flags.Round18`): Trial table `data/CatchTrial`: tutorial about 636 ms, Common about 460 ms, harder by rarity. Proposals only.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Log shows `window_636ms` for the first Moop. Scripted taps prove nothing about human ease: needs the owner's hands.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status FIXED, NOT VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-GAME-004: Overall purpose of the game still unclear to a new player
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "I still do not understand the overall purpose of the game as a new player."
- Reading: Round 18 gave a place and a first objective but never states the loop in words: aliens are crew, crew earn Scrap, Scrap repairs the ship, the ship leaves. Owner decision 7 asks the tutorial to say exactly that. Follows OF-GAME-001 and OF-PROG-002.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

### OF-GAME-005: How to Play entry in the Menu
- Priority: P1 (owner feedback on the Round 19A interim report; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: none (written feedback of 2026-12-25 on the Round 19A interim report, R-ASK-030; not from a play session)
- Where: World 1 (Verdant)
- Owner said: "Implement a clearly accessible How to Play entry inside the Menu. Explain: Why the player is stranded. Why aliens need to be caught. How catching works. How workers earn Scrap. How to construct ship components. How to discover new worlds. How to use collection and fusion features. Use short visual explanations and contextual guidance."
- Reading: Part of OF-GAME-004 (purpose unclear).
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A resume message (`docs/production/ROUND_19A_DIRECTIVE.md`)

### OF-GAME-006: Cinematic crash with one consistent spacecraft
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: World 1 (Verdant)
- Owner said: "Cinematic crash sequence with one consistent spacecraft throughout the entire game."
- Reading: The ship seen falling must be the ship that lies wrecked and is rebuilt (data/WreckShip), in every scene of World 1.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`); the package with the detailed criteria was not on the Mac at receipt

### OF-GAME-007: Clearer storytelling, onboarding and progression guidance
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: World 1 (Verdant)
- Owner said: "Clearer storytelling, onboarding and progression guidance."
- Reading: Extends OF-GAME-004.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`); the package with the detailed criteria was not on the Mac at receipt

## Progression (`OF-PROG`)
- 2026-12-26: How to Play is the Menu's first row and opens from the objective plate; seven picture cards; opened, paged and closed in Studio at 1081x547 and 568x320. Menu label clipping at 568x320 fixed in code, not re-checked on screen. AWAITING OWNER.

### OF-PROG-001 (O21): Storm Shard unclear
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: FIXED, NOT VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O21; the owner's original words were not supplied): "Storm Shard unclear. Explain its next verified use, or give an intentional mystery clue without invented mechanics."
- Verified cause: Materials had no stated purpose.
- Fix made (behind `Flags.Round18`): Each node plate says what the material is for and when it appears (`MaterialInfo`).
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Wreck Plate plate seen in `after/06_shuttle_wreck_stage0.jpg`; Storm Shard itself not seen in play.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status FIXED, NOT VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-PROG-002 (O22): Weak early motivation
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: IN PROGRESS
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O22; the owner's original words were not supplied): "Weak early motivation. Verify whole chain from spotting Moop to seeing the first real contribution. Preserve a chance for the owner to judge fun."
- Verified cause: Nothing showed what the first alien does for the ship.
- Fix made (behind `Flags.Round18`): Moop walks to a station, the plate says "Moop is earning Scrap for repairs.", Scrap starts counting, and the wreck repairs in five visible stages.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/04_first_crew_moment.jpg`, `docs/production/reviews/r18_media/after/07_shuttle_stage3_old_lighting.jpg`. Stages were seen through the Studio knob, not earned in play.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status IN PROGRESS (report `docs/production/reviews/2026-12-25_round18_report.md`)

## Alien designs (`OF-ALIEN`)

### OF-ALIEN-001 (O15): Arbitrary spawns
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: TRIAGED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O15; the owner's original words were not supplied): "Arbitrary spawns. Give every species habitat and rarity clues. Prevent unreachable guided targets."
- Verified cause: `WorldGrid.IsSpawnable` checks neither slope nor reachability; `SpawnAt` and the trainee skip it.
- Fix made (behind `Flags.Round18`): A reachability flood-fill is proposed; not built. Habitat rules are Round 21.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Audit only.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status TRIAGED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-ALIEN-002: Aliens appear randomly placed in fields
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "Aliens appear randomly placed in fields."
- Reading: Spawn points are scattered over open ground with no habitat tie. Owner decision 5: discovery should get more interesting with rarity. Follows OF-ALIEN-001, which Round 18 only triaged.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

### OF-ALIEN-003: Habitats must not guarantee a Rare or better alien
- Priority: P1 (owner feedback on the Round 19A interim report; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: none (written feedback of 2026-12-25 on the Round 19A interim report, R-ASK-030; not from a play session)
- Where: World 1 (Verdant)
- Owner said: "Clarify whether every habitat is guaranteed a Rare or better alien. Do not guarantee rare encounters in every habitat without reviewing their effect on rarity and progression. Habitats should determine eligible species, while appropriate probabilities, exploration and conditions determine actual encounters. Preserve existing approved rarity decisions."
- Reading: The interim report's 'one Rare or better per habitat' was a limit, not a guarantee, but the standing population had drifted to about 22% Rare or better (measured 46 wild: 1 Secret, 9 Rare), so the effect was close to a guarantee.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A resume message (`docs/production/ROUND_19A_DIRECTIVE.md`)

### OF-ALIEN-004: Excessive same-species clustering; exploration should reward more as it goes
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: World 1 (Verdant)
- Owner said: "Fix excessive same-species clustering and make exploration progressively more rewarding."
- Reading: Approved tier odds and standing quotas stay; what changes is where aliens stand and how many of one species stand together.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`); the package with the detailed criteria was not on the Mac at receipt

### OF-ALIEN-005: New three-dimensional alien modeling standard from the Zapfinch study
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: World 1 (Verdant)
- Owner said: "Establish a new three-dimensional alien modeling standard using the supplied Zapfinch study. Begin with Zapfinch, Moop and Otis. Audit the entire roster."
- Reading: Needs the package (GLB, Blender source, four renders). Any mesh must be made locally; importing one into Roblox is an upload and is not authorized.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`); the package with the detailed criteria was not on the Mac at receipt

## World design (`OF-WORLD`)
- 2026-12-26: no habitat is guaranteed a Rare; approved weights unchanged. Pile-up of Rares over long sessions fixed with standing quotas and rotation; live count on the new island Common 36, Uncommon 13, Rare 6 of 57. Turnover not yet observed in play. reviews/r19a_rarity_review.md. AWAITING OWNER.
- 2026-12-26 (second pass): turnover seen in a 20-minute session (9 rotated; Rare or better 9 then 4 of 57). Fault found and fixed: at night an Uncommon roll for a meadow habitat became a Common (12 Uncommons fell to 2); such a roll now tries the other habitat biomes first; Rare and better unchanged. Night case not re-observed.

### OF-ALIEN-006: Zapfinch redesign rejected; restore the original concept's fidelity
- Priority: P0 (owner decision)
- Status: OPEN, waiting for the owner's direction; remodelling paused
- Session: owner message 2026-12-28 (R-ASK-036)
- Where: Zapfinch, Rounds 19B and 19C, and the prepared 3,002-triangle mesh
- Owner said: "The owner has rejected the recent Zapfinch redesign. It is considered a significant visual downgrade from both the original concept artwork and the previous in-game model." ... "Do not produce another redesign yet. The objective is to restore the original concept's artistic fidelity while improving its genuine three-dimensional construction."
- Reading: this supersedes the provisional pick of the 19B Zapfinch (R-ASK-034) and the "approved as candidate" note of R-ASK-033. No mesh upload. Every version stays.
- Backlog: T-ZAPFINCH-COMPARE
- Implementation history:
  - 2026-12-28 filed. Mesh not uploaded. All versions located and copied to `reference/zapfinch_comparison_2026-12-28/` with matched five-view renders; sheets in `docs/production/reviews/r19c_media/zapfinch_compare/`; nine ZIPs in `~/Downloads`.
  - 2026-12-28 dev build shows the original cube model again (`AlienModelVersion.Species.Zapfinch = "Original"`, coordinator's decision, one string to undo); 19B and 19C stay selectable.

### OF-WORLD-001 (O10): Picnic Table, Triage Bench and Glow Flower unclear
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: FIXED, NOT VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O10; the owner's original words were not supplied): "Picnic Table, Triage Bench and Glow Flower unclear. Inspect each. Remove labels on scenery, explain real interactions in range."
- Verified cause: Station names said nothing about their job.
- Fix made (behind `Flags.Round18`): Plain names and one-line purposes on the plates under the flag; plates only show within 7 studs.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Not read in play this round.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status FIXED, NOT VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-WORLD-002 (O11): Tents smaller than player and props crowd each other
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O11; the owner's original words were not supplied): "Tents smaller than player and props crowd each other. Review tents, fences, benches, table and banners against an avatar and check path clearance."
- Verified cause: Tents were prop-scale and crowded.
- Fix made (behind `Flags.Round18`): Two orange ridge tents 10 wide, 12 deep, 9 tall with a lantern line, on a cleared patch.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/01_first_view.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-WORLD-003 (O12): Rectangular trees, blank cliffs, flat lawn
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: IN PROGRESS
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O12; the owner's original words were not supplied): "Rectangular trees, blank cliffs, flat lawn. Layer roots, canopy, terraces, erosion and localized ground textures without obstructing navigation."
- Verified cause: Generated props around the camp.
- Fix made (behind `Flags.Round18`): Crash site only: one large twisted tree with bellflowers, boulders, a sand path, flower clumps. Cliffs, far trees and the rest of the world are Round 20.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/01_first_view.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status IN PROGRESS (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-WORLD-004 (O13): Wreck and large structure unrecognizable
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: IN PROGRESS
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O13; the owner's original words were not supplied): "Wreck and large structure unrecognizable. Identify both in actual scene. Give each a distinct silhouette, apparent function and destination."
- Verified cause: The old wreck was a dark low block and the build pad looked like a second ship.
- Fix made (behind `Flags.Round18`): One cream shuttle with green stripes stands on the pad and is the ship being repaired. It still reads boxy: rounded hull and canopy need a mesh (specification in the report).
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/06_shuttle_wreck_stage0.jpg`.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status IN PROGRESS (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-WORLD-005 (O14): Confirm Wreck Plate label
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: FIXED, NOT VERIFIED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O14; the owner's original words were not supplied): "Confirm Wreck Plate label. Integrate loose panels into crash debris, readable and accessible."
- Verified cause: Label kept as "Wreck Plate".
- Fix made (behind `Flags.Round18`): The plates carry the hull's cream and green stripe so they read as pieces of the ship.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: `docs/production/reviews/r18_media/after/06_shuttle_wreck_stage0.jpg` (label visible; the plate itself was not inspected up close).
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status FIXED, NOT VERIFIED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-WORLD-006: Map feels too small
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "The map feels too small."
- Reading: Owner decision 2: expand the playable outer map by an experimental 30 to 40%, subject to measured traversal and performance.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

### OF-WORLD-007: Outer map excessively open
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "The outer map is excessively open."
- Reading: Owner decisions 3 and 4: replace empty exposed fields with habitats, terrain, routes, streams, forest paths, caves and viewpoints, keeping open movement lanes.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

### OF-WORLD-008: Environment lacks meaningful exploration
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "The environment lacks meaningful exploration."
- Reading: Nothing outside the camp rewards walking to it. Owner decisions 3 and 5.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

### OF-WORLD-009: Edge in 11 to 16 seconds may still feel too small; scale targets to evaluate
- Priority: P1 (owner feedback on the Round 19A interim report; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: none (written feedback of 2026-12-25 on the Round 19A interim report, R-ASK-030; not from a play session)
- Where: World 1 (Verdant)
- Owner said: "The 34% increase in accessible area is encouraging, but reaching the edge in 11–16 seconds may still make the world feel too small. Evaluate the following experimental targets: 25–40 seconds from camp to outer destinations. 2–4 minutes for an interesting exploration loop. A meaningful discovery or visual landmark within roughly 15 seconds of exploration. Preserve a compact and approachable starter area. Avoid expanding empty terrain simply to increase size. Consider future unlockable mounts when evaluating world scale."
- Reading: Extends OF-WORLD-006. Targets are experimental and to be measured as path time on foot at 16 studs/s, not straight-line distance.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A resume message (`docs/production/ROUND_19A_DIRECTIVE.md`)
- 2026-12-26: island grown to 560 studs (reachable x2.50, dry land x1.48), one loop of 1,974 studs (123 s on foot), landmark gap 5.4 s. Outer destinations 12.6 to 19.4 s: the 25 to 40 s target is NOT met; it needs about 900 to 1,200 studs. Report section 2. AWAITING OWNER.

### OF-WORLD-010: Terrain part count: ratio misreported, optimise terrain cost
- Priority: P1 (owner feedback on the Round 19A interim report; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: none (written feedback of 2026-12-25 on the Round 19A interim report, R-ASK-030; not from a play session)
- Where: World 1 (Verdant)
- Owner said: "Clarify the reported terrain part-count calculation. 23,580 divided by 13,687 is approximately 1.72, rather than 2.1. Report comparable measurements and identify the most expensive terrain components. Optimize repeated geometry, unnecessary parts, decorative collisions, shadows, meshes, rendering and distant detail. Preserve visual quality."
- Reading: The owner is right: 1.72 is the ratio of all World parts (23,580 vs 13,687). The 2.1 was the generator's ground-part count alone (12,182 vs 5,786). The interim report put the two side by side without saying so.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A resume message (`docs/production/ROUND_19A_DIRECTIVE.md`)

### OF-WORLD-011: Keep the island size; raise scenery quality, detail and intentional placement
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: World 1 (Verdant)
- Owner said: "Keep Verdant's current island size and substantially improve the quality, detail and intentional placement of its scenery."
- Reading: Closes the scale question of OF-WORLD-009 in favour of the 560-stud island.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`); the package with the detailed criteria was not on the Mac at receipt

### OF-WORLD-012: Poorly constructed entrance; audit every landmark and repeated asset
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: World 1 (Verdant)
- Owner said: "Redesign the poorly constructed entrance and audit every other landmark and repeated environmental asset."
- Reading: Coordinator's reading: the Hidden Glade's drum of stone with a plain doorway is the worst entrance on the island; the package may name another.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`); the package with the detailed criteria was not on the Mac at receipt

### OF-WORLD-013: Harsh yellow stone; lighting, night and vegetation
- Priority: P1 (owner-approved direction after the owner's own Round 19A play; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S3 (owner's own play of `build/owner_r19a_default.rbxl`, reported 2026-12-27 in the Round 19B directive)
- Where: World 1 (Verdant)
- Owner said: "Replace harsh yellow stone with more natural mossy stone. Improve lighting, nighttime atmosphere and vegetation."
- Reading: Answers the yellow-stone choice left open in the Round 19A report.
- Backlog: T-R19B
- Implementation history:
  - 2026-12-27 filed from the Round 19B directive (`docs/production/ROUND_19B_DIRECTIVE.md`); the package with the detailed criteria was not on the Mac at receipt

## Sound and animation (`OF-SND`)
- 2026-12-26: ratio clarified (1.72 = all world parts, 2.1 = generator ground parts only). Now 24,652 parts (x1.80 of Round 18) for 2.5 times the reachable area; shadow casters down to 16,735; build rules in WorldCostMath. Paired frame times not done. Report section 3. AWAITING OWNER.
- 2026-12-26 (second pass): render statistics from five matched cameras in both builds; both hold 60 fps on the Mac; shadow triangles are about double in 19A and are the next cut. Report section 3.

### OF-SND-001 (O16): Inappropriate floating
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: IN PROGRESS
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O16; the owner's original words were not supplied): "Inappropriate floating. Ground feet and match movement to anatomy including crab scuttle, fox trot and intentional hover."
- Verified cause: Wild aliens stood 0.3 studs above the floor with a sine bob.
- Fix made (behind `Flags.Round18`): Grounded locomotion table for World 1 (hop, walk, scuttle, trot; only fliers hover), Moop peek, tilt and joy hop.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Moop stands on the ground in `after/01_first_view.jpg`; the other species were not watched.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status IN PROGRESS (report `docs/production/reviews/2026-12-25_round18_report.md`)
  - 2026-12-25 owner retest (S2): not accepted, "Ground-based creatures appear to float." Continued as OF-SND-003

### OF-SND-002 (O20): Possible rain travels sideways too fast and only appears on surfaces
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: TRIAGED
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O20; the owner's original words were not supplied): "Possible rain travels sideways too fast and only appears on surfaces. Identify effect, test moving camera against sky and ground, use mostly vertical drops, roof shelter, selective splashes and low quality option."
- Verified cause: Rain numbers audited.
- Fix made (behind `Flags.Round18`): New direction and speed proposed; not applied.
- Build with the change: `build/owner_r18_default.rbxl`
- Evidence: Audit only.
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package
  - 2026-12-25 Round 18: status TRIAGED (report `docs/production/reviews/2026-12-25_round18_report.md`)

### OF-SND-003: Ground-based creatures appear to float
- Priority: P1 (owner-confirmed criticism; rank is the coordinator's reading)
- Status: IN PROGRESS
- Session: S2 (owner's own play of `build/owner_r18_default.rbxl`, 2026-12-25); reported in the Round 19A directive
- Where: World 1 (Verdant), first play
- Owner said: "Ground-based creatures appear to float."
- Reading: The Round 18 grounding (OF-SND-001) did not hold in the owner's play: only Moop was checked then. Owner decision 6: resolve for every applicable Verdant creature.
- Backlog: T-R19A
- Implementation history:
  - 2026-12-25 filed from the Round 19A directive (`docs/production/ROUND_19A_DIRECTIVE.md`)
  - 2026-12-25 Round 19A first pass built behind `Flags.Round19A`; first seen on screen by the coordinator the same night, judged not yet good enough (captures in `docs/production/reviews/r19a_media/wip/`); second pass under way against the reference package

## New ideas (`OF-IDEA`)

None filed yet.

## Things I like and want preserved (`OF-KEEP`)

None filed yet. Items here have status `PRESERVE`; any later change that touches one must name it and say why it is
still safe.

## Implementation history, 2026-12-27 continuation (R-ASK-032)

- OF-ALIEN-005 (3D modelling standard): Zapfinch, Moop and Otis rebuilt with `tools/alien3d`, reviewed twice, seen in Studio. Status: IN REVIEW (owner to judge the three before the roster follows). Roster audit sheets in `docs/production/reviews/r19b_media/aliens/`.
- OF-ALIEN-004 (same-species clustering): 28-stud spacing live; nearest same-species pair 28.7 studs or more by day and night. Status: IN REVIEW.
- OF-GAME-006 (cinematic crash, one ship): four-shot sequence seen in Studio, wide camera cleared. Status: IN REVIEW. Open: sound, Reduced Motion and skip not watched.
- OF-GAME-007 (storytelling and guidance): premise lines and guidance seen through the first paid repair. Status: IN REVIEW. Open: other first-recruit paths, Stream Bend stamp in the Codex.
- OF-WORLD-011 (entrance): the false door by the Stream Bend falls and a second one on the ridge replaced by sealed carved gates; three passes. Status: IN REVIEW.
- OF-WORLD-012, OF-WORLD-013 (stone, lighting, vegetation, landmark audit): petal flowers, ledges, arch footings generated; only the gates and the night camp were looked at. Status: PARTLY DONE.
- OF-UI-007 (interface on every submenu): Quests, Ship, Codex and the catch bar seen; smeared type fixed at the source. Status: PARTLY DONE, the remaining screens are not yet inspected.

## Implementation history, 2026-12-27 Round 19C (R-ASK-033)

Correction to the block above: OF-WORLD-011 is "keep the island size", OF-WORLD-012 is the entrance and landmark audit, OF-WORLD-013 is stone, lighting and vegetation. The three lines above name them one place off.

- OF-ALIEN-005: Zapfinch, Moop and Otis revised four times; three blind reviews disagree on whether 19C beats 19B and none calls a model ready. Status: IN REVIEW (owner to choose from the blind sheets).
- OF-ALIEN-004: plain 28-stud rule with a roam clamp; 31.5 studs nearest pair on a short run. Long roam, night and respawn not measured. Status: IN REVIEW.
- OF-GAME-006: ship reshaped, plate thrown to its pickup, clear Moop shot, Skip seen, full opening recorded on the owner build. Reduced Motion and rejoin not watched. Status: IN REVIEW.
- OF-GAME-007: onboarding paths seen for Moop first, Leave, exploring first, Uncommon first, a miss after a catch, first paid repair; Stream Bend line seen. Status: IN REVIEW.
- OF-WORLD-011: island size kept at 560 studs. Status: DONE (held).
- OF-WORLD-012, OF-WORLD-013: Verdant environment art system, six passes; two independent reviews say partly fixed, waterfall not fixed. Status: PARTLY DONE.
- OF-UI-007: eight passes, wheel redesigned; small screens and seven screens not inspected or not converted. Status: PARTLY DONE.

## Implementation history, 2026-12-27 Round 19C closeout (R-ASK-034)

- External review of the 19C recording: white flash, foreground blocks, Moop angle flip, low hand-over view and repeated text each traced to a cause and changed; evidence and what is still wrong in `docs/production/reviews/2026-12-27_round19c_closeout.md`. Status: in review.
- Provisional alien selections applied (Zapfinch 19B, Moop 19B with 19C movement, Otis 19B); both versions kept. Status: applied, reversible.
- Stream Bend recomposed inside the same island; still reads as panels between towers. Status: partly done.
- Phone-size interface: Menu, Gifts, Quests, Codex corrected at 568x320; other screens not re-seen. Status: partly done.

## Implementation history, 2026-12-28 Round 19C closeout with the Stream Bend package (R-ASK-035)

- Moop behind the avatar after the opening: traced to a second camera writer (the engine's reset for a new character) and fixed; seen correct in three hand-overs after. Status: fixed, in review.
- Opening that does not play: two occurrences kept as failures; wait lengthened and the exit made to print; cause not proven. Status: open.
- Stream Bend: rebuilt from the supplied Lean study with details from Full, old frame removed, budgets held; side walls still read as brick towers. Status: partly done.
- Phone 568x320: letterbox gap, clipped premise, menu cue, quest reward, codex chips, aliens and ship footers corrected and captured; other screens not re-seen. Status: partly done.
- Performance: controlled eight-run comparison, no repeatable gap. Status: measured, no change made.

## Implementation history, 2026-12-28 Zapfinch direction change and continued verification (R-ASK-036)

- OF-ALIEN-006 filed (Zapfinch redesign rejected); comparison package delivered; no new design; no upload.
- Opening that does not play: cause found (the arrival's own watchdog, when the avatar is replaced while it loads) and fixed; three untouched first Plays recorded after. Status: fixed, in review.
- Correction: the "second camera writer" of the previous entry was most likely the Studio tool resetting the camera during my own script calls, not the engine. The guard stays. Status: corrected.
- Phone sizes: How to Play overlap, Ranks "1 catches", opening caption and plate reason lengths fixed; more screens captured at 568x320 and 667x375. Status: partly done.
- Reduced Motion take recorded. Night seen arriving on its own with the night-only Lanternewt standing.

## R-ASK-037, 2026-12-28
- F-037-1 (P1) recurring stall: cause found (12,550 tweens at dusk and dawn) and fixed; earlier "glade" reading corrected. Status: fixed, in review.
- F-037-2 (P2) leaf over Moop in the opening: removed from the shot; Skip, Reduced Motion and avatar replacement recorded. Status: fixed, in review.
- F-037-3 (P3) reveal pedestal, Menu fifth row, objective card: fixed at 568x320 and 667x375; Ship list blank, notice over the card and the catch count also fixed. Status: fixed, in review.
- F-037-4 (P4) gameplay run, other recruit, misses, trainee, Catch Rush, nights: checked by script. Status: Catch Rush notice needs an owner decision.
- F-037-5 (P5) Stream Bend walls: three measured proposals, nothing built. Status: waiting on the owner.
