---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: HoverStop
name: Hover stop
world: 3
kind: prop
status: concept
height: 4.5
blocks: 7
tris: 84
budget: 300
collision: Box
footprint: [12, 6.25, 4.5]
palette: ["#4A5A8C", "#1E2A4A", "#FFC93C", "#C04CE8", "#3FE6F5"]
roles: [body, second, trim, accent, glow]
---
# Hover stop (World 3 Neon Nexus, pilot kit)

A station on the raised hover-train ring: a 12 by 6 stud deck half a stud thick with a cyan edge light along its -Z (track) edge, two yellow posts under a dark roof, a magenta sign and a bench. It is placed on a raised stud-high-by-twelve block of ground (a plateau in the generator) so its deck is level with the track; a ramp of walkable steps leads up to it, so the stop is always reached on foot. Turn it so the lit edge faces the track.

- **Cells**: `glow`, `metal` (`metal` is the steel and slate, `stone` the concrete, `glow` the lit parts)
- **Footprint**: [12, 6.25, 4.5] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 84, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported). Neon parts: 2; one small light in the recipe.

Rules: [[Blocky-Style]] "Environment" and its "Neon Nexus pilot kit" section (the pack's Neon palette: navy 1E2A4A, slate 3A4468, steel 5C6C9C, cyan 3FE6F5, magenta C04CE8, pink FF7ACB, yellow FFC93C). Spec: `media/redesign-2026-12/design/START_HERE.md`, "World 3: Neon Nexus"; background in [[Redesign-Review]]. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Platform, slot: Body, size: [12, 0.5, 6], at: [0, 0.25, 0], material: metal}
  - {name: EdgeLight, slot: Glow, size: [12, 0.25, 0.25], at: [0, 0.375, -3.125], material: glow}
  - {name: PostA, slot: Trim, size: [0.5, 3.5, 0.5], at: [4.5, 2.25, 0], material: metal}
  - {name: PostB, slot: Trim, size: [0.5, 3.5, 0.5], at: [-4.5, 2.25, 0], material: metal}
  - {name: Roof, slot: BodyDark, size: [11, 0.5, 4], at: [0, 4.25, 0], material: metal}
  - {name: Sign, slot: Accessory, size: [3, 1, 0.25], at: [0, 3.25, -2], material: glow}
  - {name: Bench, slot: Trim, size: [3, 0.5, 1], at: [0, 0.75, -1.75], material: metal}
```

## Reviews

- 2026-12-03, world worker (Neon Nexus pilot kit). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status concept: waiting for Ethan's look at the pilot.
