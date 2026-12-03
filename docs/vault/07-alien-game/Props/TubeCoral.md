---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: TubeCoral
name: Tube coral
world: 5
kind: prop
status: concept
height: 5.0
blocks: 11
tris: 132
palette: ["#FF9A3C", "#6A4AA8", "#FFB05C"]
roles: [body, second, accent]
---
# Tube coral cluster (World 5 Pearlreef, concept picture 'Coral Towers (Variants)')

Five upright orange and pink tubes of different heights on a violet base, each capped with a dark red hollow. No light, no collision.

- **Where**: The Reef flats (about 50, scale 0.9 to 1.4) and along the rock rim.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`TubeCoral`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]], [[BrainCoral]], [[TubeCoral]], [[TableCoral]], [[PearlLantern]].

## Parts

```yaml
parts:
  - {name: TubeCoral0, slot: BodyDark, size: [3.25, 0.75, 3.0], at: [0.0, 0.375, 0.0], material: stone}
  - {name: TubeCoral1, slot: Body, size: [1.0, 4.25, 1.0], at: [0.0, 2.875, 0.0], material: stone}
  - {name: TubeCoral2, slot: Body, size: [0.5, 0.25, 0.5], at: [0.0, 4.875, 0.0], material: stone}
  - {name: TubeCoral3, slot: Body, size: [1.0, 3.25, 1.0], at: [1.0, 2.375, 0.5], material: stone}
  - {name: TubeCoral4, slot: Body, size: [0.5, 0.25, 0.5], at: [1.0, 3.875, 0.5], material: stone}
  - {name: TubeCoral5, slot: Body, size: [1.0, 2.75, 1.0], at: [-1.0, 2.125, 0.5], material: stone}
  - {name: TubeCoral6, slot: Body, size: [0.5, 0.25, 0.5], at: [-1.0, 3.625, 0.5], material: stone}
  - {name: TubeCoral7, slot: Body, size: [1.0, 3.5, 1.0], at: [0.5, 2.5, -1.0], material: stone}
  - {name: TubeCoral8, slot: Body, size: [0.5, 0.25, 0.5], at: [0.5, 4.375, -1.0], material: stone}
  - {name: TubeCoral9, slot: Body, size: [1.0, 2.25, 1.0], at: [-0.5, 1.875, -1.0], material: stone}
  - {name: TubeCoral10, slot: Body, size: [0.5, 0.25, 0.5], at: [-0.5, 2.875, -1.0], material: stone}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
