---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: KelpStalk
name: Kelp stalk
world: 5
kind: prop
status: concept
height: 12.75
blocks: 9
tris: 108
palette: ["#6FC03A", "#3FA83A", "#9AD94A"]
roles: [body, second, accent]
---
# Kelp stalk (World 5 Pearlreef, concept picture 'Kelp')

A 10-stud stalk of six stacked blocks in three greens, each shifted a little off the one below, with three broad blades tilted out. Reads as swaying kelp from a distance; the sway itself is not built (client animation later). No light, no collision.

- **Where**: The Kelp Forest (east, centre (74, 28)): 120 on the kelp bed at 4.2 studs apart, scale 0.8 to 1.5, plus 14 at the temple's foot.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`KelpStalk`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]].

## Parts

```yaml
parts:
  - {name: KelpStalk0, slot: Body, size: [1.0, 2.25, 0.75], at: [0.25, 1.125, 0.0], material: moss}
  - {name: KelpStalk1, slot: Body, size: [1.0, 2.25, 0.75], at: [-0.25, 3.125, 0.0], material: moss}
  - {name: KelpStalk2, slot: Body, size: [1.0, 2.25, 0.75], at: [0.25, 5.375, 0.0], material: moss}
  - {name: KelpStalk3, slot: Body, size: [1.0, 2.25, 0.75], at: [-0.25, 7.375, 0.0], material: moss}
  - {name: KelpStalk4, slot: Body, size: [1.0, 2.25, 0.75], at: [0.25, 9.625, 0.0], material: moss}
  - {name: KelpStalk5, slot: Body, size: [1.0, 2.25, 0.75], at: [-0.25, 11.625, 0.0], material: moss}
  - {name: KelpStalk6, slot: Body, size: [1.75, 0.25, 0.5], at: [1.0, 4.375, 0.0], rot: [0, 0, 20], material: moss}
  - {name: KelpStalk7, slot: Body, size: [1.5, 0.25, 0.5], at: [-1.0, 8.125, 0.0], rot: [0, 0, -22], material: moss}
  - {name: KelpStalk8, slot: Body, size: [1.25, 0.25, 0.5], at: [1.0, 10.625, 0.0], rot: [0, 0, 18], material: moss}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
