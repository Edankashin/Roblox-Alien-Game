---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: AshTree
name: Ash tree
world: 4
kind: prop
status: concept
height: 9.00
blocks: 13
tris: 156
palette: ["#1C1620", "#241E2A", "#A8A0A8", "#FF5A1A"]
roles: [body, second, accent, glow]
---
# Ash tree (World 4 Emberfall, concept picture the Ash Tree (bare and black, as the Emberfall art direction says: skeletal ash growth, no canopy))

A black trunk in three steps with bare angular branches tilted 16 to 22 degrees; ember-orange neon buds glow at the branch tips. 9 studs tall; the trunk collides.

- **Where**: About 70 in the Ash Forest and scattered over the basalt.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`AshTree`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: AshTree0, slot: Body, size: [1.50, 2.50, 1.50], at: [0.00, 1.25, 0.00], material: stone}
  - {name: AshTree1, slot: Body, size: [1.00, 3.00, 1.00], at: [0.00, 4.00, 0.00], material: stone}
  - {name: AshTree2, slot: BodyDark, size: [0.75, 2.50, 0.75], at: [0.00, 6.75, 0.00], material: stone}
  - {name: AshTree3, slot: Body, size: [2.75, 0.75, 0.50], at: [1.625, 3.375, 0.00], rot: [0, 0, 20], material: stone}
  - {name: AshTree4, slot: Body, size: [2.75, 0.75, 0.50], at: [-1.625, 4.625, 0.00], rot: [0, 0, -22], material: stone}
  - {name: AshTree5, slot: BodyDark, size: [0.50, 0.75, 2.75], at: [0.00, 4.875, 1.625], rot: [0, 0, 18], material: stone}
  - {name: AshTree6, slot: BodyDark, size: [0.50, 0.75, 2.75], at: [0.00, 6.625, -1.625], rot: [0, 0, -16], material: stone}
  - {name: AshTree7, slot: Glow, size: [1.00, 1.00, 0.50], at: [3.00, 5.00, 0.00], material: glow}
  - {name: AshTree8, slot: Glow, size: [1.00, 1.00, 0.50], at: [-3.00, 6.00, 0.00], material: glow}
  - {name: AshTree9, slot: Glow, size: [0.50, 1.00, 1.00], at: [0.00, 6.00, 3.00], material: glow}
  - {name: AshTree10, slot: Glow, size: [0.50, 1.00, 1.00], at: [0.00, 8.00, -3.00], material: glow}
  - {name: AshTree11, slot: Glow, size: [0.50, 1.00, 0.50], at: [0.00, 8.50, 0.00], material: glow}
  - {name: AshTree12, slot: Accessory, size: [3.00, 0.25, 3.00], at: [0.00, 0.125, 0.00], material: crystal}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
