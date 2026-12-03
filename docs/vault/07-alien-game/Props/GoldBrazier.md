---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: GoldBrazier
name: Gold brazier
world: 7
kind: prop
status: concept
height: 6.50
blocks: 6
tris: 72
palette: ["#9C98B2", "#5A4E78", "#F5C842", "#FFD34E"]
roles: [body, second, trim, glow]
---
# Gold brazier (World 7 The Eclipse, concept picture the glowing gold lamps along the picture's paths)

A grey post on a dark foot with a gold bowl and a neon gold flame with a pale core. 6.5 studs tall; the post collides. One warm light (range 22).

- **Where**: Along the ring path and the two side roads, two flanking the gate.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`GoldBrazier`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: GoldBrazier0, slot: BodyDark, size: [1.50, 0.50, 1.50], at: [0.00, 0.25, 0.00], material: stone}
  - {name: GoldBrazier1, slot: Body, size: [1.00, 3.00, 1.00], at: [0.00, 2.00, 0.00], material: stone}
  - {name: GoldBrazier2, slot: Trim, size: [2.00, 0.75, 2.00], at: [0.00, 3.875, 0.00], material: metal}
  - {name: GoldBrazier3, slot: Trim, size: [1.50, 0.50, 1.50], at: [0.00, 4.50, 0.00], material: metal}
  - {name: GoldBrazier4, slot: Glow, size: [1.00, 1.00, 1.00], at: [0.00, 5.25, 0.00], material: glow}
  - {name: GoldBrazier5, slot: Glow, size: [0.50, 0.75, 0.50], at: [0.00, 6.125, 0.00], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
