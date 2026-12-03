---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: RooftopLedge
name: Rooftop ledge
world: 3
kind: prop
status: concept
height: 2.5
blocks: 4
tris: 48
budget: 300
collision: Box
footprint: [4.25, 4.25, 2.5]
palette: ["#5C6C9C", "#1E2A4A", "#FFC93C", "#C04CE8"]
roles: [body, second, trim, glow]
---
# Rooftop ledge (World 3 Neon Nexus, pilot kit)

A chunky steel step for the rooftop parkour: a flat 4.25 stud top 2.5 studs up, a yellow edge trim all round it, a hazard bar and a magenta vent line on the front. Jumpable from the ground or the next roof; placed in runs about 6 studs apart.

- **Cells**: `glow`, `metal`, `stone` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [4.25, 4.25, 2.5] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 48, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 1; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Block, slot: Body, size: [4, 2.25, 4], at: [0, 1.125, 0], material: stone}
  - {name: Edge, slot: Trim, size: [4.25, 0.25, 4.25], at: [0, 2.375, 0], material: metal}
  - {name: Bar, slot: Trim, size: [3, 0.5, 0.25], at: [0, 1.5, -2.125], material: metal}
  - {name: Vent, slot: Glow, size: [3, 0.25, 0.25], at: [0, 0.5, -2.125], material: glow}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
