---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: GardenPod
name: Garden pod
world: 3
kind: prop
status: concept
height: 3.75
blocks: 8
tris: 96
budget: 300
collision: Box
footprint: [6, 5, 3.75]
palette: ["#3A4468", "#2F8F5A", "#FFC93C", "#FF7ACB"]
roles: [body, second, trim, accent]
---
# Garden pod (World 3 Neon Nexus, pilot kit)

An engineered rooftop garden: a steel tray with green soil, four yellow posts under a pale glass canopy and a pink crystal bloom in the middle. Holographic plants stand beside it (HoloPlant). The tray is 1 stud high; the canopy is above head height at 3.5 studs, the posts do not collide.

- **Cells**: `crystal`, `metal`, `moss` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [6, 5, 3.75] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 96, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 0; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Tray, slot: Body, size: [6, 1, 5], at: [0, 0.5, 0], material: metal}
  - {name: Soil, slot: BodyDark, size: [5.5, 0.25, 4.5], at: [0, 1.125, 0], material: moss}
  - {name: Post, slot: Trim, size: [0.25, 2.25, 0.25], at: [2.625, 2.375, 2.125], material: metal}
  - {name: PostB, slot: Trim, size: [0.25, 2.25, 0.25], at: [-2.625, 2.375, 2.125], material: metal}
  - {name: PostC, slot: Trim, size: [0.25, 2.25, 0.25], at: [2.625, 2.375, -2.125], material: metal}
  - {name: PostD, slot: Trim, size: [0.25, 2.25, 0.25], at: [-2.625, 2.375, -2.125], material: metal}
  - {name: Canopy, slot: Trim, size: [6, 0.25, 5], at: [0, 3.625, 0], material: crystal}
  - {name: Bloom, slot: Accessory, size: [0.75, 1.5, 0.75], at: [0, 1.75, 0], material: crystal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
