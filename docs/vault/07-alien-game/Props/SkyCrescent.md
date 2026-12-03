---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: SkyCrescent
name: Sky crescent
world: 6
kind: prop
status: concept
height: 14.00
blocks: 16
tris: 192
palette: ["#FFF1DA", "#FFE08A"]
roles: [body, glow]
---
# Sky crescent (World 6 Dreamdrift, concept picture the big crescent moon over the picture's islands)

A glowing gold crescent moon, 14 studs tall at scale 1 and hung high at scale 2.6, built of one-stud rows of Neon boxes with a cream tip. No collision and no light: it hangs in the air, placed above the map by a fixed `prop` row at a given height.

- **Where**: One, over the camp's north-west at (-24, 24), 52 studs up.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`SkyCrescent`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[SkyCrescent]], [[SkyStar]], [[RainbowArc]], [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: SkyCrescent0, slot: Glow, size: [5.25, 1.00, 1.00], at: [0.00, 0.50, 0.00], material: glow}
  - {name: SkyCrescent1, slot: Glow, size: [8.75, 1.00, 1.00], at: [0.00, 1.50, 0.00], material: glow}
  - {name: SkyCrescent2, slot: Glow, size: [5.75, 1.00, 1.00], at: [-2.50, 2.50, 0.00], material: glow}
  - {name: SkyCrescent3, slot: Glow, size: [1.00, 1.00, 1.00], at: [5.00, 2.50, 0.00], material: glow}
  - {name: SkyCrescent4, slot: Glow, size: [4.75, 1.00, 1.00], at: [-3.75, 3.50, 0.00], material: glow}
  - {name: SkyCrescent5, slot: Glow, size: [4.25, 1.00, 1.00], at: [-4.25, 4.50, 0.00], material: glow}
  - {name: SkyCrescent6, slot: Glow, size: [4.00, 1.00, 1.00], at: [-4.75, 5.50, 0.00], material: glow}
  - {name: SkyCrescent7, slot: Glow, size: [4.00, 1.00, 1.00], at: [-5.00, 6.50, 0.00], material: glow}
  - {name: SkyCrescent8, slot: Glow, size: [3.75, 1.00, 1.00], at: [-5.00, 7.50, 0.00], material: glow}
  - {name: SkyCrescent9, slot: Glow, size: [3.75, 1.00, 1.00], at: [-5.00, 8.50, 0.00], material: glow}
  - {name: SkyCrescent10, slot: Glow, size: [3.75, 1.00, 1.00], at: [-4.75, 9.50, 0.00], material: glow}
  - {name: SkyCrescent11, slot: Glow, size: [3.50, 1.00, 1.00], at: [-4.25, 10.50, 0.00], material: glow}
  - {name: SkyCrescent12, slot: Glow, size: [3.75, 1.00, 1.00], at: [-3.50, 11.50, 0.00], material: glow}
  - {name: SkyCrescent13, slot: Glow, size: [3.75, 1.00, 1.00], at: [-2.50, 12.50, 0.00], material: glow}
  - {name: SkyCrescent14, slot: Glow, size: [5.25, 1.00, 1.00], at: [0.00, 13.50, 0.00], material: glow}
  - {name: SkyCrescent15, slot: Body, size: [1.00, 1.00, 0.50], at: [-1.00, 13.00, 0.00], material: crystal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
