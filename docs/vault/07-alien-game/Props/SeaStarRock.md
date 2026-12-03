---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: SeaStarRock
name: Sea-star rock
world: 5
kind: prop
status: concept
height: 1.75
blocks: 8
tris: 96
palette: ["#7A86C8", "#5C6AB0", "#FF8A3C"]
roles: [body, second, accent]
---
# Sea-star rock (World 5 Pearlreef, 'Reef Plateaus' and tide-pool dressing)

A blue slate rock pair (collide) with an orange sea star on top: a centre block, two crossing arms and two pale tips, plus a small pink star on the side rock. No light.

- **Where**: Round the Tide Pools (south-west, 16) and 14 more on the reef flats.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`SeaStarRock`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]].

## Parts

```yaml
parts:
  - {name: SeaStarRock0, slot: Body, size: [3.0, 1.5, 2.5], at: [0.0, 0.75, 0.0], material: stone}
  - {name: SeaStarRock1, slot: Body, size: [1.75, 1.25, 1.75], at: [1.5, 0.625, 1.0], material: stone}
  - {name: SeaStarRock2, slot: Body, size: [1.0, 0.25, 1.0], at: [-0.25, 1.625, 0.0], material: stone}
  - {name: SeaStarRock3, slot: Body, size: [1.5, 0.25, 0.5], at: [-0.25, 1.625, 0.0], material: stone}
  - {name: SeaStarRock4, slot: Body, size: [0.5, 0.25, 1.5], at: [-0.25, 1.625, 0.0], material: stone}
  - {name: SeaStarRock5, slot: Body, size: [0.5, 0.25, 0.5], at: [-1.0, 1.625, 0.0], material: stone}
  - {name: SeaStarRock6, slot: Body, size: [0.5, 0.25, 0.5], at: [0.75, 1.625, 0.0], material: stone}
  - {name: SeaStarRock7, slot: Body, size: [0.75, 0.25, 0.75], at: [1.5, 1.375, 1.0], material: stone}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
