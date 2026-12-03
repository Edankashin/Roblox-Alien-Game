---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: CoralFan
name: Coral fan
world: 5
kind: prop
status: concept
height: 4.76
blocks: 21
tris: 252
palette: ["#F06BA8", "#C94C8E", "#FFB3D9"]
roles: [body, second, accent]
---
# Coral fan (World 5 Pearlreef, concept picture 'Coral Towers' and 'Sea Fans')

A branching coral fan on a small rock base: one tall trunk, two arms tilted out and two outer tips, lighter at the tips, a pale cap block on top. Three colourways, one recipe each: `CoralFanPink` (F06BA8), `CoralFanViolet` (B070E8), `CoralFanGold` (F5B84A). No light and no collision.

- **Where**: The Reef's coral hills and mounds and the flats (about 170 in the pilot, a third of every prop placed), reef-side of the camp. Scale 0.8 to 1.3.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`CoralFanPink`, `CoralFanViolet`, `CoralFanGold`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]].

## Parts

```yaml
parts:
  - {name: CoralFanPink0, slot: BodyDark, size: [1.5, 1.0, 1.5], at: [0.0, 0.5, 0.0], material: crystal}
  - {name: CoralFanPink1, slot: Body, size: [1.0, 3.5, 0.75], at: [0.0, 2.5, 0.0], material: crystal}
  - {name: CoralFanPink2, slot: Body, size: [0.75, 3.0, 0.75], at: [1.0, 3.0, 0.0], rot: [0, 0, -22], material: crystal}
  - {name: CoralFanPink3, slot: Body, size: [0.75, 2.5, 0.75], at: [-1.0, 2.75, 0.0], rot: [0, 0, 24], material: crystal}
  - {name: CoralFanPink4, slot: Body, size: [0.5, 2.0, 0.5], at: [2.0, 3.75, 0.0], rot: [0, 0, -25], material: crystal}
  - {name: CoralFanPink5, slot: Body, size: [0.5, 2.0, 0.5], at: [-2.0, 3.5, 0.0], rot: [0, 0, 25], material: crystal}
  - {name: CoralFanPink6, slot: Body, size: [0.75, 0.75, 0.75], at: [0.0, 4.375, 0.0], material: crystal}
  - {name: CoralFanViolet0, slot: BodyDark, size: [1.5, 1.0, 1.5], at: [0.0, 0.5, 0.0], material: crystal}
  - {name: CoralFanViolet1, slot: Body, size: [1.0, 3.5, 0.75], at: [0.0, 2.5, 0.0], material: crystal}
  - {name: CoralFanViolet2, slot: Body, size: [0.75, 3.0, 0.75], at: [1.0, 3.0, 0.0], rot: [0, 0, -22], material: crystal}
  - {name: CoralFanViolet3, slot: Body, size: [0.75, 2.5, 0.75], at: [-1.0, 2.75, 0.0], rot: [0, 0, 24], material: crystal}
  - {name: CoralFanViolet4, slot: Body, size: [0.5, 2.0, 0.5], at: [2.0, 3.75, 0.0], rot: [0, 0, -25], material: crystal}
  - {name: CoralFanViolet5, slot: Body, size: [0.5, 2.0, 0.5], at: [-2.0, 3.5, 0.0], rot: [0, 0, 25], material: crystal}
  - {name: CoralFanViolet6, slot: Body, size: [0.75, 0.75, 0.75], at: [0.0, 4.375, 0.0], material: crystal}
  - {name: CoralFanGold0, slot: BodyDark, size: [1.5, 1.0, 1.5], at: [0.0, 0.5, 0.0], material: crystal}
  - {name: CoralFanGold1, slot: Body, size: [1.0, 3.5, 0.75], at: [0.0, 2.5, 0.0], material: crystal}
  - {name: CoralFanGold2, slot: Body, size: [0.75, 3.0, 0.75], at: [1.0, 3.0, 0.0], rot: [0, 0, -22], material: crystal}
  - {name: CoralFanGold3, slot: Body, size: [0.75, 2.5, 0.75], at: [-1.0, 2.75, 0.0], rot: [0, 0, 24], material: crystal}
  - {name: CoralFanGold4, slot: Body, size: [0.5, 2.0, 0.5], at: [2.0, 3.75, 0.0], rot: [0, 0, -25], material: crystal}
  - {name: CoralFanGold5, slot: Body, size: [0.5, 2.0, 0.5], at: [-2.0, 3.5, 0.0], rot: [0, 0, 25], material: crystal}
  - {name: CoralFanGold6, slot: Body, size: [0.75, 0.75, 0.75], at: [0.0, 4.375, 0.0], material: crystal}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
