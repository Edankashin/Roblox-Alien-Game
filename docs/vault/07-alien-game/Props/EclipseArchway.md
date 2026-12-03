---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: EclipseArchway
name: Eclipse archway
world: 7
kind: prop
status: concept
height: 10.50
blocks: 21
tris: 252
palette: ["#9C98B2", "#E8E0D0", "#5A4E78", "#F5C842", "#FFD34E"]
roles: [body, second, accent, trim, glow]
---
# Eclipse archway (World 7 The Eclipse, concept picture the Eclipse Archway of the environment kit)

Two ivory posts on grey feet carry a voxel half-ring of stone with a gold neon inner rim and a gold keystone; a small magenta gem hangs in the opening. 10.5 studs tall; the posts collide.

- **Where**: Seven: four where the ring path meets the gate road and the dais, one at the arena's north entry, two at the foot of the crystal and ruin roads.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`EclipseArchway`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: EclipseArchway0, slot: Accessory, size: [2.50, 0.75, 3.00], at: [-4.25, 0.375, 0.00], material: stone}
  - {name: EclipseArchway1, slot: Accessory, size: [2.50, 0.75, 3.00], at: [4.25, 0.375, 0.00], material: stone}
  - {name: EclipseArchway2, slot: BodyDark, size: [1.50, 4.25, 2.00], at: [-4.25, 2.875, 0.00], material: stone}
  - {name: EclipseArchway3, slot: BodyDark, size: [1.50, 4.25, 2.00], at: [4.25, 2.875, 0.00], material: stone}
  - {name: EclipseArchway4, slot: Trim, size: [2.00, 0.50, 2.50], at: [-4.25, 3.50, 0.00], material: metal}
  - {name: EclipseArchway5, slot: Trim, size: [2.00, 0.50, 2.50], at: [4.25, 3.50, 0.00], material: metal}
  - {name: EclipseArchway6, slot: Body, size: [2.00, 1.00, 2.00], at: [-4.00, 5.50, 0.00], material: stone}
  - {name: EclipseArchway7, slot: Body, size: [2.00, 1.00, 2.00], at: [4.00, 5.50, 0.00], material: stone}
  - {name: EclipseArchway8, slot: Body, size: [2.00, 1.00, 2.00], at: [-4.00, 6.50, 0.00], material: stone}
  - {name: EclipseArchway9, slot: Body, size: [2.00, 1.00, 2.00], at: [4.00, 6.50, 0.00], material: stone}
  - {name: EclipseArchway10, slot: Body, size: [2.00, 1.00, 2.00], at: [-3.00, 7.50, 0.00], material: stone}
  - {name: EclipseArchway11, slot: Body, size: [2.00, 1.00, 2.00], at: [3.00, 7.50, 0.00], material: stone}
  - {name: EclipseArchway12, slot: Body, size: [8.00, 1.00, 2.00], at: [0.00, 8.50, 0.00], material: stone}
  - {name: EclipseArchway13, slot: Body, size: [4.00, 1.00, 2.00], at: [0.00, 9.50, 0.00], material: stone}
  - {name: EclipseArchway14, slot: Glow, size: [1.00, 1.00, 1.00], at: [-2.50, 5.50, 0.00], material: glow}
  - {name: EclipseArchway15, slot: Glow, size: [1.00, 1.00, 1.00], at: [2.50, 5.50, 0.00], material: glow}
  - {name: EclipseArchway16, slot: Glow, size: [2.00, 1.00, 1.00], at: [-2.00, 6.50, 0.00], material: glow}
  - {name: EclipseArchway17, slot: Glow, size: [2.00, 1.00, 1.00], at: [2.00, 6.50, 0.00], material: glow}
  - {name: EclipseArchway18, slot: Glow, size: [4.00, 1.00, 1.00], at: [0.00, 7.50, 0.00], material: glow}
  - {name: EclipseArchway19, slot: Trim, size: [1.50, 1.00, 2.50], at: [0.00, 10.00, 0.00], material: metal}
  - {name: EclipseArchway20, slot: Glow, size: [1.00, 1.00, 0.50], at: [0.00, 6.75, 0.00], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
