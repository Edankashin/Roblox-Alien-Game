---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: CityBlock
name: City block
world: 3
kind: prop
status: concept
height: 6
blocks: 6
tris: 72
budget: 300
collision: Box
footprint: [8, 8, 6]
palette: ["#3A4468", "#5C6C9C", "#FFC93C", "#FFC93C"]
roles: [body, second, trim, glow]
---
# City block (World 3 Neon Nexus, pilot kit)

The stackable building block of the stacked city: a plain slate body under a flat, walkable roof slab, with two lit yellow windows and a trim stripe on the front. The roof is 6 studs up at scale 1 (3.6 to 9 over the scale range 0.6 to 1.5), flat and 8.5 studs square, so a jump from the next roof lands on it. Placed in groups and stacked (a second block on a lift) it makes the skyline and the rooftop routes.

- **Cells**: `glow`, `metal`, `stone` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [8, 8, 6] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 72, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 2; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Body, slot: Body, size: [8, 5.5, 8], at: [0, 2.75, 0], material: stone}
  - {name: Roof, slot: BodyDark, size: [8.5, 0.5, 8.5], at: [0, 5.75, 0], material: stone}
  - {name: Trim, slot: Trim, size: [8.25, 0.25, 0.25], at: [0, 4.5, -4.125], material: metal}
  - {name: WindowA, slot: Glow, size: [1.5, 1, 0.25], at: [-2, 3, -4.125], material: glow}
  - {name: WindowB, slot: Glow, size: [1.5, 1, 0.25], at: [2, 3, -4.125], material: glow}
  - {name: Door, slot: Trim, size: [1.5, 2.25, 0.25], at: [0, 1.125, -4.125], material: metal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
