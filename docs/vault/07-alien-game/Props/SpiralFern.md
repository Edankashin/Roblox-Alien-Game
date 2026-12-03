---
tags: [alien-game, prop, blocky, starhollow]
up: "[[Alien-Game]]"
id: SpiralFern
name: Spiral fern
world: 1
kind: prop
status: build
height: 2.5
blocks: 8
tris: 96
budget: 200
collision: None
footprint: [1.5, 2.25, 2.5]
palette: ["#3FA84A", "#9BCB3A"]
roles: [body, second]
---
# Spiral fern (World 1 Verdant Wilds, B64)

A knee-to-head-high curled fern: a stout stem that leans forward and rolls over into a fiddlehead spiral at the top, the curl in lime against a deeper green stem. It sits in clumps through the meadow understory and under the broadleaf trees.

- **Cells**: plain cells (the blocks are too small for a motif)
- **Scale**: scatter at 0.8 to 1.3 times, which runs it from knee to head height
- **Footprint**: [1.5, 2.25, 2.5] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 200 triangles (the estimate before culling is 96, not yet measured: the mesh is not exported); collision `None` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported).

Rules: [[Blocky-Style]] "Environment" and its "Verdant re-dress (B64)" section (the pack's Verdant palette: dark green 2E8B3A, lime 9BCB3A, yellow FFC93C, cyan, violet, pink FF7ACB). Decision B64 in [[Decisions]]; background in [[Redesign-Review]] item 5. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Stem, slot: Body, size: [0.5, 1.25, 0.5], at: [0, 0.625, 0]}
  - {name: StemUp, slot: Body, size: [0.5, 0.75, 0.5], at: [0, 1.625, 0.25]}
  - {name: Arm, slot: BodyDark, size: [0.5, 0.5, 1.25], at: [0, 2.25, 0.75]}
  - {name: Drop, slot: BodyDark, size: [0.5, 0.75, 0.5], at: [0, 1.875, 1.5]}
  - {name: Curl, slot: BodyDark, size: [0.5, 0.5, 0.5], at: [0, 1.375, 1.25]}
  - {name: Tuck, slot: BodyDark, size: [0.5, 0.25, 0.5], at: [0, 1.25, 0.75]}
  - {name: Leaflet, slot: BodyDark, size: [0.75, 0.25, 0.5], at: [0.5, 1.5, 0], mirror: x}
```

## Reviews

- 2026-12-02, world worker (B64). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status spec: waiting for Ethan's look at the pilot.
