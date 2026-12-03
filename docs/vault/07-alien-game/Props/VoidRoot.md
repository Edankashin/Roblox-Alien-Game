---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: VoidRoot
name: Void root
world: 7
kind: prop
status: concept
height: 7.25
blocks: 12
tris: 144
palette: ["#241A3C", "#2E2448", "#C8A8FF"]
roles: [body, second, glow]
---
# Void root (World 7 The Eclipse, concept picture the void roots of the Eclipse kit (the picture's trees, which START_HERE.md replaces with roots: no conventional foliage))

A twisted dark trunk on a stone foot with two root arms and two branch arms tilted 18 to 24 degrees, glowing violet and magenta veins and lilac tips. 7.25 studs tall; the foot and trunk collide.

- **Where**: Scattered over the ground (about 30), two on the isles.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`VoidRoot`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: VoidRoot0, slot: Body, size: [2.50, 1.25, 2.50], at: [0.00, 0.625, 0.00], material: stone}
  - {name: VoidRoot1, slot: BodyDark, size: [1.50, 3.00, 1.50], at: [0.00, 2.75, 0.00], material: stone}
  - {name: VoidRoot2, slot: Body, size: [1.00, 2.00, 1.00], at: [0.00, 5.25, 0.00], material: stone}
  - {name: VoidRoot3, slot: Body, size: [3.00, 0.75, 1.00], at: [2.00, 0.875, 0.00], rot: [0, 0, 18], material: stone}
  - {name: VoidRoot4, slot: Body, size: [3.00, 0.75, 1.00], at: [-2.00, 0.875, 0.00], rot: [0, 0, -20], material: stone}
  - {name: VoidRoot5, slot: BodyDark, size: [2.50, 0.75, 0.50], at: [1.50, 5.125, 0.00], rot: [0, 0, 24], material: stone}
  - {name: VoidRoot6, slot: BodyDark, size: [2.50, 0.75, 0.50], at: [-1.50, 4.875, 0.00], rot: [0, 0, -22], material: stone}
  - {name: VoidRoot7, slot: Glow, size: [0.25, 2.00, 0.125], at: [0.00, 2.50, -0.8125], material: glow}
  - {name: VoidRoot8, slot: Glow, size: [0.25, 1.25, 0.125], at: [0.00, 5.125, -0.5625], material: glow}
  - {name: VoidRoot9, slot: Glow, size: [0.75, 0.75, 0.50], at: [2.875, 5.875, 0.00], material: glow}
  - {name: VoidRoot10, slot: Glow, size: [0.75, 0.75, 0.50], at: [-2.875, 5.625, 0.00], material: glow}
  - {name: VoidRoot11, slot: Glow, size: [0.50, 1.00, 0.50], at: [0.00, 6.75, 0.00], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
