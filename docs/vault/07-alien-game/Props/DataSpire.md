---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: DataSpire
name: Data spire
world: 3
kind: prop
status: concept
height: 50
blocks: 10
tris: 120
budget: 600
collision: Box
footprint: [12, 12, 50]
palette: ["#3A4468", "#141B33", "#5C6C9C", "#C04CE8", "#3FE6F5"]
roles: [body, second, trim, accent, glow]
---
# Data spire (World 3 Neon Nexus, pilot kit)

The landmark of Neon Nexus, seen from everywhere: a dark plinth under three stepped tiers narrowing to a steel top, a cyan needle, one long cyan core strip down the front and a magenta halo floating round the top. 50 studs tall, a walk-around base; the halo and needle never collide.

- **Cells**: `glow`, `metal`, `stone` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [12, 12, 50] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 600 triangles (the estimate before culling is 120, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 6; one small light in the recipe.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Plinth, slot: BodyDark, size: [12, 2, 12], at: [0, 1, 0], material: stone}
  - {name: TierLow, slot: Body, size: [10, 14, 10], at: [0, 9, 0], material: metal}
  - {name: TierMid, slot: Body, size: [6.5, 16, 6.5], at: [0, 24, 0], material: metal}
  - {name: TierTop, slot: Trim, size: [3.5, 10, 3.5], at: [0, 37, 0], material: metal}
  - {name: Needle, slot: Glow, size: [1, 8, 1], at: [0, 46, 0], material: glow}
  - {name: Core, slot: Glow, size: [1.5, 22, 0.25], at: [0, 14, -5.125], material: glow}
  - {name: HaloN, slot: Accessory, size: [9, 0.5, 1], at: [0, 40, 3.5], material: glow}
  - {name: HaloS, slot: Accessory, size: [9, 0.5, 1], at: [0, 40, -3.5], material: glow}
  - {name: HaloE, slot: Accessory, size: [1, 0.5, 6], at: [3.5, 40, 0], material: glow}
  - {name: HaloW, slot: Accessory, size: [1, 0.5, 6], at: [-3.5, 40, 0], material: glow}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
