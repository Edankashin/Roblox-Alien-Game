---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: LavaPool
name: Lava pool
world: 4
kind: prop
status: concept
height: 1.00
blocks: 40
tris: 480
palette: ["#4A4250", "#28222E", "#FF7A1A"]
roles: [body, second, glow]
---
# Lava pool (World 4 Emberfall, concept picture the Lava Pool)

A round pool of orange neon voxels with a brighter yellow core, ringed by two steps of basalt. 1 stud tall; no collision. One orange light (range 24).

- **Where**: About twelve on the crust ground, two in the ash forest clearing.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`LavaPool`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: LavaPool0, slot: Body, size: [6.00, 0.50, 1.00], at: [0.00, 0.25, -3.50], material: stone}
  - {name: LavaPool1, slot: Body, size: [2.00, 0.50, 1.00], at: [-3.00, 0.25, -2.50], material: stone}
  - {name: LavaPool2, slot: Body, size: [2.00, 0.50, 1.00], at: [3.00, 0.25, -2.50], material: stone}
  - {name: LavaPool3, slot: Body, size: [1.00, 0.50, 1.00], at: [-3.50, 0.25, -1.50], material: stone}
  - {name: LavaPool4, slot: Body, size: [1.00, 0.50, 1.00], at: [3.50, 0.25, -1.50], material: stone}
  - {name: LavaPool5, slot: Body, size: [1.00, 0.50, 1.00], at: [-3.50, 0.25, -0.50], material: stone}
  - {name: LavaPool6, slot: Body, size: [1.00, 0.50, 1.00], at: [3.50, 0.25, -0.50], material: stone}
  - {name: LavaPool7, slot: Body, size: [1.00, 0.50, 1.00], at: [-3.50, 0.25, 0.50], material: stone}
  - {name: LavaPool8, slot: Body, size: [1.00, 0.50, 1.00], at: [3.50, 0.25, 0.50], material: stone}
  - {name: LavaPool9, slot: Body, size: [1.00, 0.50, 1.00], at: [-3.50, 0.25, 1.50], material: stone}
  - {name: LavaPool10, slot: Body, size: [1.00, 0.50, 1.00], at: [3.50, 0.25, 1.50], material: stone}
  - {name: LavaPool11, slot: Body, size: [2.00, 0.50, 1.00], at: [-3.00, 0.25, 2.50], material: stone}
  - {name: LavaPool12, slot: Body, size: [2.00, 0.50, 1.00], at: [3.00, 0.25, 2.50], material: stone}
  - {name: LavaPool13, slot: Body, size: [6.00, 0.50, 1.00], at: [0.00, 0.25, 3.50], material: stone}
  - {name: LavaPool14, slot: BodyDark, size: [4.00, 0.50, 1.00], at: [0.00, 0.75, -4.50], material: stone}
  - {name: LavaPool15, slot: BodyDark, size: [2.00, 0.50, 1.00], at: [-3.00, 0.75, -3.50], material: stone}
  - {name: LavaPool16, slot: BodyDark, size: [2.00, 0.50, 1.00], at: [3.00, 0.75, -3.50], material: stone}
  - {name: LavaPool17, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [-3.50, 0.75, -2.50], material: stone}
  - {name: LavaPool18, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [3.50, 0.75, -2.50], material: stone}
  - {name: LavaPool19, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [-4.50, 0.75, -1.50], material: stone}
  - {name: LavaPool20, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [4.50, 0.75, -1.50], material: stone}
  - {name: LavaPool21, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [-4.50, 0.75, -0.50], material: stone}
  - {name: LavaPool22, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [4.50, 0.75, -0.50], material: stone}
  - {name: LavaPool23, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [-4.50, 0.75, 0.50], material: stone}
  - {name: LavaPool24, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [4.50, 0.75, 0.50], material: stone}
  - {name: LavaPool25, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [-4.50, 0.75, 1.50], material: stone}
  - {name: LavaPool26, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [4.50, 0.75, 1.50], material: stone}
  - {name: LavaPool27, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [-3.50, 0.75, 2.50], material: stone}
  - {name: LavaPool28, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [3.50, 0.75, 2.50], material: stone}
  - {name: LavaPool29, slot: BodyDark, size: [2.00, 0.50, 1.00], at: [-3.00, 0.75, 3.50], material: stone}
  - {name: LavaPool30, slot: BodyDark, size: [2.00, 0.50, 1.00], at: [3.00, 0.75, 3.50], material: stone}
  - {name: LavaPool31, slot: BodyDark, size: [4.00, 0.50, 1.00], at: [0.00, 0.75, 4.50], material: stone}
  - {name: LavaPool32, slot: Glow, size: [4.00, 0.50, 1.00], at: [0.00, 0.25, -2.50], material: glow}
  - {name: LavaPool33, slot: Glow, size: [6.00, 0.50, 1.00], at: [0.00, 0.25, -1.50], material: glow}
  - {name: LavaPool34, slot: Glow, size: [6.00, 0.50, 1.00], at: [0.00, 0.25, -0.50], material: glow}
  - {name: LavaPool35, slot: Glow, size: [6.00, 0.50, 1.00], at: [0.00, 0.25, 0.50], material: glow}
  - {name: LavaPool36, slot: Glow, size: [6.00, 0.50, 1.00], at: [0.00, 0.25, 1.50], material: glow}
  - {name: LavaPool37, slot: Glow, size: [4.00, 0.50, 1.00], at: [0.00, 0.25, 2.50], material: glow}
  - {name: LavaPool38, slot: Glow, size: [2.00, 0.25, 2.00], at: [0.00, 0.625, 0.00], material: glow}
  - {name: LavaPool39, slot: Glow, size: [0.50, 0.25, 0.50], at: [0.00, 0.875, 0.00], material: glow}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
