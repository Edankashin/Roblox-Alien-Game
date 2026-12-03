---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: CrystalPedestal
name: Crystal pedestal
world: 7
kind: prop
status: concept
height: 5.50
blocks: 9
tris: 108
palette: ["#5A4E78", "#9C98B2", "#E8E0D0", "#F5C842", "#B060F0"]
roles: [body, second, accent, trim, glow]
---
# Crystal pedestal (World 7 The Eclipse, concept picture the Crystal Pedestal of the environment kit)

A three-step stone plinth with a gold band under a cluster of violet and magenta glowing crystals, two of them tipped. 5.5 studs tall; the steps collide. One small violet light (range 18).

- **Where**: Four on the gate dais, four round the arena, two on the crystal hill, scattered on the isles.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`CrystalPedestal`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: CrystalPedestal0, slot: Body, size: [5.00, 0.75, 5.00], at: [0.00, 0.375, 0.00], material: stone}
  - {name: CrystalPedestal1, slot: BodyDark, size: [4.00, 0.75, 4.00], at: [0.00, 1.125, 0.00], material: stone}
  - {name: CrystalPedestal2, slot: Accessory, size: [3.00, 0.75, 3.00], at: [0.00, 1.875, 0.00], material: stone}
  - {name: CrystalPedestal3, slot: Trim, size: [4.50, 0.25, 4.50], at: [0.00, 0.875, 0.00], material: metal}
  - {name: CrystalPedestal4, slot: Glow, size: [1.00, 2.50, 1.00], at: [0.00, 3.50, 0.00], material: glow}
  - {name: CrystalPedestal5, slot: Glow, size: [0.50, 0.75, 0.50], at: [0.00, 5.125, 0.00], material: glow}
  - {name: CrystalPedestal6, slot: Glow, size: [0.75, 1.50, 0.75], at: [0.875, 3.00, 0.125], rot: [0, 0, 18], material: glow}
  - {name: CrystalPedestal7, slot: Glow, size: [0.75, 1.25, 0.75], at: [-1.125, 2.875, 0.125], rot: [0, 0, -15], material: glow}
  - {name: CrystalPedestal8, slot: Glow, size: [0.75, 1.00, 0.75], at: [0.125, 2.75, 0.875], rot: [0, 0, 12], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
