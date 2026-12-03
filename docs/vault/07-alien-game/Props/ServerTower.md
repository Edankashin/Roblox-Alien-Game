---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: ServerTower
name: Server tower
world: 3
kind: prop
status: concept
height: 12
blocks: 6
tris: 72
budget: 300
collision: Box
footprint: [4.5, 4.5, 12]
palette: ["#2A3558", "#0F1428", "#5C6C9C", "#3FE6F5"]
roles: [body, second, trim, glow]
---
# Server tower (World 3 Neon Nexus, pilot kit)

A tall black-blue rack cabinet in a stack of lit panels: a plinth, a slab body, two cyan status strips down its front and a steel cap with a short aerial. Sixteen of them in rows make the Server Farm; the aisles between stay 8 studs wide.

- **Cells**: `glow`, `metal`, `stone` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [4.5, 4.5, 12] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 72, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 2; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Plinth, slot: BodyDark, size: [4.5, 1, 4.5], at: [0, 0.5, 0], material: stone}
  - {name: Body, slot: Body, size: [4, 9.5, 4], at: [0, 5.75, 0], material: metal}
  - {name: StripA, slot: Glow, size: [0.5, 5, 0.25], at: [-0.75, 5.5, -2.125], material: glow}
  - {name: StripB, slot: Glow, size: [0.5, 3, 0.25], at: [0.75, 4.5, -2.125], material: glow}
  - {name: Cap, slot: Trim, size: [3.5, 0.5, 3.5], at: [0, 10.75, 0], material: metal}
  - {name: Aerial, slot: Trim, size: [0.25, 1, 0.25], at: [0, 11.5, 0], material: metal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
