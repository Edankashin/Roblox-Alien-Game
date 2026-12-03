---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: RibbonPost
name: Ribbon post
world: 6
kind: prop
status: concept
height: 5.00
blocks: 8
tris: 96
palette: ["#F58CB8", "#FF6FA3"]
roles: [body, second]
---
# Ribbon post (World 6 Dreamdrift, concept picture 'Toy Bridges' (the bridge posts of the environment kit))

A lavender post with a gold ball, tied with a pink bow and two ribbon tails. No light, no collision.

- **Where**: In pairs along the land strips that bridge the mist moats: the Moon Isle, Sky Garden and Star Isle bridges and the Cloud Sea causeway.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`RibbonPost`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: RibbonPost0, slot: Body, size: [1.00, 0.50, 1.00], at: [0.00, 0.25, 0.00], material: crystal}
  - {name: RibbonPost1, slot: Body, size: [0.50, 3.50, 0.50], at: [0.00, 2.25, 0.00], material: crystal}
  - {name: RibbonPost2, slot: BodyDark, size: [1.00, 1.00, 1.00], at: [0.00, 4.50, 0.00], material: metal}
  - {name: RibbonPost3, slot: Body, size: [1.50, 0.75, 0.50], at: [-1.00, 3.50, 0.00], rot: [0, 0, 20], material: crystal}
  - {name: RibbonPost4, slot: Body, size: [1.50, 0.75, 0.50], at: [1.00, 3.50, 0.00], rot: [0, 0, -20], material: crystal}
  - {name: RibbonPost5, slot: BodyDark, size: [0.50, 0.50, 0.50], at: [0.00, 3.50, 0.00], material: crystal}
  - {name: RibbonPost6, slot: Body, size: [0.25, 1.50, 0.25], at: [-0.50, 2.25, 0.00], material: crystal}
  - {name: RibbonPost7, slot: Body, size: [0.25, 1.25, 0.25], at: [0.50, 2.25, 0.00], material: crystal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
