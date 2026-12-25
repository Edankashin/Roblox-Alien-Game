# Round 18 report: Verdant first-play pass (2026-12-25)

Directive: `docs/production/ROUND_18_DIRECTIVE.md` (R-ASK-028). Everything is behind `Flags.Round18` (off in production, on in
every `dev.*` and `qa.*` project). Nothing was published, uploaded or bought. Owner build: `build/owner_r18_default.rbxl`.

## What the owner can now experience

| Step | State | Evidence (`r18_media/`) |
|---|---|---|
| 1. Arrival | The loading screen holds until the site is built, then a 4.6 s shot: the shuttle falls, hits, smoke, and the camera drops behind the player. Skip button, and E / Space / Enter / A / B. Reduced Motion cuts straight to the site. | `after/arrival_normal.mp4`, `after/arrival_sheet.jpg` |
| 2. Crash site | Sand path from the player to Moop to the shuttle, two orange tents, a large tree with bellflowers, boulders, crates, warm afternoon light. | `after/01_first_view.jpg` |
| 3. Moop | Outlined, on a patch of earth beside a loose hull panel, peeks and tilts toward the player. | `after/01_first_view.jpg` |
| 4. Voluntary catch | Only a fresh press on "Catch Moop" starts it. Standing in range 30 s did nothing; Space only jumps. | `after/catch_input_log.txt` |
| 5. Easier common catch | Trial table: tutorial window about 636 ms a pass (was 240), Common about 460 (was 150). | log line `window_636ms` |
| 6. Discovery | NEW DISCOVERY card with the alien, name plate, rarity, reward, Continue and View crew. | `after/03_discovery_card_moop.jpg` |
| 7. Crew work | Moop walks to a station; the plate reads "Moop is earning Scrap for repairs."; Scrap counts up. | `after/04_first_crew_moment.jpg` |
| 8. Visible contribution | The wreck is the ship: it straightens, lights and gains parts over five repair stages. | `after/06_...`, `after/07_...` |

## Before, after and concept

`compare/first_view__before_after_concept.jpg`, `compare/catch__before_after_concept.jpg`, `compare/discovery__before_after_concept.jpg`.
Marks out of 10 are the coordinator's own reading of those frames, not a measurement.

| Criterion | Before | After | Concept gap that remains |
|---|---|---|---|
| Environmental composition | 3 | 6 | The lane works; the far terraces still crowd the horizon. |
| Silhouette quality | 3 | 5 | Shuttle and tree are boxes and wedges; the concept is rounded. |
| Object recognizability | 3 | 6 | Shuttle, tents, crates read at a glance; the bellflowers read as stacked caps. |
| Avatar-relative scale | 4 | 7 | Tents and shuttle are now larger than the player. |
| Lighting | 4 | 6 | Warm and no longer acid green; no soft sun shafts or depth haze like the board. |
| Color harmony | 3 | 6 | Cream, green, orange, earth; the cyan trees and blue cliffs still fight it. |
| Materials | 4 | 5 | Flat plastic and block grass; the concept has soft painted surfaces. |
| UI polish | 3 | 7 | Console kit on the HUD and card; capture bar and panels still old. |
| Typography | 5 | 7 | One face, plum on cream, no outline on plates. |
| Icon quality | 2 | 5 | Scrap token and sprout drawn in frames; no painted icons. |
| Creature presentation | 5 | 6 | Moop is staged but small in the first frame; the concept has it close and large. |
| Emotional appeal | 3 | 6 | |
| First-time player clarity | 3 | 8 | One objective, one button, one exit. |
| Mobile readability | 5 | 7 | 568x320 and 667x375 captured; Menu moved off the jump button. |
| Performance | 60 fps | 60 fps | +158 parts; p95 17.4 ms to 18.0 ms on the development Mac. |

**Three largest gaps**, in order: (1) the shuttle's shape (needs a mesh); (2) the busy backdrop of terraces, ring and arch behind
the site; (3) the capture bar and panels still wearing the old blue kit. Passes made this round against the worst gaps found on
the way: weekly Aurora weather was tinting the whole first view green (now held until the tutorial ends, plus a warmer Verdant
look); six seconds of empty sky before the arrival (loading screen now holds); the wreck was visible on the ground while the
shuttle was still falling (now hidden until impact); tents rendered brown (material and colour); the Menu pill sat on the touch
jump button (moved to mid right on touch).

## Not at the standard of the boards (no fidelity is claimed for these)

- Shuttle: 235 block and wedge parts. Asset specification: one mesh, about 34 x 9 x 8 studs, under 6,000 triangles, rounded
  fuselage with a tapered nose, a large dark teal canopy, two swept tail fins, one orange engine ring, cream body (EDE6D3) with a
  green stripe (4FA85A), separate meshes for the loose wing panel and the door ramp, plus five repair-stage variants or a
  damage-decal set. Vertex colours or one 1024 texture.
- Twisted tree and bellflowers: specification: one trunk mesh about 30 studs tall with a visible spiral, hanging coral bell
  blossoms as a separate small mesh with an emissive bulb.
- Painted icons (Scrap, sprout, menu rows) and the ringed planet (the ring does not show from the spawn view).
- Capture bar, Leave button, all panels, Collection, shop, ship, fusion screens: Round 19.
- Terrain, cliffs, far trees, rain: Round 20. Roster-wide habitat and motion: Round 21. Plan in `ROUND_19_21_PLAN.md`.

## Acceptance checklist

| Item | Result |
|---|---|
| Normal arrival recorded | Yes, `after/arrival_normal.mp4`. |
| Skip recorded | Not as video: Studio refused a second recording (disk nearly full). Checked by log: ended at 1.71 s, camera restored. |
| 30 s in range without pressing | Yes, no start. |
| Intentional start, exit, retry | Yes (log). Miss and a failed catch were not exercised. |
| Success, reward, crew assignment, first output | Yes, in play (card shows +60 to +70 Scrap, then +60/min). |
| Two overlapping targets | Unit tests only (`CatchGate.spec`); not staged in play. |
| Cliff route | Not done. The spawn audit found no reachability check; no fix yet. |
| Desktop, 568x320, 667x375 | Captured. |
| Inputs physically tested | None. Every input was sent through Studio's input tool: keyboard keys, and controller B by key code. No real touch screen or controller. |
| Frame time and memory, same camera | `after/catch_input_log.txt`. |
| Flags off in production startup | `Flags.Round18 = false`; no production project file has a `DevFlags` folder (checked in the files). A production-configuration Play was not run this round. |
| Project checks | `check: all of CI's steps pass`, 1,832 headless tests, analysis clean. |

Also not verified in play: Auto-assign preview, Fuse explanation, station purpose lines, Bob's card, the repeat-catch toast,
Reduced Motion, behaviour of species other than Moop. Catch ease is unproven until a person plays it.

Known small faults: catch music starts for a moment when a restart is refused by the lock; the discovery leaves beside Moop are
plain rounded bars; a preview of the card (dev call) leaves the HUD visible under it.

## Rollback

Set `Round18` false on `ReplicatedStorage.DevFlags` (or build without it): the Round 17 game returns unchanged. The trial economy
(`EconTrial`) is untouched.
