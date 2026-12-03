---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: MoonSwing
name: Moon swing
world: 6
kind: prop
status: concept
height: 9.75
blocks: 12
tris: 144
palette: ["#C8B0F0", "#FFFFFF", "#FFF2A8"]
roles: [body, second, glow]
---
# Moon swing (World 6 Dreamdrift, concept picture 'Crescent Arches' (a swing hung from a crescent moon seat))

A pale A-frame with a gold top beam and two glowing finials, two white ropes and a gold crescent seat with a glowing star. One warm light (range 16). The posts collide; the swinging is not built.

- **Where**: One each on the Moon Isle, Sky Garden, Star Isle and the Candy Cliffs summit.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`MoonSwing`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: MoonSwing0, slot: Body, size: [0.75, 9.00, 0.75], at: [-3.50, 4.50, 0.00], material: crystal}
  - {name: MoonSwing1, slot: Body, size: [0.75, 9.00, 0.75], at: [3.50, 4.50, 0.00], material: crystal}
  - {name: MoonSwing2, slot: Body, size: [8.50, 0.75, 1.00], at: [0.00, 9.25, 0.00], material: metal}
  - {name: MoonSwing3, slot: Glow, size: [1.00, 1.00, 1.00], at: [-3.50, 9.25, 0.00], material: glow}
  - {name: MoonSwing4, slot: Glow, size: [1.00, 1.00, 1.00], at: [3.50, 9.25, 0.00], material: glow}
  - {name: MoonSwing5, slot: BodyDark, size: [0.25, 6.75, 0.25], at: [-1.00, 5.75, 0.00], material: crystal}
  - {name: MoonSwing6, slot: BodyDark, size: [0.25, 6.75, 0.25], at: [1.00, 5.75, 0.00], material: crystal}
  - {name: MoonSwing7, slot: Body, size: [2.50, 0.50, 1.00], at: [0.00, 1.50, 0.00], material: metal}
  - {name: MoonSwing8, slot: Body, size: [0.50, 0.50, 1.00], at: [-1.00, 1.75, 0.00], material: metal}
  - {name: MoonSwing9, slot: Body, size: [0.50, 0.50, 1.00], at: [1.00, 1.75, 0.00], material: metal}
  - {name: MoonSwing10, slot: Glow, size: [0.50, 0.50, 1.00], at: [-1.25, 2.25, 0.00], material: glow}
  - {name: MoonSwing11, slot: Glow, size: [1.25, 0.50, 0.50], at: [0.00, 3.50, 1.00], rot: [0, 0, 22], material: glow}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
