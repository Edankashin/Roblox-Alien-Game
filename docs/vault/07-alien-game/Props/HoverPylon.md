---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: HoverPylon
name: Hover pylon
world: 3
kind: prop
status: concept
height: 12
blocks: 4
tris: 48
budget: 300
collision: Box
footprint: [2.5, 3, 12]
palette: ["#3A4468", "#141B33", "#5C6C9C", "#3FE6F5"]
roles: [body, second, trim, glow]
---
# Hover pylon (World 3 Neon Nexus, pilot kit)

The 12 stud support of the raised track: a concrete foot, a slim steel column with one cyan strip down its front and a wide cap the beam rests on. Placed every 20 studs round the ring, standing in the ground (a pylon on the podium or the rim is buried to its foot, so its top stays 12 studs up). The column is a pole 1 stud wide; walking routes pass between the pylons.

- **Cells**: `glow`, `metal`, `stone` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [2.5, 3, 12] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 48, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 1; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Foot, slot: BodyDark, size: [2, 1, 2], at: [0, 0.5, 0], material: stone}
  - {name: Column, slot: Body, size: [1, 10, 1.25], at: [0, 6, 0], material: metal}
  - {name: Strip, slot: Glow, size: [0.25, 6, 0.25], at: [0, 6, -0.75], material: glow}
  - {name: Cap, slot: Trim, size: [2.5, 1, 3], at: [0, 11.5, 0], material: metal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
