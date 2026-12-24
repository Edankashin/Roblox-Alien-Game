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
| (none yet) | | | | |

## Bugs (`OF-BUG`)

None filed yet.

## Visual design (`OF-VIS`)

None filed yet.

## UI and controls (`OF-UI`)

None filed yet.

## Gameplay (`OF-GAME`)

None filed yet.

## Progression (`OF-PROG`)

None filed yet.

## Alien designs (`OF-ALIEN`)

None filed yet.

## World design (`OF-WORLD`)

None filed yet.

## Sound and animation (`OF-SND`)

None filed yet.

## New ideas (`OF-IDEA`)

None filed yet.

## Things I like and want preserved (`OF-KEEP`)

None filed yet. Items here have status `PRESERVE`; any later change that touches one must name it and say why it is
still safe.
