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
| S1 | 2026-12-24 | `build/owner_default.rbxl` (commit `51156a5f` plus `dev.ships.project.json`) | World 1, fresh in-memory save, no passes; FieldHud, EconTrial (Life Pod 10,000, Crew Combo 30 s), StudioNoPasses on; articulated models ("art"); ShipArt off | Prepared and verified; awaiting the owner's first feedback |

## Summary

| ID | Title | Category | Priority | Status |
|---|---|---|---|---|
| OF-UI-001 | O01: Unexplained Play underfoot, landing pad and Go message | UI and controls | P1 | NEW |
| OF-GAME-001 | O02: No sense of location or purpose | Gameplay | P1 | NEW |
| OF-VIS-001 | O03: Blue-gray UI lacks appeal | Visual design | P1 | NEW |
| OF-VIS-002 | O04: Yellow square currency | Visual design | P1 | NEW |
| OF-UI-002 | O05: Coordinates and plus/line unclear | UI and controls | P1 | NEW |
| OF-UI-003 | O06: Collection looks plain | UI and controls | P1 | NEW |
| OF-GAME-002 | O07: First reveal lacks excitement | Gameplay | P1 | NEW |
| OF-UI-004 | O08: Optimize unclear | UI and controls | P1 | NEW |
| OF-UI-005 | O09: Fuse empty state unhelpful | UI and controls | P1 | NEW |
| OF-WORLD-001 | O10: Picnic Table, Triage Bench and Glow Flower unclear | World design | P2 | NEW |
| OF-WORLD-002 | O11: Tents smaller than player and props crowd each other | World design | P1 | NEW |
| OF-WORLD-003 | O12: Rectangular trees, blank cliffs, flat lawn | World design | P1 | NEW |
| OF-WORLD-004 | O13: Wreck and large structure unrecognizable | World design | P1 | NEW |
| OF-WORLD-005 | O14: Confirm Wreck Plate label | World design | P2 | NEW |
| OF-ALIEN-001 | O15: Arbitrary spawns | Alien designs | P1 | NEW |
| OF-SND-001 | O16: Inappropriate floating | Sound and animation | P1 | NEW |
| OF-GAME-003 | O17: Common catch timing too hard, especially Pip | Gameplay | P1 | NEW |
| OF-BUG-001 | O18: Proximity seems to force catch | Bugs | P0 | NEW |
| OF-BUG-002 | O19: No catch exit | Bugs | P0 | NEW |
| OF-SND-002 | O20: Possible rain travels sideways too fast and only appears on surfaces | Sound and animation | P2 | NEW |
| OF-PROG-001 | O21: Storm Shard unclear | Progression | P2 | NEW |
| OF-PROG-002 | O22: Weak early motivation | Progression | P1 | NEW |

## Bugs (`OF-BUG`)

### OF-BUG-001 (O18): Proximity seems to force catch
- Priority: P0 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O18; the owner's original words were not supplied): "Proximity seems to force catch. Reproduce with inputs logged and require an intentional press."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-BUG-002 (O19): No catch exit
- Priority: P0 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O19; the owner's original words were not supplied): "No catch exit. Add a reachable, penalty-free cancel with immediate control recovery."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## Visual design (`OF-VIS`)

### OF-VIS-001 (O03): Blue-gray UI lacks appeal
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O03; the owner's original words were not supplied): "Blue-gray UI lacks appeal. Use the chosen cream, plum and mint console with consistent visual hierarchy."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-VIS-002 (O04): Yellow square currency
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O04; the owner's original words were not supplied): "Yellow square currency. Identify it first. For Scrap prototype a beveled gold mechanical token with bolt cutout, orange edge and plum silhouette, legible at actual HUD size."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## UI and controls (`OF-UI`)

### OF-UI-001 (O01): Unexplained Play underfoot, landing pad and Go message
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O01; the owner's original words were not supplied): "Unexplained Play underfoot, landing pad and Go message. Record initial route and starting place. One understandable next action."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-UI-002 (O05): Coordinates and plus/line unclear
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O05; the owner's original words were not supplied): "Coordinates and plus/line unclear. Trace intent, move diagnostics out of player view, explain actionable controls."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-UI-003 (O06): Collection looks plain
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O06; the owner's original words were not supplied): "Collection looks plain. Larger portraits, selected 3D preview, working state and mastery, protect secret identities."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-UI-004 (O08): Optimize unclear
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O08; the owner's original words were not supplied): "Optimize unclear. Show actual changes before committing. Use Best Crew only if accurate."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-UI-005 (O09): Fuse empty state unhelpful
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O09; the owner's original words were not supplied): "Fuse empty state unhelpful. Explain requirements, outcome, missing count and consumption."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## Gameplay (`OF-GAME`)

