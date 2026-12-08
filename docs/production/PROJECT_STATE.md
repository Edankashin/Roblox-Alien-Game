# Project state

Last update: 2026-12-07 (evening), coordinator session on the Mac. Branch `claude/alien-system-research`, pushed.

## Milestone
V4 Milestone B is built behind flags (state machine, effects, comfort settings, Index, detail view, gallery, ship celebration). Milestone C (the 46 board-accurate models) is the work in hand: one alien (Pebblet) is close, none is reviewed, rigged, imported or approved. Milestones D to F have not started. The V5 contract arrived this evening; its ledger is being set up.

## What exists
- Code behind flags, all `false` in the repo: `AlienIndex`, `ShipCelebration`, `AlienStates`, `AlienDetail`, `CollectionGallery` (`src/shared/data/Flags.luau`). Analysis clean, 1253 tests at commit `992b1222`.
- Model pipeline in `tools/voxel/hand/` (README there is the manual):
  - `hullpaint.py` plus a short recipe per alien: shape from the board's outlines, colour from the board's cells. Best result so far.
  - `measure.py`, `pitch.py`, `score.py`, `gate.py`, `partsheet.py`, `sheet.py`, `render_cli.py`, `assembly.py`.
- Evidence: `media/models-v3/<Alien>/<tag>_sheet.jpg`. Pebblet `H7`, Moop `P2`, Zapfinch `P1`, Bob `r7`.
- Studio: `build/world1_flags1207.rbxl` open in Edit mode through the Studio MCP, today's sources pushed in, flags false.
- Live game: public for playtesting since 2026-11-04 on the older B46 models; nothing from this branch is published.

## In flight
- Nothing is running in the background when this note was written except the two ledger workers (requirements and model manifest), which write only under `docs/production/` and `tools/production/`.
- No Zapfinch or Thunderhog worker process is running. Three Thunderhog files under `media/models-v2/Thunderhog/` have uncommitted changes from an earlier session; they are left untouched.

## Blockers
- `DESKTOP_HANDOFF_MISSING`: the owner's Claude Desktop instructions for the whole-game audit are not in the repo. A Desktop session named "HANDOFF.md continuation" was open on the Mac at the time; it was not read. Ask the owner for an exported summary.
- Species audio: needs real assets with provenance from the owner (about 8 shared sounds and one chirp per family were asked for).
- Phone performance numbers: need a real phone.
- Publish of the earlier fixes: the owner runs `python3 -I tools/publish.py --apply`.

## Reviews in (2026-12-07 evening)
- Pebblet H7, independent Sonnet reviewer, V4 rubric: about 65 of 100, not staged-review-ready. Real points: fine cubes read as noise where the board has chunky blocks; eye is a flat disc that reads as a slab from the side; cheeks, tongue and moss drips too slight; stack stones not distinct. Measured, not real: "squat" (front outline width at seven heights matches the board within 0.03 of height; the impression comes from the hero camera and dark lower body). Response in progress: two-scale colouring (`TWO_SCALE`, `LINE_EVERY = 2`), tag H8.
- Index, favourites and ship-celebration remotes: sound. Secret row replicated to clients: T-SEC-001.

## Model versions (2026-12-08)
- Pebblet H11, Moop P7, Zapfinch P6 are the current generator builds (sheets under `media/models-v3/<Alien>/`). None has had an independent review since Pebblet H7 (65 of 100). The generator now has `CHUNK` (big-block body) and Zapfinch uses VOLUMES for fan, wing plates, beak and antennae.
- A headless render hung overnight across a Mac sleep; run renders with a timeout.

## Next three ready tasks
1. Zapfinch: front view still muddled after three attempts (P4 to P6); author the fan and white wing arch as layered parts from the original WebP, remove stray specks; Moop: separate flowers instead of a speckled band; Pebblet: distinct stack stones. Then one independent rubric review of all three. Stop rule: three attempts without gain per part.
2. Face-count budget: import Pebblet H11 to Studio beside the current models, measure, decide a per-alien budget and a far LOD (AQ-2).
3. T-SEC-001: move Secret species rows server-only before Bob gets a live id.

## How to resume
Read `docs/production/README.md`, this note, `BACKLOG.json` (READY tasks), then the last heading of the newest `docs/vault/08-log/` note.
