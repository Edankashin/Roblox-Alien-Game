---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: TableCoral
name: Table coral
world: 5
kind: prop
status: concept
height: 4.25
blocks: 6
tris: 72
palette: ["#3FC4B8", "#8250C8", "#B8F6EE"]
roles: [body, second, accent]
---
# Table coral (World 5 Pearlreef, concept picture 'Reef Plateaus')

A violet stalk under a wide teal table of three stacked plates, the top paler, with a darker front lip; a small stool of rock beside it. No light; the table does not collide.

- **Where**: The Reef and its flats (about 40, scale 0.9 to 1.5).
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`TableCoral`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]], [[BrainCoral]], [[TubeCoral]], [[TableCoral]], [[PearlLantern]].

## Parts

```yaml
parts:
  - {name: TableCoral0, slot: Body, size: [1.25, 2.5, 1.25], at: [0.0, 1.25, 0.0], material: stone}
  - {name: TableCoral1, slot: BodyDark, size: [1.0, 1.25, 1.0], at: [1.5, 0.625, 0.5], material: stone}
  - {name: TableCoral2, slot: Body, size: [6.5, 0.75, 6.0], at: [0.0, 2.875, 0.0], material: stone}
  - {name: TableCoral3, slot: Body, size: [4.75, 0.5, 4.5], at: [0.25, 3.25, 0.0], material: stone}
  - {name: TableCoral4, slot: Body, size: [2.5, 0.5, 2.5], at: [0.5, 4.0, 0.25], material: stone}
  - {name: TableCoral5, slot: Body, size: [6.5, 0.25, 0.5], at: [0.0, 2.375, 3.0], material: stone}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