### OF-GAME-001 (O02): No sense of location or purpose
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O02; the owner's original words were not supplied): "No sense of location or purpose. Establish crash, planet, crew and repair goal in the opening."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-GAME-002 (O07): First reveal lacks excitement
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O07; the owner's original words were not supplied): "First reveal lacks excitement. Apply F to first discoveries and a quick repeat treatment."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-GAME-003 (O17): Common catch timing too hard, especially Pip
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O17; the owner's original words were not supplied): "Common catch timing too hard, especially Pip. Demonstrate easier timing at actual input speed and ask owner to judge feel."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## Progression (`OF-PROG`)

### OF-PROG-001 (O21): Storm Shard unclear
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O21; the owner's original words were not supplied): "Storm Shard unclear. Explain its next verified use, or give an intentional mystery clue without invented mechanics."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-PROG-002 (O22): Weak early motivation
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O22; the owner's original words were not supplied): "Weak early motivation. Verify whole chain from spotting Moop to seeing the first real contribution. Preserve a chance for the owner to judge fun."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## Alien designs (`OF-ALIEN`)

### OF-ALIEN-001 (O15): Arbitrary spawns
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O15; the owner's original words were not supplied): "Arbitrary spawns. Give every species habitat and rarity clues. Prevent unreachable guided targets."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## World design (`OF-WORLD`)

### OF-WORLD-001 (O10): Picnic Table, Triage Bench and Glow Flower unclear
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O10; the owner's original words were not supplied): "Picnic Table, Triage Bench and Glow Flower unclear. Inspect each. Remove labels on scenery, explain real interactions in range."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-WORLD-002 (O11): Tents smaller than player and props crowd each other
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O11; the owner's original words were not supplied): "Tents smaller than player and props crowd each other. Review tents, fences, benches, table and banners against an avatar and check path clearance."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-WORLD-003 (O12): Rectangular trees, blank cliffs, flat lawn
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O12; the owner's original words were not supplied): "Rectangular trees, blank cliffs, flat lawn. Layer roots, canopy, terraces, erosion and localized ground textures without obstructing navigation."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-WORLD-004 (O13): Wreck and large structure unrecognizable
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O13; the owner's original words were not supplied): "Wreck and large structure unrecognizable. Identify both in actual scene. Give each a distinct silhouette, apparent function and destination."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-WORLD-005 (O14): Confirm Wreck Plate label
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O14; the owner's original words were not supplied): "Confirm Wreck Plate label. Integrate loose panels into crash debris, readable and accessible."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## Sound and animation (`OF-SND`)

### OF-SND-001 (O16): Inappropriate floating
- Priority: P1 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O16; the owner's original words were not supplied): "Inappropriate floating. Ground feet and match movement to anatomy including crab scuttle, fox trot and intentional hover."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

### OF-SND-002 (O20): Possible rain travels sideways too fast and only appears on surfaces
- Priority: P2 (coordinator's reading; the owner has not ranked it)
- Status: NEW
- Session: S1 (owner's own play, 2026-12-24/25); reported through the Round 18 package digest
- Owner said (digest, `OWNER-NOTES.md` O20; the owner's original words were not supplied): "Possible rain travels sideways too fast and only appears on surfaces. Identify effect, test moving camera against sky and ground, use mostly vertical drops, roof shelter, selective splashes and low quality option."
- Verified cause: not yet established
- Proposed fix: see `ROUND_18_DIRECTIVE.md`
- Build with the change: none yet
- Evidence: none yet
- Owner retest: not yet
- Backlog: T-R18
- Implementation history:
  - 2026-12-25 filed from the Round 18 package

## New ideas (`OF-IDEA`)

None filed yet.

## Things I like and want preserved (`OF-KEEP`)

None filed yet. Items here have status `PRESERVE`; any later change that touches one must name it and say why it is
still safe.
