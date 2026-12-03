---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: Anemone
name: Anemone
world: 5
kind: prop
status: concept
height: 4.0
blocks: 11
tris: 132
palette: ["#FF7AC8", "#6A4AA8", "#FFE15A"]
roles: [body, second, glow]
---
# Anemone (World 5 Pearlreef, concept picture 'Anemones (Glowing)')

A violet rock base with five tentacles in two pinks, each tilted a little and tipped with a yellow Neon cube, with one pink point light (range 10, brightness 0.8). About 40 in the district; the client only lights the nearest few.

- **Where**: Reef sand, the kelp bed and the coral tops, anywhere clear of the camp, temple and trench.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`Anemone`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud. The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]].

## Parts

```yaml
parts:
  - {name: Anemone0, slot: BodyDark, size: [1.75, 0.75, 1.75], at: [0.0, 0.375, 0.0], material: stone}
  - {name: Anemone1, slot: Body, size: [0.5, 2.75, 0.5], at: [0.0, 2.125, 0.0], material: stone}
  - {name: Anemone2, slot: Glow, size: [0.5, 0.5, 0.5], at: [0.0, 3.75, 0.0], material: glow}
  - {name: Anemone3, slot: Body, size: [0.5, 2.25, 0.5], at: [0.75, 1.875, 0.25], rot: [0, 0, -18], material: stone}
  - {name: Anemone4, slot: Glow, size: [0.5, 0.5, 0.5], at: [0.25, 3.25, 0.25], material: glow}
  - {name: Anemone5, slot: Body, size: [0.5, 2.5, 0.5], at: [-0.75, 2.0, 0.25], rot: [0, 0, 20], material: stone}
  - {name: Anemone6, slot: Glow, size: [0.5, 0.5, 0.5], at: [-0.25, 3.25, 0.25], material: glow}
  - {name: Anemone7, slot: Body, size: [0.5, 2.0, 0.5], at: [0.25, 1.75, -0.75], rot: [0, 0, 12], material: stone}
  - {name: Anemone8, slot: Glow, size: [0.5, 0.5, 0.5], at: [0.5, 3.0, -0.75], material: glow}
  - {name: Anemone9, slot: Body, size: [0.5, 2.0, 0.5], at: [-0.25, 1.75, 0.75], rot: [0, 0, -12], material: stone}
  - {name: Anemone10, slot: Glow, size: [0.5, 0.5, 0.5], at: [-0.5, 3.0, 0.75], material: glow}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
