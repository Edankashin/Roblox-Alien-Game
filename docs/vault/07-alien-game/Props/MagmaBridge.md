---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: MagmaBridge
name: Magma bridge
world: 4
kind: prop
status: concept
height: 8.25
blocks: 25
tris: 300
palette: ["#6E6678", "#8A8296", "#1C1620", "#FFC83D"]
roles: [body, second, accent, glow]
---
# Magma bridge (World 4 Emberfall, concept picture the Magma Bridge)

A grey stone footbridge 20 studs long in steps up to a flat deck 5 high, with an orange neon edge strip along both sides and two lantern posts on each rail (yellow neon). The steps and the deck collide, so it can be walked across; the river it spans is also wadeable. One warm light (range 26).

- **Where**: Three where a road crosses a lava river: the fields road at (59, -12) and the volcano road twice.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`MagmaBridge`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: MagmaBridge0, slot: Body, size: [2.00, 1.00, 5.00], at: [-8.00, 0.50, 0.00], material: stone}
  - {name: MagmaBridge1, slot: Body, size: [2.00, 1.00, 5.00], at: [8.00, 0.50, 0.00], material: stone}
  - {name: MagmaBridge2, slot: Body, size: [2.00, 2.00, 5.00], at: [-6.00, 1.00, 0.00], material: stone}
  - {name: MagmaBridge3, slot: Body, size: [2.00, 2.00, 5.00], at: [6.00, 1.00, 0.00], material: stone}
  - {name: MagmaBridge4, slot: Body, size: [2.00, 3.00, 5.00], at: [-4.00, 1.50, 0.00], material: stone}
  - {name: MagmaBridge5, slot: Body, size: [2.00, 3.00, 5.00], at: [4.00, 1.50, 0.00], material: stone}
  - {name: MagmaBridge6, slot: Body, size: [2.00, 4.00, 5.00], at: [-2.00, 2.00, 0.00], material: stone}
  - {name: MagmaBridge7, slot: Body, size: [2.00, 4.00, 5.00], at: [2.00, 2.00, 0.00], material: stone}
  - {name: MagmaBridge8, slot: Body, size: [2.00, 5.00, 5.00], at: [0.00, 2.50, 0.00], material: stone}
  - {name: MagmaBridge9, slot: Body, size: [2.00, 5.00, 5.00], at: [0.00, 2.50, 0.00], material: stone}
  - {name: MagmaBridge10, slot: Body, size: [6.00, 2.50, 5.00], at: [0.00, 3.75, 0.00], material: stone}
  - {name: MagmaBridge11, slot: BodyDark, size: [6.50, 0.50, 5.50], at: [0.00, 5.00, 0.00], material: stone}
  - {name: MagmaBridge12, slot: BodyDark, size: [1.00, 1.00, 5.50], at: [-9.50, 0.50, 0.00], material: stone}
  - {name: MagmaBridge13, slot: BodyDark, size: [1.00, 1.00, 5.50], at: [9.50, 0.50, 0.00], material: stone}
  - {name: MagmaBridge14, slot: Glow, size: [19.00, 0.25, 0.25], at: [0.00, 0.125, -2.625], material: glow}
  - {name: MagmaBridge15, slot: Glow, size: [19.00, 0.25, 0.25], at: [0.00, 0.125, 2.625], material: glow}
  - {name: MagmaBridge16, slot: Glow, size: [1.00, 0.75, 0.25], at: [0.00, 4.125, -2.625], material: glow}
  - {name: MagmaBridge17, slot: Accessory, size: [0.50, 2.00, 0.50], at: [-3.25, 6.25, -2.50], material: metal}
  - {name: MagmaBridge18, slot: Glow, size: [1.00, 1.00, 1.00], at: [-3.25, 7.75, -2.50], material: glow}
  - {name: MagmaBridge19, slot: Accessory, size: [0.50, 2.00, 0.50], at: [-3.25, 6.25, 2.50], material: metal}
  - {name: MagmaBridge20, slot: Glow, size: [1.00, 1.00, 1.00], at: [-3.25, 7.75, 2.50], material: glow}
  - {name: MagmaBridge21, slot: Accessory, size: [0.50, 2.00, 0.50], at: [3.25, 6.25, -2.50], material: metal}
  - {name: MagmaBridge22, slot: Glow, size: [1.00, 1.00, 1.00], at: [3.25, 7.75, -2.50], material: glow}
  - {name: MagmaBridge23, slot: Accessory, size: [0.50, 2.00, 0.50], at: [3.25, 6.25, 2.50], material: metal}
  - {name: MagmaBridge24, slot: Glow, size: [1.00, 1.00, 1.00], at: [3.25, 7.75, 2.50], material: glow}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
