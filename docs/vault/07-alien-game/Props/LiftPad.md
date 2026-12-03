---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: LiftPad
name: Lift pad
world: 3
kind: prop
status: concept
height: 3.5
blocks: 6
tris: 72
budget: 300
collision: Box
footprint: [4, 4, 3.5]
palette: ["#3A4468", "#FFC93C", "#3FE6F5"]
roles: [body, trim, glow]
---
# Lift pad (World 3 Neon Nexus, pilot kit)

A marked lift spot: a 4 by 4 stud steel pad with a cyan frame lit round it and a yellow marker post in the middle. Data only for now (no lift mechanics): one pad on the Undercity floor and one on the deck above it mark the Undercity lift, and the closed Power Node shortcuts that are lifts use the same pad. Walkable, the post does not collide.

- **Cells**: `glow`, `metal` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [4, 4, 3.5] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 72, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 4; no light.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Pad, slot: Body, size: [4, 0.5, 4], at: [0, 0.25, 0], material: metal}
  - {name: FrameN, slot: Glow, size: [4, 0.25, 0.5], at: [0, 0.625, 1.75], material: glow}
  - {name: FrameS, slot: Glow, size: [4, 0.25, 0.5], at: [0, 0.625, -1.75], material: glow}
  - {name: FrameE, slot: Glow, size: [0.5, 0.25, 3], at: [1.75, 0.625, 0], material: glow}
  - {name: FrameW, slot: Glow, size: [0.5, 0.25, 3], at: [-1.75, 0.625, 0], material: glow}
  - {name: Post, slot: Trim, size: [0.5, 3, 0.5], at: [0, 2, 0], material: metal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
