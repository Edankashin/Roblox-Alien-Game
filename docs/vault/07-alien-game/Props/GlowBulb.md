---
tags: [alien-game, prop, blocky, starhollow]
up: "[[Alien-Game]]"
id: GlowBulb
name: Glow bulb
world: 1
kind: prop
status: build
height: 3.25
blocks: 12
tris: 144
budget: 200
collision: None
footprint: [2.5, 1.5, 3.25]
palette: ["#3E9B45", "#2E8B3A", "#FFC93C", "#FF7ACB"]
roles: [body, second, glow, accent]
---
# Glow bulb (World 1 Verdant Wilds, B64)

A bulb plant: a thin green stem with two broad leaves and a big yellow bulb on top with a small pink cap, all of it glowing. It carries a small warm light, so a few of them make an island of light at night and a bright dot by day.

- **Cells**: plain cells on the stem and leaves; the bulb and cap `glow` (Neon); the game's recipe adds a small point light (range 10) that the mesh does not carry
- **Scale**: small and scattered a few at a time (the kit budgets 72 lights a world, one per bulb)
- **Footprint**: [2.5, 1.5, 3.25] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 200 triangles (the estimate before culling is 144, not yet measured: the mesh is not exported); collision `None` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported).

Rules: [[Blocky-Style]] "Environment" and its "Verdant re-dress (B64)" section (the pack's Verdant palette: dark green 2E8B3A, lime 9BCB3A, yellow FFC93C, cyan, violet, pink FF7ACB). Decision B64 in [[Decisions]]; background in [[Redesign-Review]] item 5. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Stem, slot: Body, size: [0.25, 1.75, 0.25], at: [0, 0.875, 0]}
  - {name: Leaf, slot: BodyDark, size: [1.25, 0.25, 0.5], at: [0.75, 0.75, 0], rot: [0, 0, 22]}
  - {name: LeafL, slot: BodyDark, size: [1, 0.25, 0.5], at: [-0.625, 0.625, 0.25], rot: [0, 0, -25]}
  - {name: Bulb, slot: Glow, size: [1, 1, 1], at: [0, 2.25, 0]}
  - {name: BulbWaist, slot: Glow, size: [0.75, 0.25, 0.75], at: [0, 1.625, 0]}
  - {name: Cap, slot: Accessory, size: [0.5, 0.5, 0.5], at: [0, 3, 0]}
```

## Reviews

- 2026-12-02, world worker (B64). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status spec: waiting for Ethan's look at the pilot.
