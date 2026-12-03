---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: CoolingVentStation
name: Cooling vent station
world: 4
kind: prop
status: concept
height: 19.50
blocks: 25
tris: 300
palette: ["#7CB8D8", "#B0B4C8", "#9094AC", "#F5C842", "#6FE8F0"]
roles: [body, second, accent, trim, glow]
---
# Cooling vent station (World 4 Emberfall, concept picture the Cooling Vent Station)

A broad stone pad with a gold rail, three blue-grey towers (one 11 studs, two 7.5) with gold bands, a cyan neon window and a cyan neon cap each, and white steam puffs above: the bright cyan against the dark rock is the point (visible from far away). 19.5 studs tall. One cyan light (range 40).

- **Where**: Six, each on a flat vent pad: near the camp, at the cave mouth, the volcano foot, the ash forest, the south and the lava fields.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`CoolingVentStation`, group `Ember`, emitted into `src/shared/data/WorldKitEmber.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Emberfall pilot". Concept: `media/redesign-2026-12/design/concepts/earlier/ember_earlier.jpg`. Same pass: [[CoolingVentStation]], [[ObsidianColumn]], [[MagmaBridge]], [[RuinGate]], [[AshTree]], [[LavaPool]], [[BasaltColumns]], [[EmberLantern]], [[EmberShrub]].

## Parts

```yaml
parts:
  - {name: CoolingVentStation0, slot: BodyDark, size: [12.00, 0.75, 12.00], at: [0.00, 0.375, 0.00], material: stone}
  - {name: CoolingVentStation1, slot: Accessory, size: [10.00, 0.75, 10.00], at: [0.00, 1.125, 0.00], material: stone}
  - {name: CoolingVentStation2, slot: Trim, size: [10.50, 0.25, 10.50], at: [0.00, 1.625, 0.00], material: metal}
  - {name: CoolingVentStation3, slot: Body, size: [3.00, 11.00, 3.00], at: [0.00, 7.25, 0.00], material: metal}
  - {name: CoolingVentStation4, slot: Trim, size: [3.50, 0.50, 3.50], at: [0.00, 7.00, 0.00], material: metal}
  - {name: CoolingVentStation5, slot: Glow, size: [2.50, 2.25, 0.125], at: [0.00, 9.375, -1.5625], material: glow}
  - {name: CoolingVentStation6, slot: Trim, size: [3.50, 0.75, 3.50], at: [0.00, 13.125, 0.00], material: metal}
  - {name: CoolingVentStation7, slot: Glow, size: [1.00, 1.00, 1.00], at: [0.00, 14.00, 0.00], material: glow}
  - {name: CoolingVentStation8, slot: Body, size: [2.00, 7.50, 2.00], at: [-3.50, 5.50, 2.50], material: metal}
  - {name: CoolingVentStation9, slot: Trim, size: [2.50, 0.50, 2.50], at: [-3.50, 5.50, 2.50], material: metal}
  - {name: CoolingVentStation10, slot: Glow, size: [1.50, 1.50, 0.125], at: [-3.50, 7.00, 1.4375], material: glow}
  - {name: CoolingVentStation11, slot: Trim, size: [2.50, 0.75, 2.50], at: [-3.50, 9.625, 2.50], material: metal}
  - {name: CoolingVentStation12, slot: Glow, size: [1.00, 1.00, 1.00], at: [-3.50, 10.50, 2.50], material: glow}
  - {name: CoolingVentStation13, slot: Body, size: [2.00, 7.50, 2.00], at: [3.50, 5.50, -2.50], material: metal}
  - {name: CoolingVentStation14, slot: Trim, size: [2.50, 0.50, 2.50], at: [3.50, 5.50, -2.50], material: metal}
  - {name: CoolingVentStation15, slot: Glow, size: [1.50, 1.50, 0.125], at: [3.50, 7.00, -3.5625], material: glow}
  - {name: CoolingVentStation16, slot: Trim, size: [2.50, 0.75, 2.50], at: [3.50, 9.625, -2.50], material: metal}
  - {name: CoolingVentStation17, slot: Glow, size: [1.00, 1.00, 1.00], at: [3.50, 10.50, -2.50], material: glow}
  - {name: CoolingVentStation18, slot: BodyDark, size: [3.00, 2.00, 3.00], at: [0.00, 16.00, 0.00], material: crystal}
  - {name: CoolingVentStation19, slot: BodyDark, size: [2.25, 1.50, 2.00], at: [0.125, 17.75, 0.00], material: crystal}
  - {name: CoolingVentStation20, slot: BodyDark, size: [1.25, 1.00, 1.00], at: [0.125, 19.00, 0.00], material: crystal}
  - {name: CoolingVentStation21, slot: BodyDark, size: [1.75, 1.50, 1.75], at: [-3.375, 11.75, 2.375], material: crystal}
  - {name: CoolingVentStation22, slot: BodyDark, size: [2.00, 1.75, 2.00], at: [3.50, 11.875, -2.50], material: crystal}
  - {name: CoolingVentStation23, slot: Glow, size: [1.00, 0.25, 2.00], at: [-5.50, 0.875, 0.00], material: glow}
  - {name: CoolingVentStation24, slot: Glow, size: [1.00, 0.25, 2.00], at: [5.50, 0.875, 0.00], material: glow}
```

## Reviews

- 2026-12-03, Emberfall pilot worker. Block recipe only; nothing looked at in Studio.
