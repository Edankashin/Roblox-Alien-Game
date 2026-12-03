---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: BrainCoral
name: Brain coral
world: 5
kind: prop
status: concept
height: 4.0
blocks: 8
tris: 96
palette: ["#F2A0C0", "#C9709C", "#FDE0EA"]
roles: [body, second, accent]
---
# Brain coral dome (World 5 Pearlreef, concept picture 'Coral Towers (Variants)')

A stepped pink dome on a rose rock base: four stacked slabs getting smaller, three darker grooves across the middle like the folds of a brain. No light, no collision.

- **Where**: The Reef and its flats (about 46 in the pilot, scale 0.9 to 1.5) and a few on the rock rim.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`BrainCoral`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]], [[BrainCoral]], [[TubeCoral]], [[TableCoral]], [[PearlLantern]].

## Parts

```yaml
parts:
  - {name: BrainCoral0, slot: Body, size: [4.5, 0.75, 4.25], at: [0.0, 0.375, 0.0], material: stone}
  - {name: BrainCoral1, slot: Body, size: [4.25, 1.0, 3.75], at: [0.0, 1.25, 0.0], material: stone}
  - {name: BrainCoral2, slot: Body, size: [3.5, 1.0, 3.25], at: [0.0, 2.25, 0.0], material: stone}
  - {name: BrainCoral3, slot: Body, size: [2.5, 0.75, 2.5], at: [0.0, 3.125, 0.0], material: stone}
  - {name: BrainCoral4, slot: Body, size: [1.5, 0.5, 1.25], at: [0.0, 3.75, 0.0], material: stone}
  - {name: BrainCoral5, slot: Body, size: [4.25, 0.25, 0.25], at: [0.0, 1.875, -1.25], material: stone}
  - {name: BrainCoral6, slot: Body, size: [4.25, 0.25, 0.25], at: [0.0, 1.875, 0.0], material: stone}
  - {name: BrainCoral7, slot: Body, size: [4.25, 0.25, 0.25], at: [0.0, 1.875, 1.25], material: stone}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
