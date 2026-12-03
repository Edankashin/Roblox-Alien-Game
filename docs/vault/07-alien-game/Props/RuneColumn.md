---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: RuneColumn
name: Rune column
world: 7
kind: prop
status: concept
height: 7.50
blocks: 8
tris: 96
palette: ["#9C98B2", "#5A4E78", "#E8E0D0", "#F5C842", "#E040FF"]
roles: [body, second, accent, trim, glow]
---
# Rune column (World 7 The Eclipse, concept picture the Rune Pillar of the environment kit)

A square grey shaft on a dark foot with an ivory cap, a gold band and a glowing gold rune (a small cross and a diamond) on its front, a magenta spark on top. 7.5 studs tall; it collides.

- **Where**: Along the gate road and the arena road in pairs, eight round the arena, one on an isle.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`RuneColumn`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: RuneColumn0, slot: BodyDark, size: [2.50, 0.75, 2.50], at: [0.00, 0.375, 0.00], material: stone}
  - {name: RuneColumn1, slot: Body, size: [2.00, 5.50, 2.00], at: [0.00, 3.50, 0.00], material: stone}
  - {name: RuneColumn2, slot: Accessory, size: [2.50, 0.75, 2.50], at: [0.00, 6.625, 0.00], material: stone}
  - {name: RuneColumn3, slot: Trim, size: [2.25, 0.50, 2.25], at: [0.00, 4.75, 0.00], material: metal}
  - {name: RuneColumn4, slot: Glow, size: [0.50, 1.50, 0.125], at: [0.00, 3.25, -1.0625], material: glow}
  - {name: RuneColumn5, slot: Glow, size: [1.50, 0.50, 0.125], at: [0.00, 3.25, -1.0625], material: glow}
  - {name: RuneColumn6, slot: Glow, size: [0.50, 0.75, 0.125], at: [0.00, 1.875, -1.0625], material: glow}
  - {name: RuneColumn7, slot: Glow, size: [1.00, 0.50, 1.00], at: [0.00, 7.25, 0.00], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
