---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: PowerNode
name: Power node
world: 3
kind: prop
status: concept
height: 5
blocks: 5
tris: 60
budget: 300
collision: Box
footprint: [3.5, 3.5, 5]
palette: ["#5C6C9C", "#1E2A4A", "#FFC93C", "#C04CE8", "#FFC93C"]
roles: [body, second, trim, accent, glow]
---
# Power node (World 3 Neon Nexus, pilot kit)

A switch post for the power-routing shortcuts: a dark base, a steel pylon, two magenta fins and a glowing yellow core on top that shows the node is live. Conduits run to it; when the core is lit the marked shortcut works. Unlit versions come from the same shape by the lighting pass.

- **Cells**: `glow`, `metal`, `stone` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [3.5, 3.5, 5] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 60, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 1; one small light in the recipe.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Base, slot: BodyDark, size: [3.5, 1, 3.5], at: [0, 0.5, 0], material: stone}
  - {name: Pylon, slot: Body, size: [1.25, 2.5, 1.25], at: [0, 2.25, 0], material: metal}
  - {name: FinL, slot: Accessory, size: [0.25, 1.5, 1], at: [-0.875, 2, 0], material: metal}
  - {name: FinR, slot: Accessory, size: [0.25, 1.5, 1], at: [0.875, 2, 0], material: metal}
  - {name: Core, slot: Glow, size: [1.5, 1.5, 1.5], at: [0, 4.25, 0], material: glow}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
