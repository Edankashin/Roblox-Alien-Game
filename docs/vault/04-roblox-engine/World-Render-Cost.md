---
tags: [roblox-engine, engine]
up: "[[Roblox-Engine]]"
---
# World render cost (Round 19A)

Measured in Studio on Verdant with `Flags.Round19A` on, before these rules: 23,574 BaseParts, 17,363 shadow casters, 13,145 colliding, 2,276 MeshParts, 29,182 Textures, 82 lights. Ground 12,155 parts (29,147 Textures, 9,115 casters), Scatter 10,613 parts (8,164 casters, 78 lights), CrashSite 700. Measure again with `tools/studio/world_cost.luau` (paste into the server command context; run it with the flag on and off).

## What the data says (WorldGen1R19)
- Textures: 7,981 cap tops, 12,436 cap sides, 6,866 body sides, 1,242 on 207 solids, 677 water tops, 34 falls. The generator's side bits are already per face and only set where a neighbour is lower, so little is hidden: 94 faces look out past the map edge, plus the flush bottoms and buried sides of solids. 3,383 cap sides and 1,232 body sides are exposed on only part of their length, so they cannot go. A face under water is seen through it (WaterTransparency 0.35): kept. Bigger Texture cuts need the generator (merge rows, fewer rectangles), not the builder.
- Shadows: the ground casters are exactly the parts with an exposed side; a cap whose exposure is a one stud step still shades the lower ground, and a body's shadow fills the gap under the cap's, so neither is dropped. The scatter placeholders carry the savings: thin petal strips, specks, flush tufts. Estimated 6,065 to 4,579 casters (24 percent) among the recipe boxes; the canopy leaf plates (0.35 thick) are kept because their shadow is the dappled ground under a tree.
- Collisions: every creation path already sets CanTouch false (ground, water, falls, recipe boxes, imported meshes, markers). Bodies, the base slab and lake beds must collide and be queryable (cliff walls, creature grounding rays), so none were dropped.
- Lights: every PointLight is `Shadows = false` already; the client LampDirector lights only the nearest few.

## Rules (all behind Flags.Round19A; numbers in data/WorldCost, maths in Shared/WorldCostMath, spec tests/WorldCostMath.spec)
- `pruneContained`: a recipe box wholly inside another unrotated box is not built (about 2.4 percent of boxes).
- `shadowMinThickness`, `shadowMinVolume`, `shadowFlushTop`, `flushTolerance`: recipe boxes that cannot throw a readable shadow cast none; colliding boxes always do.
- `cullMapEdgeFaces`, `cullBuriedFaces`, `cullFlushBottoms`: no Texture on a face nothing sees.
- `chunkAtomic`: ground chunks stream whole.
- `decorTagBelow`: props shorter than this carry the attribute `Decor` for a future distance rule.

Not done: merging adjacent equal boxes (no safe visual-identical case found in the data), a distance rule for tiny decor (needs a LOD pass client side), radii (StreamingTargetRadius 280 is in the project files, read by tools/lint_data.py; the Round 19A map is 480 studs across).
