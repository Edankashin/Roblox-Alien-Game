---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: StarLamp
name: Star lamp
world: 6
kind: prop
status: concept
height: 7.75
blocks: 7
tris: 84
palette: ["#F5C842", "#D8A030", "#D8A030", "#FFF2A8"]
roles: [body, second, accent, glow]
---
# Star lamp (World 6 Dreamdrift, concept picture 'Crescent Arches' stars and the gold lamps along the pictured stairs)

A gold pole under a five-armed glowing star (a cross and two turned bars, a white core). One warm light (range 26). The pole collides.

- **Where**: Four at the camp corners and along the cliff, hollow and Moon Isle roads, every 16 studs.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`StarLamp`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: StarLamp0, slot: Accessory, size: [1.00, 0.50, 1.00], at: [0.00, 0.25, 0.00], material: crystal}
  - {name: StarLamp1, slot: Body, size: [0.50, 5.50, 0.50], at: [0.00, 3.00, 0.00], material: metal}
  - {name: StarLamp2, slot: Glow, size: [2.50, 0.75, 0.75], at: [0.00, 6.50, 0.00], material: glow}
  - {name: StarLamp3, slot: Glow, size: [0.75, 2.50, 0.75], at: [0.00, 6.50, 0.00], material: glow}
  - {name: StarLamp4, slot: Glow, size: [2.00, 0.50, 0.75], at: [0.00, 6.50, 0.00], rot: [0, 0, 22], material: glow}
  - {name: StarLamp5, slot: Glow, size: [2.00, 0.50, 0.75], at: [0.00, 6.50, 0.00], rot: [0, 0, -24], material: glow}
  - {name: StarLamp6, slot: Glow, size: [1.00, 1.00, 1.00], at: [0.00, 6.50, 0.00], material: glow}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
