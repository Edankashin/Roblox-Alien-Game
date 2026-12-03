---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: EmberLantern
name: Ember lantern
world: 4
kind: prop
status: concept
height: 6.25
blocks: 8
tris: 96
palette: ["#1C1620", "#3A3440", "#FF7A1A"]
roles: [body, second, glow]
---
# Ember lantern (World 4 Emberfall, concept picture the lanterns along the picture's roads)

A dark iron post with a hanging arm and an orange neon lantern box. 6.25 studs tall; the post collides. One orange light (range 22).

- **Where**: Along the cave, ash forest and fields roads, in the ash clearing.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`EmberLantern`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: EmberLantern0, slot: BodyDark, size: [1.00, 0.50, 1.00], at: [0.00, 0.25, 0.00], material: stone}
  - {name: EmberLantern1, slot: Body, size: [0.50, 3.50, 0.50], at: [0.00, 2.25, 0.00], material: metal}
  - {name: EmberLantern2, slot: Body, size: [1.50, 0.25, 1.50], at: [0.00, 4.125, 0.00], material: metal}
  - {name: EmberLantern3, slot: Glow, size: [1.00, 1.25, 1.00], at: [0.00, 4.875, 0.00], material: glow}
  - {name: EmberLantern4, slot: Body, size: [1.50, 0.25, 1.50], at: [0.00, 5.625, 0.00], material: metal}
  - {name: EmberLantern5, slot: Body, size: [0.50, 0.50, 0.50], at: [0.00, 6.00, 0.00], material: metal}
  - {name: EmberLantern6, slot: Body, size: [1.00, 0.25, 0.25], at: [0.75, 3.125, 0.00], material: metal}
  - {name: EmberLantern7, slot: Body, size: [0.25, 0.75, 0.25], at: [1.125, 2.875, 0.00], material: metal}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
