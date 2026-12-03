---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: RuinGate
name: Ruin gate
world: 4
kind: prop
status: concept
height: 12.25
blocks: 17
tris: 204
palette: ["#9C98B2", "#7C788E", "#C03028", "#F5C842", "#FFC83D"]
roles: [body, second, accent, trim, glow]
---
# Ruin gate (World 4 Emberfall, concept picture the Ruin Gate)

A broken stone gate: two grey pillars on dark feet, a lintel with a stepped cap, a gold keystone, an orange neon diamond sign above the door, red banners with gold emblems and gold tips. 12.25 studs tall; the pillars and lintel collide, the door is 6 studs wide.

- **Where**: Three: the cave mouth, the ash forest entry and the volcano road's foot.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`RuinGate`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: RuinGate0, slot: Body, size: [3.50, 8.75, 4.00], at: [-4.75, 4.375, 0.00], material: stone}
  - {name: RuinGate1, slot: Body, size: [3.50, 8.75, 4.00], at: [4.75, 4.375, 0.00], material: stone}
  - {name: RuinGate2, slot: BodyDark, size: [4.25, 1.00, 4.50], at: [-4.875, 0.50, 0.00], material: stone}
  - {name: RuinGate3, slot: BodyDark, size: [4.25, 1.00, 4.50], at: [4.875, 0.50, 0.00], material: stone}
  - {name: RuinGate4, slot: BodyDark, size: [14.00, 1.50, 5.00], at: [0.00, 9.50, 0.00], material: stone}
  - {name: RuinGate5, slot: Body, size: [11.00, 1.00, 4.00], at: [0.00, 10.75, 0.00], material: stone}
  - {name: RuinGate6, slot: Trim, size: [3.00, 1.50, 0.25], at: [0.00, 11.00, -2.125], material: metal}
  - {name: RuinGate7, slot: Glow, size: [1.50, 1.50, 0.25], at: [0.00, 7.75, -2.125], material: glow}
  - {name: RuinGate8, slot: BodyDark, size: [2.50, 1.00, 4.50], at: [0.00, 11.75, 0.00], material: stone}
  - {name: RuinGate9, slot: Glow, size: [1.50, 0.50, 0.25], at: [0.00, 9.75, -2.25], material: glow}
  - {name: RuinGate10, slot: Glow, size: [0.50, 1.50, 0.25], at: [0.00, 9.75, -2.25], material: glow}
  - {name: RuinGate11, slot: Accessory, size: [1.50, 5.00, 0.25], at: [-4.75, 5.00, -2.125], material: crystal}
  - {name: RuinGate12, slot: Glow, size: [0.50, 1.50, 0.125], at: [-4.75, 5.50, -2.3125], material: glow}
  - {name: RuinGate13, slot: Trim, size: [1.00, 1.00, 0.25], at: [-4.75, 8.00, -2.125], material: metal}
  - {name: RuinGate14, slot: Accessory, size: [1.50, 5.00, 0.25], at: [4.75, 5.00, -2.125], material: crystal}
  - {name: RuinGate15, slot: Glow, size: [0.50, 1.50, 0.125], at: [4.75, 5.50, -2.3125], material: glow}
  - {name: RuinGate16, slot: Trim, size: [1.00, 1.00, 0.25], at: [4.75, 8.00, -2.125], material: metal}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
