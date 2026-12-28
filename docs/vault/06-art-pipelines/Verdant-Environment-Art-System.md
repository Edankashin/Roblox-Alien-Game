# Verdant Environment Art System (Round 19C)

Owner direction (Round 19C): stop adding isolated decorations; build a reusable system for tree families, rock formations, cliff transitions,
moss, roots, flowers, ground cover, water edges and foundations. Code: `tools/blocky/worlds/pieces/w1_r19c.py` (kit + rules), description
`tools/blocky/worlds/world1_r19c.json` (the 19B island plus `"post": "w1_r19c"`), generated `WorldGen1R19C*` and `WorldKitVerdant19C`. Selected in
`src/shared/WorldGrid.luau` only when `Flags.Round19A`, `Round19B` and `Round19C` are on; 1R19B stays byte-identical as the rollback. See [[World-Gen]] for the generator and [[Blocky-Style]] for the block rules.

## How it works
- **Kit** (module level): recipe families, all named `R19C...` so they land in their own generated module. Each family has 3 or more variants.
- **Rules** (`apply(world)`): run after the island is built. Props only: swap, drop or add by a position hash (`hr(x, z, salt)`), so the result is the same on every run and never random. The terrain is not touched, so heights, routes, habitats and landmarks equal 19B's.
- Small detail (largest side under 2.5 studs, not colliding) is `nocast`. Trunks and stone masses collide; leaves, petals, tufts, pebbles and vines never do.
- Ground palette lives in `src/shared/data/GroundR19C.luau` (read by `Services/Meadow` under the flag): three calm grass tones, rock tile under every lip instead of speckled dirt, teal lake ground pulled toward green.

## Families
| Family | Recipes | Parameters | Placement rule |
|---|---|---|---|
| Broad tree | `R19CTreeBroadA..E` | trunk height, crown radius, 3 leaf colours (two greens, teal, blossom), lean | replaces WildTree19/19B (all) and 12% of the mesh MeadowTree/B; broad where not high ground or wet |
| Conifer | `R19CTreeConiferA..C` | height 7-12, tier radius, colours | near high ground, or 25% elsewhere |
| Leaning old tree | `R19CTreeLeanA..D` | trunk length, lean angle (+-7..11), arched roots, colours | within 10 studs of water, or 20% elsewhere |
| Rock cluster | `R19CRockCluster0..2` | large + medium + small, sunk, moss cap on two variants | replaces 50% of Boulder, MeadowRock, MeadowRockB |
| Outcrop | `R19CRockOutcrop0..1` | height 3.6 or 5.2, three turned slabs | same rule, 30% of the swaps |
| Cliff foot | `R19CCliffFoot{4,6,9}{A,B,C}` | height by cliff drop (4, 7, 10 studs and over), shape A stepped buttress, B twin columns with recessed band, C rubble climbing the face | every walkable column against a face of 4+ studs, ranked by camp distance, paths, water; 11 studs apart; local +Z faces away from the cliff |
| Ground cover | `R19CClover/Fern/Tall0..2` | three tones each | open lawn, 8 studs from anything |
| Path edge | `R19CEdge0..2` | pebbles, worn dirt, a fern | 3.4 studs beside a path |
| Wildflower drift | `R19CDriftPink/Violet/Gold` | leaf mat, bent stem, three drooping petals, a lit bead | replaces 36% of the legacy FlowerPatch (pink cubes on sticks); the rest dropped |
| Water bank | `R19CReeds0..1`, `R19CWetStones0..2` | thin blades, wet moss-topped stones | dry columns touching lake or stream water |
| Footing | `R19CFoot<Landmark>` | sized from the landmark's own recipe: sunk plinth, side stones, a stone mass with moss cap and vine behind | placed with the same transform beside every arch, gate, spring, relief, den, temple, wall, rail |
| Waterfall (closeout rebuild, `FALL_STYLE = "bend"`; `"stacked"` selects the first pass again) | `R19CFallFrame` (rock lips with water curl, divider rock, two ledges, hanging moss), `R19CFallRills` and `R19CFallFoam` (moved by the client, data/FallFlow), `R19CRibBendL/R`, `R19CFallMarkerL/R`, `R19CStepA/B/Glint` (eight stones from the east bank), `R19CShallows`, `R19CShoreSand`, `R19CBerryBush`; the terrain's own animated sheet is the water (no opaque panels) | the supplied Lean study (Stream-Bend-19C) compressed to the 12-stud opening; see [[Stream-Bend-Rebuild]] |
| Waterfall (first pass, kept) | `R19CFallFrame` (stacked panels), `R19CFallPillarL/R`, `R19CBlueStone` | tiered rock wings, two ledges with moss, foam streaks, foam ring and mist, wet stones; twin lit cyan-diamond pillars on the clifftop; blue-stone approach | at the sheet (176, -192), sheet's 12 studs left open |

## Budgets
The kit budgets are not raised. The system pays for itself: the 105 WildTrees, 90% of CliffVine, 30% of the 18-box PetalBloom/Violet, 20% of BroadLeaf and 64% of FlowerPatch are replaced or dropped. Knobs at the top of the rules (`TREE_SWAP`, `FLOWER_KEEP`, `FOOT_COUNT` ...) trade one against another; `python3 -I tools/blocky/world_gen.py --worlds 1 --variants 1R19C --report` prints the counts.

## Reuse for another world
Copy `world1_r19c.json`, set `"post"` to a new pieces file, import its kit helpers (`tree_broad`, `cliff_foot`, `drift`, `footing`) with new palettes, and call `apply`'s rules with the world's ground kinds. The cliff-foot rule needs only `world.h`, `world.water`, `world.path_cells`. Name recipes with the `R19C` prefix (or extend `load_kit`'s `late` rule) to keep them in a separate module under the 180,000 character lint.

## Not verified
Nothing here was seen in the game. Check the matched cameras of Round 19C in Studio.
