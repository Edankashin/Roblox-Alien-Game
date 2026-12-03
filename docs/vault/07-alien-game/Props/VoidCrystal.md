---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: VoidCrystal
name: Void crystal
world: 7
kind: prop
status: concept
height: 7.25
blocks: 10
tris: 120
palette: ["#2E2448", "#3A2A66", "#B060F0"]
roles: [body, second, glow]
---
# Void crystal (World 7 The Eclipse, concept picture the violet crystals of the board)

A cluster of four tilted neon crystals (violet, magenta, lilac) with lighter tips on a dark stone base. 7.25 studs tall; only the base collides.

- **Where**: Scattered (about 30), thick on the Crystal Fields, one on most isles.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`VoidCrystal`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: VoidCrystal0, slot: Body, size: [4.50, 0.75, 4.00], at: [0.00, 0.375, 0.00], material: stone}
  - {name: VoidCrystal1, slot: BodyDark, size: [3.00, 0.50, 2.50], at: [0.00, 1.00, 0.00], material: stone}
  - {name: VoidCrystal2, slot: Glow, size: [1.25, 3.50, 1.25], at: [0.00, 3.00, 0.00], material: glow}
  - {name: VoidCrystal3, slot: Glow, size: [0.50, 2.50, 0.50], at: [0.00, 6.00, 0.00], material: glow}
  - {name: VoidCrystal4, slot: Glow, size: [1.00, 2.50, 1.00], at: [-1.25, 2.50, 0.25], rot: [0, 0, -14], material: glow}
  - {name: VoidCrystal5, slot: Glow, size: [0.50, 1.75, 0.50], at: [-1.25, 4.625, 0.25], rot: [0, 0, -14], material: glow}
  - {name: VoidCrystal6, slot: Glow, size: [1.00, 2.00, 1.00], at: [1.25, 2.25, -0.25], rot: [0, 0, 16], material: glow}
  - {name: VoidCrystal7, slot: Glow, size: [0.50, 1.50, 0.50], at: [1.25, 4.00, -0.25], rot: [0, 0, 16], material: glow}
  - {name: VoidCrystal8, slot: Glow, size: [0.75, 1.75, 0.75], at: [0.25, 2.125, 1.00], rot: [0, 0, 12], material: glow}
  - {name: VoidCrystal9, slot: Glow, size: [0.50, 1.00, 0.50], at: [0.25, 3.50, 1.00], rot: [0, 0, 12], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
