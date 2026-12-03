---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: SkyStar
name: Sky star
world: 6
kind: prop
status: concept
height: 4.50
blocks: 6
tris: 72
palette: ["#FFE9B8", "#FFF2A8"]
roles: [body, glow]
---
# Sky star (World 6 Dreamdrift, concept picture the stars hung over the picture's islands)

A five-armed glowing star: a Neon cross and two turned bars (22 and -24 degrees) round a white Neon core, with a thin cream plate behind. 4.5 studs at scale 1. No collision and no light.

- **Where**: Nine, hung 30 to 48 studs up over the map at scale 1.8 to 2.6.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`SkyStar`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[SkyCrescent]], [[SkyStar]], [[RainbowArc]], [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: SkyStar0, slot: Glow, size: [0.75, 4.50, 0.75], at: [0.00, 2.25, 0.00], material: glow}
  - {name: SkyStar1, slot: Glow, size: [4.50, 0.75, 0.75], at: [0.00, 2.25, 0.00], material: glow}
  - {name: SkyStar2, slot: Glow, size: [3.50, 0.75, 0.75], at: [0.00, 2.25, 0.00], rot: [0, 0, 22], material: glow}
  - {name: SkyStar3, slot: Glow, size: [3.50, 0.75, 0.75], at: [0.00, 2.25, 0.00], rot: [0, 0, -24], material: glow}
  - {name: SkyStar4, slot: Glow, size: [1.25, 1.25, 1.00], at: [0.00, 2.25, 0.00], material: glow}
  - {name: SkyStar5, slot: Body, size: [1.50, 1.50, 0.25], at: [0.00, 2.25, -0.50], material: crystal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
