---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: PowerBridge
name: Power bridge
world: 3
kind: prop
status: concept
height: 1
blocks: 4
tris: 48
budget: 300
collision: Box
footprint: [12, 4, 1]
palette: ["#3A4468", "#FFC93C", "#3FE6F5"]
roles: [body, trim, glow]
---
# Power bridge (World 3 Neon Nexus, pilot kit)

The raised bridge a Power Node opens: a 12 by 4 stud steel deck with a yellow rail down each side and a cyan power line down its middle. In the pilot it is data only, in its closed state (absent): it is not placed in the world, and the shortcut rows of data/WorldGen3 give where it would stand. Walkable.

- **Cells**: `glow`, `metal` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [12, 4, 1] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 48, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 1; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Deck, slot: Body, size: [12, 0.5, 4], at: [0, 0.25, 0], material: metal}
  - {name: RailA, slot: Trim, size: [12, 0.5, 0.25], at: [0, 0.75, 1.875], material: metal}
  - {name: RailB, slot: Trim, size: [12, 0.5, 0.25], at: [0, 0.75, -1.875], material: metal}
  - {name: Line, slot: Glow, size: [11, 0.25, 0.5], at: [0, 0.625, 0], material: glow}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
