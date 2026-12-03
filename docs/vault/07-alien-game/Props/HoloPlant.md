---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: HoloPlant
name: Holo plant
world: 3
kind: prop
status: concept
height: 3
blocks: 5
tris: 60
budget: 300
collision: None
footprint: [2, 2, 3]
palette: ["#5C6C9C", "#1E2A4A", "#FF7ACB", "#3FE6F5"]
roles: [body, second, accent, glow]
---
# Holo plant (World 3 Neon Nexus, pilot kit)

A hologram flower in a small steel pot: a cyan stem, two crossed cyan leaves and a pink bloom, all lit. It is the neon world's plant (no conventional trees), small, with one soft light. Never collides.

- **Cells**: `crystal`, `glow`, `metal` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [2, 2, 3] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 60, not yet measured: the mesh is not exported); collision `None` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 3; one small light in the recipe.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Pot, slot: Body, size: [1.5, 0.75, 1.5], at: [0, 0.375, 0], material: metal}
  - {name: Stem, slot: Glow, size: [0.25, 1.25, 0.25], at: [0, 1.375, 0], material: glow}
  - {name: LeafA, slot: Glow, size: [1.75, 0.25, 0.5], at: [0, 1.875, 0], material: glow}
  - {name: LeafB, slot: Glow, size: [0.5, 0.25, 1.75], at: [0, 2.25, 0], material: glow}
  - {name: Bloom, slot: Accessory, size: [0.5, 0.5, 0.5], at: [0, 2.75, 0], material: crystal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
