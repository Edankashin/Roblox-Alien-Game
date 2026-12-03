---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: NeonConduit
name: Neon conduit
world: 3
kind: prop
status: concept
height: 1.25
blocks: 5
tris: 60
budget: 300
collision: None
footprint: [6.5, 1.25, 1.25]
palette: ["#2A3558", "#FFC93C", "#C04CE8", "#C04CE8"]
roles: [body, trim, accent, glow]
---
# Neon conduit (World 3 Neon Nexus, pilot kit)

A thick pipe run along the ground with a glowing magenta line down its length and a yellow clamp at each end, a short riser at one end. It carries the power-routing story: the lit conduits lead from the Power Nodes to the shortcuts. Never collides, so it is a decoration to walk over.

- **Cells**: `glow`, `metal` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [6.5, 1.25, 1.25] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 60, not yet measured: the mesh is not exported); collision `None` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 1; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Pipe, slot: Body, size: [6, 0.75, 0.75], at: [0, 0.375, 0], material: metal}
  - {name: Line, slot: Glow, size: [5.5, 0.25, 0.25], at: [0, 0.875, 0], material: glow}
  - {name: ClampL, slot: Trim, size: [0.5, 1, 1], at: [-2.5, 0.5, 0], material: metal}
  - {name: ClampR, slot: Trim, size: [0.5, 1, 1], at: [2.5, 0.5, 0], material: metal}
  - {name: Riser, slot: Body, size: [0.75, 1.25, 0.75], at: [3.125, 0.625, 0], material: metal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
