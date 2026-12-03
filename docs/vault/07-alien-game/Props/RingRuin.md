---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: RingRuin
name: Ring ruin
world: 7
kind: prop
status: concept
height: 14.50
blocks: 21
tris: 252
palette: ["#9C98B2", "#5A4E78", "#E8E0D0", "#F5C842", "#FFD34E"]
roles: [body, second, accent, trim, glow]
---
# Ring ruin (World 7 The Eclipse, concept picture the broken ring ruins of the board)

A standing half of a stone ring (a voxel arc with a gold neon inner edge and a gold cap) on a dark plinth, with fallen blocks and a magenta glow beside it. 14.5 studs tall; the plinth, the post and the blocks collide.

- **Where**: Five round the arena, two on the Ruin Hill, six scattered, one on an isle.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`RingRuin`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: RingRuin0, slot: BodyDark, size: [11.00, 0.75, 4.00], at: [0.00, 0.375, 0.00], material: stone}
  - {name: RingRuin1, slot: Body, size: [2.00, 1.00, 2.00], at: [-6.00, 6.00, 0.00], material: stone}
  - {name: RingRuin2, slot: Body, size: [2.00, 1.00, 2.00], at: [-6.00, 7.00, 0.00], material: stone}
  - {name: RingRuin3, slot: Body, size: [2.00, 1.00, 2.00], at: [-6.00, 8.00, 0.00], material: stone}
  - {name: RingRuin4, slot: Body, size: [2.00, 1.00, 2.00], at: [-6.00, 9.00, 0.00], material: stone}
  - {name: RingRuin5, slot: Body, size: [3.00, 1.00, 2.00], at: [-5.50, 10.00, 0.00], material: stone}
  - {name: RingRuin6, slot: Body, size: [2.00, 1.00, 2.00], at: [-5.00, 11.00, 0.00], material: stone}
  - {name: RingRuin7, slot: Body, size: [3.00, 1.00, 2.00], at: [-3.50, 12.00, 0.00], material: stone}
  - {name: RingRuin8, slot: Body, size: [4.00, 1.00, 2.00], at: [-2.00, 13.00, 0.00], material: stone}
  - {name: RingRuin9, slot: Body, size: [3.00, 1.00, 2.00], at: [-1.50, 14.00, 0.00], material: stone}
  - {name: RingRuin10, slot: Body, size: [2.00, 5.75, 2.00], at: [-6.00, 3.625, 0.00], material: stone}
  - {name: RingRuin11, slot: Trim, size: [2.50, 0.50, 2.50], at: [-6.00, 5.50, 0.00], material: metal}
  - {name: RingRuin12, slot: Glow, size: [2.00, 1.00, 1.00], at: [-4.00, 8.00, 0.00], material: glow}
  - {name: RingRuin13, slot: Glow, size: [2.00, 1.00, 1.00], at: [-4.00, 9.00, 0.00], material: glow}
  - {name: RingRuin14, slot: Glow, size: [2.00, 1.00, 1.00], at: [-3.00, 10.00, 0.00], material: glow}
  - {name: RingRuin15, slot: Glow, size: [3.00, 1.00, 1.00], at: [-2.50, 11.00, 0.00], material: glow}
  - {name: RingRuin16, slot: Glow, size: [1.00, 1.00, 1.00], at: [-1.50, 12.00, 0.00], material: glow}
  - {name: RingRuin17, slot: Body, size: [1.50, 1.00, 1.50], at: [1.75, 1.25, -0.25], material: stone}
  - {name: RingRuin18, slot: Accessory, size: [1.50, 0.75, 1.50], at: [3.75, 1.125, -0.75], material: stone}
  - {name: RingRuin19, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [2.75, 2.00, -0.25], material: stone}
  - {name: RingRuin20, slot: Glow, size: [1.00, 0.50, 0.75], at: [0.00, 1.00, 1.125], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
