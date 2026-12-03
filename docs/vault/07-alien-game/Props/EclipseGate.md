---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: EclipseGate
name: Eclipse Gate
world: 7
kind: prop
status: concept
height: 25.00
blocks: 104
tris: 1248
palette: ["#9C98B2", "#5A4E78", "#E8E0D0", "#F5C842", "#FFD34E"]
roles: [body, second, accent, trim, glow]
---
# Eclipse Gate (World 7 The Eclipse, concept picture the Eclipse Gate (centre of the board))

The centrepiece: a stepped grey plinth, two ivory pillars with gold bands, and a voxel ring of stone round a gold neon rim, a magenta glow and a black disc, with a notch broken out of the upper right and two stone fragments floating beside it. 25 studs tall at scale 1; the plinth and pillars collide, the ring does not, so the player walks up to it. One violet light (range 60).

- **Where**: One, on the top tier of the dais at (0, 87), 12 studs up.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`EclipseGate`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: EclipseGate0, slot: BodyDark, size: [22.50, 1.25, 10.00], at: [0.00, 0.625, 0.00], material: stone}
  - {name: EclipseGate1, slot: Body, size: [20.00, 1.25, 7.50], at: [0.00, 1.875, 0.00], material: stone}
  - {name: EclipseGate2, slot: Accessory, size: [2.50, 6.25, 5.00], at: [-8.75, 5.625, 0.00], material: stone}
  - {name: EclipseGate3, slot: Accessory, size: [2.50, 6.25, 5.00], at: [8.75, 5.625, 0.00], material: stone}
  - {name: EclipseGate4, slot: Trim, size: [3.00, 0.75, 5.50], at: [-8.75, 2.875, 0.00], material: metal}
  - {name: EclipseGate5, slot: Trim, size: [3.00, 0.75, 5.50], at: [8.75, 2.875, 0.00], material: metal}
  - {name: EclipseGate6, slot: Body, size: [7.50, 1.25, 2.50], at: [0.00, 3.125, 0.00], material: stone}
  - {name: EclipseGate7, slot: Body, size: [12.50, 1.25, 2.50], at: [0.00, 4.375, 0.00], material: stone}
  - {name: EclipseGate8, slot: Body, size: [3.75, 1.25, 2.50], at: [-5.625, 5.625, 0.00], material: stone}
  - {name: EclipseGate9, slot: Body, size: [3.75, 1.25, 2.50], at: [5.625, 5.625, 0.00], material: stone}
  - {name: EclipseGate10, slot: Body, size: [3.75, 1.25, 2.50], at: [-6.875, 6.875, 0.00], material: stone}
  - {name: EclipseGate11, slot: Body, size: [3.75, 1.25, 2.50], at: [6.875, 6.875, 0.00], material: stone}
  - {name: EclipseGate12, slot: Body, size: [3.75, 1.25, 2.50], at: [-8.125, 8.125, 0.00], material: stone}
  - {name: EclipseGate13, slot: Body, size: [3.75, 1.25, 2.50], at: [8.125, 8.125, 0.00], material: stone}
  - {name: EclipseGate14, slot: Body, size: [2.50, 1.25, 2.50], at: [-8.75, 9.375, 0.00], material: stone}
  - {name: EclipseGate15, slot: Body, size: [2.50, 1.25, 2.50], at: [8.75, 9.375, 0.00], material: stone}
  - {name: EclipseGate16, slot: Body, size: [2.50, 1.25, 2.50], at: [-10.00, 10.625, 0.00], material: stone}
  - {name: EclipseGate17, slot: Body, size: [2.50, 1.25, 2.50], at: [10.00, 10.625, 0.00], material: stone}
  - {name: EclipseGate18, slot: Body, size: [2.50, 1.25, 2.50], at: [-10.00, 11.875, 0.00], material: stone}
  - {name: EclipseGate19, slot: Body, size: [2.50, 1.25, 2.50], at: [10.00, 11.875, 0.00], material: stone}
  - {name: EclipseGate20, slot: Body, size: [2.50, 1.25, 2.50], at: [-10.00, 13.125, 0.00], material: stone}
  - {name: EclipseGate21, slot: Body, size: [2.50, 1.25, 2.50], at: [10.00, 13.125, 0.00], material: stone}
  - {name: EclipseGate22, slot: Body, size: [2.50, 1.25, 2.50], at: [-10.00, 14.375, 0.00], material: stone}
  - {name: EclipseGate23, slot: Body, size: [2.50, 1.25, 2.50], at: [10.00, 14.375, 0.00], material: stone}
  - {name: EclipseGate24, slot: Body, size: [2.50, 1.25, 2.50], at: [-10.00, 15.625, 0.00], material: stone}
  - {name: EclipseGate25, slot: Body, size: [2.50, 1.25, 2.50], at: [10.00, 15.625, 0.00], material: stone}
  - {name: EclipseGate26, slot: Body, size: [2.50, 1.25, 2.50], at: [-10.00, 16.875, 0.00], material: stone}
  - {name: EclipseGate27, slot: Body, size: [2.50, 1.25, 2.50], at: [10.00, 16.875, 0.00], material: stone}
  - {name: EclipseGate28, slot: Body, size: [2.50, 1.25, 2.50], at: [-8.75, 18.125, 0.00], material: stone}
  - {name: EclipseGate29, slot: Body, size: [2.50, 1.25, 2.50], at: [8.75, 18.125, 0.00], material: stone}
  - {name: EclipseGate30, slot: Body, size: [3.75, 1.25, 2.50], at: [-8.125, 19.375, 0.00], material: stone}
  - {name: EclipseGate31, slot: Body, size: [3.75, 1.25, 2.50], at: [8.125, 19.375, 0.00], material: stone}
  - {name: EclipseGate32, slot: Body, size: [3.75, 1.25, 2.50], at: [-6.875, 20.625, 0.00], material: stone}
  - {name: EclipseGate33, slot: Body, size: [2.50, 1.25, 2.50], at: [6.25, 20.625, 0.00], material: stone}
  - {name: EclipseGate34, slot: Body, size: [3.75, 1.25, 2.50], at: [-5.625, 21.875, 0.00], material: stone}
  - {name: EclipseGate35, slot: Body, size: [3.75, 1.25, 2.50], at: [5.625, 21.875, 0.00], material: stone}
  - {name: EclipseGate36, slot: Body, size: [12.50, 1.25, 2.50], at: [0.00, 23.125, 0.00], material: stone}
  - {name: EclipseGate37, slot: Body, size: [7.50, 1.25, 2.50], at: [0.00, 24.375, 0.00], material: stone}
  - {name: EclipseGate38, slot: Glow, size: [7.50, 1.25, 2.50], at: [0.00, 5.625, 0.00], material: glow}
  - {name: EclipseGate39, slot: Glow, size: [2.50, 1.25, 2.50], at: [-3.75, 6.875, 0.00], material: glow}
  - {name: EclipseGate40, slot: Glow, size: [2.50, 1.25, 2.50], at: [3.75, 6.875, 0.00], material: glow}
  - {name: EclipseGate41, slot: Glow, size: [1.25, 1.25, 2.50], at: [-5.625, 8.125, 0.00], material: glow}
  - {name: EclipseGate42, slot: Glow, size: [1.25, 1.25, 2.50], at: [5.625, 8.125, 0.00], material: glow}
  - {name: EclipseGate43, slot: Glow, size: [1.25, 1.25, 2.50], at: [-6.875, 9.375, 0.00], material: glow}
  - {name: EclipseGate44, slot: Glow, size: [1.25, 1.25, 2.50], at: [6.875, 9.375, 0.00], material: glow}
  - {name: EclipseGate45, slot: Glow, size: [2.50, 1.25, 2.50], at: [-7.50, 10.625, 0.00], material: glow}
  - {name: EclipseGate46, slot: Glow, size: [2.50, 1.25, 2.50], at: [7.50, 10.625, 0.00], material: glow}
  - {name: EclipseGate47, slot: Glow, size: [1.25, 1.25, 2.50], at: [-8.125, 11.875, 0.00], material: glow}
  - {name: EclipseGate48, slot: Glow, size: [1.25, 1.25, 2.50], at: [8.125, 11.875, 0.00], material: glow}
  - {name: EclipseGate49, slot: Glow, size: [1.25, 1.25, 2.50], at: [-8.125, 13.125, 0.00], material: glow}
  - {name: EclipseGate50, slot: Glow, size: [1.25, 1.25, 2.50], at: [8.125, 13.125, 0.00], material: glow}
  - {name: EclipseGate51, slot: Glow, size: [1.25, 1.25, 2.50], at: [-8.125, 14.375, 0.00], material: glow}
  - {name: EclipseGate52, slot: Glow, size: [1.25, 1.25, 2.50], at: [8.125, 14.375, 0.00], material: glow}
  - {name: EclipseGate53, slot: Glow, size: [1.25, 1.25, 2.50], at: [-8.125, 15.625, 0.00], material: glow}
  - {name: EclipseGate54, slot: Glow, size: [1.25, 1.25, 2.50], at: [8.125, 15.625, 0.00], material: glow}
  - {name: EclipseGate55, slot: Glow, size: [2.50, 1.25, 2.50], at: [-7.50, 16.875, 0.00], material: glow}
  - {name: EclipseGate56, slot: Glow, size: [2.50, 1.25, 2.50], at: [7.50, 16.875, 0.00], material: glow}
  - {name: EclipseGate57, slot: Glow, size: [1.25, 1.25, 2.50], at: [-6.875, 18.125, 0.00], material: glow}
  - {name: EclipseGate58, slot: Glow, size: [1.25, 1.25, 2.50], at: [6.875, 18.125, 0.00], material: glow}
  - {name: EclipseGate59, slot: Glow, size: [1.25, 1.25, 2.50], at: [-5.625, 19.375, 0.00], material: glow}
  - {name: EclipseGate60, slot: Glow, size: [1.25, 1.25, 2.50], at: [5.625, 19.375, 0.00], material: glow}
  - {name: EclipseGate61, slot: Glow, size: [2.50, 1.25, 2.50], at: [-3.75, 20.625, 0.00], material: glow}
  - {name: EclipseGate62, slot: Glow, size: [2.50, 1.25, 2.50], at: [3.75, 20.625, 0.00], material: glow}
  - {name: EclipseGate63, slot: Glow, size: [7.50, 1.25, 2.50], at: [0.00, 21.875, 0.00], material: glow}
  - {name: EclipseGate64, slot: BodyDark, size: [5.00, 1.25, 0.50], at: [0.00, 6.875, 0.00], material: crystal}
  - {name: EclipseGate65, slot: BodyDark, size: [10.00, 1.25, 0.50], at: [0.00, 8.125, 0.00], material: crystal}
  - {name: EclipseGate66, slot: BodyDark, size: [12.50, 1.25, 0.50], at: [0.00, 9.375, 0.00], material: crystal}
  - {name: EclipseGate67, slot: BodyDark, size: [12.50, 1.25, 0.50], at: [0.00, 10.625, 0.00], material: crystal}
  - {name: EclipseGate68, slot: BodyDark, size: [15.00, 1.25, 0.50], at: [0.00, 11.875, 0.00], material: crystal}
  - {name: EclipseGate69, slot: BodyDark, size: [15.00, 1.25, 0.50], at: [0.00, 13.125, 0.00], material: crystal}
  - {name: EclipseGate70, slot: BodyDark, size: [15.00, 1.25, 0.50], at: [0.00, 14.375, 0.00], material: crystal}
  - {name: EclipseGate71, slot: BodyDark, size: [15.00, 1.25, 0.50], at: [0.00, 15.625, 0.00], material: crystal}
  - {name: EclipseGate72, slot: BodyDark, size: [12.50, 1.25, 0.50], at: [0.00, 16.875, 0.00], material: crystal}
  - {name: EclipseGate73, slot: BodyDark, size: [12.50, 1.25, 0.50], at: [0.00, 18.125, 0.00], material: crystal}
  - {name: EclipseGate74, slot: BodyDark, size: [10.00, 1.25, 0.50], at: [0.00, 19.375, 0.00], material: crystal}
  - {name: EclipseGate75, slot: BodyDark, size: [5.00, 1.25, 0.50], at: [0.00, 20.625, 0.00], material: crystal}
  - {name: EclipseGate76, slot: Glow, size: [5.00, 1.25, 1.00], at: [0.00, 6.875, 0.00], material: glow}
  - {name: EclipseGate77, slot: Glow, size: [2.50, 1.25, 1.00], at: [-3.75, 8.125, 0.00], material: glow}
  - {name: EclipseGate78, slot: Glow, size: [2.50, 1.25, 1.00], at: [3.75, 8.125, 0.00], material: glow}
  - {name: EclipseGate79, slot: Glow, size: [1.25, 1.25, 1.00], at: [-5.625, 9.375, 0.00], material: glow}
  - {name: EclipseGate80, slot: Glow, size: [1.25, 1.25, 1.00], at: [5.625, 9.375, 0.00], material: glow}
  - {name: EclipseGate81, slot: Glow, size: [1.25, 1.25, 1.00], at: [-5.625, 10.625, 0.00], material: glow}
  - {name: EclipseGate82, slot: Glow, size: [1.25, 1.25, 1.00], at: [5.625, 10.625, 0.00], material: glow}
  - {name: EclipseGate83, slot: Glow, size: [1.25, 1.25, 1.00], at: [-6.875, 11.875, 0.00], material: glow}
  - {name: EclipseGate84, slot: Glow, size: [1.25, 1.25, 1.00], at: [6.875, 11.875, 0.00], material: glow}
  - {name: EclipseGate85, slot: Glow, size: [1.25, 1.25, 1.00], at: [-6.875, 13.125, 0.00], material: glow}
  - {name: EclipseGate86, slot: Glow, size: [1.25, 1.25, 1.00], at: [6.875, 13.125, 0.00], material: glow}
  - {name: EclipseGate87, slot: Glow, size: [1.25, 1.25, 1.00], at: [-6.875, 14.375, 0.00], material: glow}
  - {name: EclipseGate88, slot: Glow, size: [1.25, 1.25, 1.00], at: [6.875, 14.375, 0.00], material: glow}
  - {name: EclipseGate89, slot: Glow, size: [1.25, 1.25, 1.00], at: [-6.875, 15.625, 0.00], material: glow}
  - {name: EclipseGate90, slot: Glow, size: [1.25, 1.25, 1.00], at: [6.875, 15.625, 0.00], material: glow}
  - {name: EclipseGate91, slot: Glow, size: [1.25, 1.25, 1.00], at: [-5.625, 16.875, 0.00], material: glow}
  - {name: EclipseGate92, slot: Glow, size: [1.25, 1.25, 1.00], at: [5.625, 16.875, 0.00], material: glow}
  - {name: EclipseGate93, slot: Glow, size: [1.25, 1.25, 1.00], at: [-5.625, 18.125, 0.00], material: glow}
  - {name: EclipseGate94, slot: Glow, size: [1.25, 1.25, 1.00], at: [5.625, 18.125, 0.00], material: glow}
  - {name: EclipseGate95, slot: Glow, size: [2.50, 1.25, 1.00], at: [-3.75, 19.375, 0.00], material: glow}
  - {name: EclipseGate96, slot: Glow, size: [2.50, 1.25, 1.00], at: [3.75, 19.375, 0.00], material: glow}
  - {name: EclipseGate97, slot: Glow, size: [5.00, 1.25, 1.00], at: [0.00, 20.625, 0.00], material: glow}
  - {name: EclipseGate98, slot: Accessory, size: [7.50, 1.25, 2.50], at: [0.00, 3.125, 0.00], material: stone}
  - {name: EclipseGate99, slot: Glow, size: [2.50, 1.25, 2.50], at: [0.00, 3.125, -2.50], material: glow}
  - {name: EclipseGate100, slot: Body, size: [2.50, 2.50, 1.50], at: [12.50, 16.25, 0.00], material: stone}
  - {name: EclipseGate101, slot: Body, size: [2.50, 1.25, 1.00], at: [13.75, 19.375, 0.00], material: stone}
  - {name: EclipseGate102, slot: Body, size: [2.50, 2.50, 1.50], at: [-13.75, 13.75, 0.00], material: stone}
  - {name: EclipseGate103, slot: Glow, size: [1.25, 2.50, 1.00], at: [-13.125, 17.50, 0.00], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
