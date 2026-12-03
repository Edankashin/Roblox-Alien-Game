---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: BubbleVent
name: Bubble vent
world: 5
kind: prop
status: concept
height: 9.75
blocks: 8
tris: 96
palette: ["#3A4A8C", "#5C6CB0", "#7FE8FF"]
roles: [body, second, glow]
---
# Bubble vent (World 5 Pearlreef, concept picture 'Bubble Vent (Boost)')

A dark blue stone ring with a lighter inner ring and a cyan Neon core, and a column of five floating white and pale cyan Neon bubbles rising to 9 studs. One cyan light (range 14). The boost it will give (launch the player upward) is not built: this is the look only.

- **Where**: Eight around the district: the reef, the kelp forest, the lagoon and the trench rim.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`BubbleVent`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud. The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]].

## Parts

```yaml
parts:
  - {name: BubbleVent0, slot: BodyDark, size: [3.5, 0.75, 3.5], at: [0.0, 0.375, 0.0], material: stone}
  - {name: BubbleVent1, slot: Body, size: [2.25, 1.0, 2.25], at: [0.0, 1.0, 0.0], material: stone}
  - {name: BubbleVent2, slot: Glow, size: [1.25, 0.25, 1.25], at: [0.0, 1.375, 0.0], material: glow}
  - {name: BubbleVent3, slot: Glow, size: [0.75, 0.75, 0.75], at: [0.25, 2.375, 0.0], material: glow}
  - {name: BubbleVent4, slot: Glow, size: [0.5, 0.5, 0.5], at: [-0.5, 3.75, 0.0], material: glow}
  - {name: BubbleVent5, slot: Glow, size: [0.75, 0.75, 0.75], at: [0.5, 5.625, 0.0], material: glow}
  - {name: BubbleVent6, slot: Glow, size: [0.5, 0.5, 0.5], at: [-0.25, 7.5, 0.0], material: glow}
  - {name: BubbleVent7, slot: Glow, size: [0.75, 0.75, 0.75], at: [0.25, 9.375, 0.0], material: glow}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
