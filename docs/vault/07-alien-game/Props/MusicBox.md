---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: MusicBox
name: Music box
world: 6
kind: prop
status: concept
height: 6.00
blocks: 13
tris: 156
palette: ["#C8B0F0", "#7C5CC8", "#9E86D8", "#FFE08A"]
roles: [body, second, accent, glow]
---
# Music box (World 6 Dreamdrift, concept picture 'Music Towers' (the small cousin of the great Music Box))

A lavender case with gold trim and a lid held open, a glowing gold note and a small star, and a gold winding key at the side that the client will turn later (the turning is not built). One warm light (range 14).

- **Where**: Seven in the Music Box Hollow's two rings and two at the camp, scale 1.0 to 1.6.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`MusicBox`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest). The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: MusicBox0, slot: Body, size: [5.50, 0.50, 4.25], at: [0.00, 0.25, 0.00], material: metal}
  - {name: MusicBox1, slot: Body, size: [5.00, 2.50, 3.75], at: [0.00, 1.75, 0.00], material: crystal}
  - {name: MusicBox2, slot: Body, size: [5.25, 0.50, 4.00], at: [0.00, 3.25, 0.00], material: metal}
  - {name: MusicBox3, slot: Accessory, size: [5.00, 0.50, 1.50], at: [0.00, 4.00, -2.00], material: crystal}
  - {name: MusicBox4, slot: BodyDark, size: [4.75, 1.00, 0.50], at: [0.00, 4.00, 1.25], material: crystal}
  - {name: MusicBox5, slot: Glow, size: [1.00, 1.50, 1.00], at: [-1.50, 4.25, 0.25], material: glow}
  - {name: MusicBox6, slot: Glow, size: [1.00, 1.00, 1.00], at: [-1.00, 5.25, 0.25], material: glow}
  - {name: MusicBox7, slot: Glow, size: [1.00, 1.00, 1.00], at: [1.25, 4.00, 0.00], material: glow}
  - {name: MusicBox8, slot: Glow, size: [0.50, 2.00, 0.50], at: [1.25, 5.00, 0.00], material: glow}
  - {name: MusicBox9, slot: Body, size: [1.75, 0.50, 0.50], at: [3.50, 2.00, 0.00], material: metal}
  - {name: MusicBox10, slot: Body, size: [1.00, 2.00, 0.50], at: [4.50, 2.00, 0.00], material: metal}
  - {name: MusicBox11, slot: Body, size: [2.00, 1.00, 0.50], at: [4.50, 2.00, 0.00], material: metal}
  - {name: MusicBox12, slot: Body, size: [0.75, 0.75, 0.75], at: [-2.25, 3.75, 1.50], material: crystal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
