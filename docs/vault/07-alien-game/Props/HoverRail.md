---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: HoverRail
name: Hover rail
world: 3
kind: prop
status: concept
height: 1.75
blocks: 6
tris: 72
budget: 300
collision: None
footprint: [10, 2.5, 1.75]
palette: ["#3A4468", "#FFC93C", "#121830", "#3FE6F5"]
roles: [body, trim, second, glow]
---
# Hover rail (World 3 Neon Nexus, pilot kit)

Ten studs of the hover-train track: a flat steel beam a stud off the ground on two low supports, two yellow rails and a cyan glow line between them. The pilot keeps the track low so every stop is reached on foot; nothing on it collides, so a player can walk across it anywhere. Laid end to end along a line.

- **Cells**: `glow`, `metal`, `stone` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [10, 2.5, 1.75] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 72, not yet measured: the mesh is not exported); collision `None` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 1; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Beam, slot: Body, size: [10, 0.5, 2.5], at: [0, 1.25, 0], material: metal}
  - {name: RailA, slot: Trim, size: [10, 0.25, 0.25], at: [0, 1.625, 0.875], material: metal}
  - {name: RailB, slot: Trim, size: [10, 0.25, 0.25], at: [0, 1.625, -0.875], material: metal}
  - {name: Line, slot: Glow, size: [9.5, 0.25, 0.5], at: [0, 1.625, 0], material: glow}
  - {name: SupportA, slot: BodyDark, size: [0.75, 1, 1.5], at: [-4, 0.5, 0], material: stone}
  - {name: SupportB, slot: BodyDark, size: [0.75, 1, 1.5], at: [4, 0.5, 0], material: stone}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
