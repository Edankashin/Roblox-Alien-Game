---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: CrystalCluster
name: Crystal cluster
world: 2
kind: prop
status: build
height: 7.75
blocks: 5
tris: 60
budget: 300
collision: None
collision_slots: {Trim: None, Accessory: None}
footprint: [3.8, 3.2, 7.7]
palette: ["#B48CFF", "#5C63A8", "#7FE3FF"]
roles: [body, second, glow]
---
# Crystal cluster (World 2 Frostbyte, concept picture "Crystal Cluster, large / small")

Four tilted spires on a slate base: a tall violet B48CFF, a mid violet 8B5CF6, a cyan 7FE3FF and a short violet, all Neon so they glow at night. The large size (`CrystalCluster`, 7 studs) carries one violet point light (range 18); the small size (`CrystalClusterS`, 3 studs, cyan with one violet shard) has none, so the lights budget (72) stays free.

- **Where**: the Crystal Cliffs rim and ledges (x -150 to -104, z 98 to 112), by the frozen lake, flanking the Ice Cave arch. 15 in World 2.
- **Scale**: the large cluster is about a third of the cliff's 25-stud face; scale 0.9 to 1.4 in the placements.
- **Budget**: 300 triangles (not measured: no mesh yet). In the game the block recipes in `tools/blocky/worlds/kit.json` stand in; `src/shared/data/Props.luau` needs a row only when a mesh is exported.

Rules: [[Blocky-Style]] "Frostbyte re-dress". Related recipes the same pass: `CrystalPine` (teal-blue tiers with white caps), `GeyserVent` (dark stone ring, amber Neon core and light), `IceArch` (ice posts, cyan Neon strips). The older `IceCrystalCluster` (single cyan) stays inside the Ice Cave.

## Parts

```yaml
parts:
  - {name: Base, slot: BodyDark, size: [3.75, 0.75, 3.25], at: [0, 0.375, 0], material: stone}
  - {name: Crystal, slot: Body, size: [1.5, 7, 1.5], at: [0, 4.25, 0], material: ice}
  - {name: Crystal2, slot: Body, size: [1.25, 5, 1.25], at: [1.5, 3.25, 0.5], rot: [0, 0, -18], material: ice}
  - {name: Crystal3, slot: Body, size: [1, 3.5, 1], at: [-1.5, 2.5, -0.5], rot: [0, 0, 22], material: ice}
  - {name: Crystal4, slot: Body, size: [0.75, 3, 0.75], at: [0.25, 2.25, -1.5], rot: [-10, 0, 0], material: ice}
  - {name: Heart, slot: Glow, size: [0.5, 2, 0.5], at: [0, 2.5, 0]}
```

## Reviews

- 2026-12-03, terrain worker. Block recipe only; nothing looked at in Studio.
