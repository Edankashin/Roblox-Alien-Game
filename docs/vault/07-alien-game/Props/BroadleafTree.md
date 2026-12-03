---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: BroadleafTree
name: Broadleaf tree
world: 1
kind: prop
status: build
height: 13
blocks: 22
tris: 264
budget: 600
collision: Box
footprint: [14, 11.5, 13]
palette: ["#2E8B3A", "#6A4A38", "#FF7ACB", "#9BCB3A"]
roles: [body, second, accent, trim]
---
# Broadleaf tree (World 1 Verdant Wilds, B64)

The big canopy tree that takes the role [[BlossomTree]] had: a tall straight trunk with a flared root foot and three huge flat leaves stacked at different heights and angles, each stepped at the edge like a banana leaf, the biggest with a pink mid-stripe. A player can walk under the leaves; only the trunk collides.

- **Cells**: `moss` on the leaves, `wood` on the trunk and roots; the stripe and tip cells plain
- **Scale**: a bigger, flatter crown than [[MeadowTree]]; the lowest leaf underside at 9 studs so the avatar (5 studs) passes under
- **Footprint**: [14, 11.5, 13] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 600 triangles (the estimate before culling is 264, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported).

Rules: [[Blocky-Style]] "Environment" and its "Verdant re-dress (B64)" section (the pack's Verdant palette: dark green 2E8B3A, lime 9BCB3A, yellow FFC93C, cyan, violet, pink FF7ACB). Decision B64 in [[Decisions]]; background in [[Redesign-Review]] item 5. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Trunk, slot: BodyDark, size: [1.5, 9, 1.5], at: [0, 4.5, 0], material: wood}
  - {name: Foot, slot: BodyDark, size: [2.5, 0.5, 2.5], at: [0, 0.25, 0], material: wood}
  - {name: LeafA, slot: Body, size: [8, 0.5, 5], at: [3.5, 9.75, 0], material: moss}
  - {name: LeafAStep, slot: Body, size: [3, 0.5, 3], at: [8, 9.5, 0], material: moss}
  - {name: Stripe, slot: Accessory, size: [8.5, 0.25, 0.75], at: [3.75, 10.125, 0]}
  - {name: LeafB, slot: Body, size: [5, 0.5, 7.5], at: [-1.5, 11.25, 3.25], material: moss}
  - {name: LeafBStep, slot: Body, size: [3, 0.5, 3], at: [-1.5, 11, 8], material: moss}
  - {name: LeafC, slot: Trim, size: [6.5, 0.5, 4], at: [-3, 12.75, -2.25], material: moss}
  - {name: LeafCStep, slot: Trim, size: [3, 0.5, 2.5], at: [-7, 12.5, -2.25], material: moss}
```

## Reviews

- 2026-12-02, world worker (B64). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status build (spec only, not exported): waiting for Ethan's look at the pilot.
