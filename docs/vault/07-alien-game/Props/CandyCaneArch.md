---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: CandyCaneArch
name: Candy cane arch
world: 6
kind: prop
status: concept
height: 13.00
blocks: 18
tris: 216
palette: ["#FFFFFF", "#F06BA8", "#FFE08A"]
roles: [body, second, glow]
---
# Candy cane arch (World 6 Dreamdrift, concept picture 'Crescent Arches' and the candy cliffs' striped gateways)

Two pink and white striped canes, 9 studs tall and 10 apart, joined by a stepped hook that rises to a glowing gold pearl at about 13 studs. The canes collide, the span between them is open to walk through.

- **Where**: Five on the roads: the cliff road (two), the hollow road, the Moon Isle bridge and the Sky Garden bridge, each turned across its road.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`CandyCaneArch`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: CandyCaneArch0, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-5.00, 0.75, 0.00], material: crystal}
  - {name: CandyCaneArch1, slot: Body, size: [1.50, 1.50, 1.50], at: [-5.00, 2.25, 0.00], material: crystal}
  - {name: CandyCaneArch2, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-5.00, 3.75, 0.00], material: crystal}
  - {name: CandyCaneArch3, slot: Body, size: [1.50, 1.50, 1.50], at: [-5.00, 5.25, 0.00], material: crystal}
  - {name: CandyCaneArch4, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-5.00, 6.75, 0.00], material: crystal}
  - {name: CandyCaneArch5, slot: Body, size: [1.50, 1.50, 1.50], at: [-5.00, 8.25, 0.00], material: crystal}
  - {name: CandyCaneArch6, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [5.00, 0.75, 0.00], material: crystal}
  - {name: CandyCaneArch7, slot: Body, size: [1.50, 1.50, 1.50], at: [5.00, 2.25, 0.00], material: crystal}
  - {name: CandyCaneArch8, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [5.00, 3.75, 0.00], material: crystal}
  - {name: CandyCaneArch9, slot: Body, size: [1.50, 1.50, 1.50], at: [5.00, 5.25, 0.00], material: crystal}
  - {name: CandyCaneArch10, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [5.00, 6.75, 0.00], material: crystal}
  - {name: CandyCaneArch11, slot: Body, size: [1.50, 1.50, 1.50], at: [5.00, 8.25, 0.00], material: crystal}
  - {name: CandyCaneArch12, slot: Body, size: [1.50, 1.50, 1.50], at: [-4.00, 10.50, 0.00], material: crystal}
  - {name: CandyCaneArch13, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-2.50, 11.00, 0.00], material: crystal}
  - {name: CandyCaneArch14, slot: Body, size: [3.00, 1.50, 1.50], at: [0.00, 11.25, 0.00], material: crystal}
  - {name: CandyCaneArch15, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [2.50, 11.00, 0.00], material: crystal}
  - {name: CandyCaneArch16, slot: Body, size: [1.50, 1.50, 1.50], at: [4.00, 10.50, 0.00], material: crystal}
  - {name: CandyCaneArch17, slot: Glow, size: [1.00, 1.00, 1.00], at: [0.00, 12.50, 0.00], material: glow}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
