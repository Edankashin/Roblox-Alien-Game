---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: BasaltColumns
name: Basalt columns
world: 4
kind: prop
status: concept
height: 7.75
blocks: 15
tris: 180
palette: ["#3A3440", "#4A4250", "#FF7A1A"]
roles: [body, second, glow]
---
# Basalt columns (World 4 Emberfall, concept picture the basalt columns of the Emberfall art direction)

Six square basalt columns from 2 to 7.5 studs tall with lighter caps and thin orange neon cracks at their feet. All collide.

- **Where**: About 22 over the crust ground and the volcano's foot.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`BasaltColumns`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: BasaltColumns0, slot: Body, size: [2.00, 7.50, 2.00], at: [0.00, 3.75, 0.00], material: stone}
  - {name: BasaltColumns1, slot: BodyDark, size: [1.50, 0.25, 1.50], at: [0.00, 7.625, 0.00], material: stone}
  - {name: BasaltColumns2, slot: Body, size: [2.00, 5.25, 2.00], at: [-2.25, 2.625, 0.50], material: stone}
  - {name: BasaltColumns3, slot: BodyDark, size: [1.50, 0.25, 1.50], at: [-2.25, 5.375, 0.50], material: stone}
  - {name: BasaltColumns4, slot: Body, size: [1.75, 4.00, 1.75], at: [2.00, 2.00, 0.75], material: stone}
  - {name: BasaltColumns5, slot: BodyDark, size: [1.25, 0.25, 1.25], at: [2.00, 4.125, 0.75], material: stone}
  - {name: BasaltColumns6, slot: Body, size: [1.75, 3.00, 1.75], at: [-0.75, 1.50, -2.00], material: stone}
  - {name: BasaltColumns7, slot: BodyDark, size: [1.25, 0.25, 1.25], at: [-0.75, 3.125, -2.00], material: stone}
  - {name: BasaltColumns8, slot: Body, size: [1.50, 5.75, 1.50], at: [1.50, 2.875, -2.25], material: stone}
  - {name: BasaltColumns9, slot: BodyDark, size: [1.00, 0.25, 1.00], at: [1.50, 5.875, -2.25], material: stone}
  - {name: BasaltColumns10, slot: Body, size: [1.50, 2.00, 1.50], at: [-2.75, 1.00, -1.75], material: stone}
  - {name: BasaltColumns11, slot: BodyDark, size: [1.00, 0.25, 1.00], at: [-2.75, 2.125, -1.75], material: stone}
  - {name: BasaltColumns12, slot: Glow, size: [1.50, 0.25, 0.25], at: [0.00, 0.125, -1.125], material: glow}
  - {name: BasaltColumns13, slot: Glow, size: [0.25, 0.50, 1.00], at: [-3.125, 0.25, 0.50], material: glow}
  - {name: BasaltColumns14, slot: Glow, size: [1.00, 0.25, 0.25], at: [2.25, 0.125, 1.875], material: glow}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
