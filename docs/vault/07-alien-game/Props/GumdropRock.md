---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: GumdropRock
name: Gumdrop rock
world: 6
kind: prop
status: concept
height: 4.62
blocks: 18
tris: 216
palette: ["#E8609C", "#FFB3D4", "#FFE0EE"]
roles: [body, second, accent]
---
# Gumdrop rock (World 6 Dreamdrift, concept picture the gumdrops and candy boulders of 'Candy Cliffs')

A stack of three tapering sugar blocks with a bright cap and two white sugar flecks, about 5 studs tall, in three colours, one recipe each: pink (`GumdropRock`), mint (`GumdropRockMint`) and lilac (`GumdropRockLilac`). The lower two blocks collide.

- **Where**: 14 of each colour over the candy tiers, the islands and the cloud ground, scale 0.8 to 1.5.
- **Budget**: the game's block recipes in `tools/blocky/worlds/kit.json` (`GumdropRock`, `GumdropRockMint`, `GumdropRockLilac`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stand in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipes rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: GumdropRock0, slot: Body, size: [3.50, 1.50, 3.50], at: [0.00, 0.75, 0.00], material: crystal}
  - {name: GumdropRock1, slot: Body, size: [3.00, 1.50, 2.75], at: [0.00, 2.00, 0.00], material: crystal}
  - {name: GumdropRock2, slot: BodyDark, size: [2.00, 1.25, 2.00], at: [0.00, 3.50, 0.00], material: crystal}
  - {name: GumdropRock3, slot: Accessory, size: [1.00, 0.75, 1.00], at: [0.00, 4.25, 0.00], material: crystal}
  - {name: GumdropRock4, slot: Accessory, size: [0.50, 0.50, 0.50], at: [1.25, 3.00, 1.00], material: crystal}
  - {name: GumdropRock5, slot: Accessory, size: [0.50, 0.50, 0.50], at: [-1.00, 1.50, 1.50], material: crystal}
  - {name: GumdropRockMint0, slot: Body, size: [3.50, 1.50, 3.50], at: [0.00, 0.75, 0.00], material: crystal}
  - {name: GumdropRockMint1, slot: Body, size: [3.00, 1.50, 2.75], at: [0.00, 2.00, 0.00], material: crystal}
  - {name: GumdropRockMint2, slot: BodyDark, size: [2.00, 1.25, 2.00], at: [0.00, 3.50, 0.00], material: crystal}
  - {name: GumdropRockMint3, slot: Accessory, size: [1.00, 0.75, 1.00], at: [0.00, 4.25, 0.00], material: crystal}
  - {name: GumdropRockMint4, slot: Accessory, size: [0.50, 0.50, 0.50], at: [1.25, 3.00, 1.00], material: crystal}
  - {name: GumdropRockMint5, slot: Accessory, size: [0.50, 0.50, 0.50], at: [-1.00, 1.50, 1.50], material: crystal}
  - {name: GumdropRockLilac0, slot: Body, size: [3.50, 1.50, 3.50], at: [0.00, 0.75, 0.00], material: crystal}
  - {name: GumdropRockLilac1, slot: Accessory, size: [3.00, 1.50, 2.75], at: [0.00, 2.00, 0.00], material: crystal}
  - {name: GumdropRockLilac2, slot: BodyDark, size: [2.00, 1.25, 2.00], at: [0.00, 3.50, 0.00], material: crystal}
  - {name: GumdropRockLilac3, slot: BodyDark, size: [1.00, 0.75, 1.00], at: [0.00, 4.25, 0.00], material: crystal}
  - {name: GumdropRockLilac4, slot: BodyDark, size: [0.50, 0.50, 0.50], at: [1.25, 3.00, 1.00], material: crystal}
  - {name: GumdropRockLilac5, slot: BodyDark, size: [0.50, 0.50, 0.50], at: [-1.00, 1.50, 1.50], material: crystal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
