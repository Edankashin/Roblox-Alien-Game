---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: EmberShrub
name: Ember shrub
world: 4
kind: prop
status: concept
height: 3.75
blocks: 9
tris: 108
palette: ["#4A4250", "#1C1620", "#FF5A1A"]
roles: [body, second, glow]
---
# Ember shrub (World 4 Emberfall, concept picture the sparse ember shrubs of the Emberfall art direction)

Four thin black twigs tilted up to 18 degrees on a grey stone, each tipped by a glowing orange or yellow neon bud. 3.75 studs tall; the stone collides.

- **Where**: About 26, sparse, on ash and crust ground.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`EmberShrub`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: EmberShrub0, slot: Body, size: [1.50, 0.50, 1.50], at: [0.00, 0.25, 0.00], material: stone}
  - {name: EmberShrub1, slot: BodyDark, size: [0.25, 2.75, 0.25], at: [0.00, 1.875, 0.00], material: stone}
  - {name: EmberShrub2, slot: Glow, size: [0.50, 0.50, 0.50], at: [0.00, 3.50, 0.00], material: glow}
  - {name: EmberShrub3, slot: BodyDark, size: [0.25, 2.00, 0.25], at: [-0.75, 1.50, 0.25], rot: [0, 0, -16], material: stone}
  - {name: EmberShrub4, slot: Glow, size: [0.50, 0.50, 0.50], at: [-0.75, 2.75, 0.25], rot: [0, 0, -16], material: glow}
  - {name: EmberShrub5, slot: BodyDark, size: [0.25, 2.25, 0.25], at: [0.75, 1.625, -0.25], rot: [0, 0, 18], material: stone}
  - {name: EmberShrub6, slot: Glow, size: [0.50, 0.50, 0.50], at: [0.75, 3.00, -0.25], rot: [0, 0, 18], material: glow}
  - {name: EmberShrub7, slot: BodyDark, size: [0.25, 1.50, 0.25], at: [0.25, 1.25, 0.75], rot: [0, 0, 12], material: stone}
  - {name: EmberShrub8, slot: Glow, size: [0.50, 0.50, 0.50], at: [0.25, 2.25, 0.75], rot: [0, 0, 12], material: glow}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
