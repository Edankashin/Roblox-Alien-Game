---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: ObsidianColumn
name: Obsidian column
world: 4
kind: prop
status: concept
height: 10.00
blocks: 15
tris: 180
palette: ["#2A1E46", "#1C1620", "#3C2C6A", "#7A4CC8"]
roles: [body, second, accent, glow]
---
# Obsidian column (World 4 Emberfall, concept picture the Obsidian Column)

Four dark violet-black columns of different heights on a black base, each with a lighter cap and a thin glowing violet strip down its front, and two violet crystals at the foot. 10 studs tall; the columns collide. One violet light (range 16).

- **Where**: In the Obsidian Caves (five hand-placed, about twelve scattered).
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`ObsidianColumn`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: ObsidianColumn0, slot: BodyDark, size: [5.00, 0.75, 5.00], at: [0.00, 0.375, 0.00], material: stone}
  - {name: ObsidianColumn1, slot: Body, size: [2.25, 8.75, 2.25], at: [0.00, 5.125, 0.00], material: stone}
  - {name: ObsidianColumn2, slot: Accessory, size: [1.75, 0.50, 1.75], at: [0.00, 9.75, 0.00], material: stone}
  - {name: ObsidianColumn3, slot: Glow, size: [0.25, 6.00, 0.125], at: [0.00, 4.50, -1.1875], material: glow}
  - {name: ObsidianColumn4, slot: Body, size: [1.75, 5.50, 1.75], at: [-2.00, 3.50, 1.00], material: stone}
  - {name: ObsidianColumn5, slot: Accessory, size: [1.25, 0.50, 1.25], at: [-2.00, 6.50, 1.00], material: stone}
  - {name: ObsidianColumn6, slot: Glow, size: [0.25, 3.75, 0.125], at: [-2.00, 3.375, 0.0625], material: glow}
  - {name: ObsidianColumn7, slot: Body, size: [1.50, 6.50, 1.50], at: [1.75, 4.00, -1.00], material: stone}
  - {name: ObsidianColumn8, slot: Accessory, size: [1.00, 0.50, 1.00], at: [1.75, 7.50, -1.00], material: stone}
  - {name: ObsidianColumn9, slot: Glow, size: [0.25, 4.50, 0.125], at: [1.75, 3.75, -1.8125], material: glow}
  - {name: ObsidianColumn10, slot: Body, size: [1.25, 3.75, 1.25], at: [-0.50, 2.625, -2.00], material: stone}
  - {name: ObsidianColumn11, slot: Accessory, size: [0.75, 0.50, 0.75], at: [-0.50, 4.75, -2.00], material: stone}
  - {name: ObsidianColumn12, slot: Glow, size: [0.25, 2.50, 0.125], at: [-0.50, 2.75, -2.6875], material: glow}
  - {name: ObsidianColumn13, slot: Glow, size: [0.75, 1.75, 0.75], at: [1.625, 1.625, 1.375], rot: [0, 0, 16], material: glow}
  - {name: ObsidianColumn14, slot: Glow, size: [0.75, 1.50, 0.75], at: [-2.125, 1.50, -1.125], rot: [0, 0, -18], material: glow}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
