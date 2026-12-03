---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: LollipopTree
name: Lollipop tree
world: 6
kind: prop
status: concept
height: 9.10
blocks: 24
tris: 288
palette: ["#F77DB4", "#FFF0F8", "#FFB8D8"]
roles: [body, second, accent]
---
# Lollipop tree (World 6 Dreamdrift, concept picture 'Candy Cliffs' tree (the lollipop trees on the cliff tops))

A white striped stick with a flat candy disc on top (two squares, one turned 45 degrees, in a swirl of three colours and a bright centre). Two colourways, one recipe each: pink and white (`LollipopTree`) and butter and mint (`LollipopTreeB`). No light, no collision; it stands in place of the blossom trees the pack reserves for Starhaven.

- **Where**: Candy Cliffs tiers (26), the south-west candy stack (14), the three islands (22) and loosely over the cloud ground (22), scale 0.9 to 1.5.
- **Budget**: the game's block recipes in `tools/blocky/worlds/kit.json` (`LollipopTree`, `LollipopTreeB`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stand in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipes rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: LollipopTree0, slot: BodyDark, size: [0.50, 2.50, 0.50], at: [0.00, 1.25, 0.00], material: crystal}
  - {name: LollipopTree1, slot: Body, size: [0.50, 0.75, 0.50], at: [0.00, 0.75, 0.00], material: crystal}
  - {name: LollipopTree2, slot: Body, size: [0.50, 0.75, 0.50], at: [0.00, 2.00, 0.00], material: crystal}
  - {name: LollipopTree3, slot: BodyDark, size: [0.50, 2.50, 0.50], at: [0.00, 3.75, 0.00], material: crystal}
  - {name: LollipopTree4, slot: Body, size: [0.50, 0.75, 0.50], at: [0.00, 3.00, 0.00], material: crystal}
  - {name: LollipopTree5, slot: Body, size: [0.50, 0.75, 0.50], at: [0.00, 4.25, 0.00], material: crystal}
  - {name: LollipopTree6, slot: Body, size: [4.00, 4.00, 1.50], at: [0.00, 6.50, 0.00], material: crystal}
  - {name: LollipopTree7, slot: Body, size: [4.00, 4.00, 1.50], at: [0.00, 6.50, 0.00], rot: [0, 0, 22], material: crystal}
  - {name: LollipopTree8, slot: BodyDark, size: [3.00, 3.00, 1.50], at: [0.00, 6.50, 0.00], material: crystal}
  - {name: LollipopTree9, slot: BodyDark, size: [3.00, 3.00, 1.50], at: [0.00, 6.50, 0.00], rot: [0, 0, 22], material: crystal}
  - {name: LollipopTree10, slot: Accessory, size: [2.00, 2.00, 1.75], at: [0.00, 6.50, 0.00], material: crystal}
  - {name: LollipopTree11, slot: Body, size: [1.00, 1.00, 2.00], at: [0.00, 6.50, 0.00], material: crystal}
  - {name: LollipopTreeB0, slot: Accessory, size: [0.50, 2.50, 0.50], at: [0.00, 1.25, 0.00], material: crystal}
  - {name: LollipopTreeB1, slot: BodyDark, size: [0.50, 0.75, 0.50], at: [0.00, 0.75, 0.00], material: crystal}
  - {name: LollipopTreeB2, slot: BodyDark, size: [0.50, 0.75, 0.50], at: [0.00, 2.00, 0.00], material: crystal}
  - {name: LollipopTreeB3, slot: Accessory, size: [0.50, 2.50, 0.50], at: [0.00, 3.75, 0.00], material: crystal}
  - {name: LollipopTreeB4, slot: BodyDark, size: [0.50, 0.75, 0.50], at: [0.00, 3.00, 0.00], material: crystal}
  - {name: LollipopTreeB5, slot: BodyDark, size: [0.50, 0.75, 0.50], at: [0.00, 4.25, 0.00], material: crystal}
  - {name: LollipopTreeB6, slot: Body, size: [4.00, 4.00, 1.50], at: [0.00, 6.50, 0.00], material: metal}
  - {name: LollipopTreeB7, slot: Body, size: [4.00, 4.00, 1.50], at: [0.00, 6.50, 0.00], rot: [0, 0, 22], material: metal}
  - {name: LollipopTreeB8, slot: Accessory, size: [3.00, 3.00, 1.50], at: [0.00, 6.50, 0.00], material: crystal}
  - {name: LollipopTreeB9, slot: Accessory, size: [3.00, 3.00, 1.50], at: [0.00, 6.50, 0.00], rot: [0, 0, 22], material: crystal}
  - {name: LollipopTreeB10, slot: Accessory, size: [2.00, 2.00, 1.75], at: [0.00, 6.50, 0.00], material: crystal}
  - {name: LollipopTreeB11, slot: Body, size: [1.00, 1.00, 2.00], at: [0.00, 6.50, 0.00], material: metal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
