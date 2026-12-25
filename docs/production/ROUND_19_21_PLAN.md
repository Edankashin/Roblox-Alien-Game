# Rounds 19 to 21: plan (written in Round 18, 2026-12-25)

The owner asked for the follow-on rounds to be prepared, and for no other world to be redesigned until they have judged
the Verdant first-play sequence. Nothing here starts until the owner says so. Each round keeps the Round 17 trial
economy, stays behind a development flag, and ends with matched before / after / concept frames.

The shared pieces every round builds on (made in Round 18, behind `Flags.Round18`):

- `Theme.Console` (cream, plum, mint, amber lamp, gold stamp, cyan scan accent) in `src/shared/Theme.luau`.
- `src/client/UI/ConsoleKit.luau`: console panel, primary pill, secondary pill, keycap, Scrap token.
- `src/client/UI/DiscoveryCard.luau` with `src/shared/data/Discovery.luau`: one template, per-species personality rows.
- `src/shared/data/CrashSite.luau` and `src/server/Services/CrashSite.luau`: the Part-built set generators (tent, trunk,
  leaf cluster, bellflower, boulder, crate, flower clump).
- `src/shared/data/Behavior.luau` and `src/client/World/WildBehavior.luau`: locomotion and personality per species.

## Round 19: every menu in the console style (feedback O03, O04, O06, O08, O09)

Order: the panels a new player meets first come first.

1. Panel frame, header, close button, tabs and list rows rebuilt once on `ConsoleKit`, then applied to: Aliens (crew),
   Ship, Index / collection, Quests, Shop, Gifts, Settings, Star Chart, Mail, Leaderboard, Wardrobe, Peddler.
2. Collection (O06): larger portraits, a selected-entry 3D preview with the species' discovery motion, working state
   and mastery on the tile, silhouettes that never reveal Secret species.
3. Currency art (O04): the Scrap token everywhere a price or reward shows; material icons redrawn to match.
4. Fusion (O09) and crew assignment (O08) screens laid out around the preview-then-confirm pattern from Round 18.
5. Capture bar and reveal for repeat catches in the same style.
6. Checks: 1920x1080, 1081x547, 667x375, 568x320, touch safe areas, controller focus order, Reduced Motion.

Risks: the UI baseline lint (`tools/lint_ui.py`) pins today's colours; the baseline is regenerated only once per panel
after an owner-visible comparison. Controller input still cannot be simulated in Studio.

## Round 20: the rest of Verdant, props, terrain and weather (O11, O12, O13, O20), then other worlds

1. Verdant beyond the crash site: replace rectangular trees with the Round 18 trunk and leaf-cluster generators, add
   terraces and erosion to cliffs, localised ground textures; keep navigation open.
2. Landmarks: each one gets a distinct silhouette, an apparent function and a destination (O13).
3. Weather (O20): mostly vertical rain around the camera, shelter under roofs, selective splashes, a low-quality path.
4. Only after the owner approves Verdant: Frostbyte and Neon Nexus with their own palettes on the same generators.

Likely external assets (the owner decides whether to commission or generate them; nothing is uploaded without
permission): see the asset specifications in the Round 18 report.

## Round 21: roster-wide habitat, rarity clues and motion (O15, O16, C3, C4)

1. A locomotion and personality row for every species (Round 18 covers Verdant; the rest are on defaults).
2. Habitat rules per species in the spawner (reachable ground only; rarity hinted by place and time), with the
   tutorial and guided targets never placed out of reach.
3. Social moments (fox chase) and environment responses (rain shelter) switched on after a performance check.
4. A discovery-card personality row for every species.

## Carried from earlier rounds (still open)

`BACKLOG.json` T-R17-NEXT (empty-station rule, weather pity, Resting timing and the rest), T-R16-SHIPS (ship art),
T-R17-ALPHA (private QA: publish, device, controller, two-player, sound), the GitHub workflow lint step, and every item
in `OWNER_FEEDBACK.md` that is not `OWNER CONFIRMED`.
