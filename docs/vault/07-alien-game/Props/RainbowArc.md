---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: RainbowArc
name: Rainbow arc
world: 6
kind: prop
status: concept
height: 12.50
blocks: 80
tris: 960
palette: ["#FF8FB1", "#FFF0A0", "#B6F0D8"]
roles: [body, second, accent]
---
# Rainbow arc (World 6 Dreamdrift, concept picture the rainbow arcs between the picture's floating isles)

A stepped half-ring of 1.5-stud blocks in five bands, pink, peach, butter, mint and sky, 24 studs across and 12 high. No collision: players walk through it, and it rises from the isles it joins.

- **Where**: Two: Moon Isle to Cloud Isle A (26, 66) and Sky Garden to Cloud Isle B (62, 68), standing at the isles' height.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`RainbowArc`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[SkyCrescent]], [[SkyStar]], [[RainbowArc]], [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: RainbowArc0, slot: Body, size: [1.50, 1.50, 1.50], at: [11.00, 0.75, 0.00], material: crystal}
  - {name: RainbowArc1, slot: Body, size: [1.50, 1.50, 1.50], at: [10.75, 3.00, 0.00], material: crystal}
  - {name: RainbowArc2, slot: Body, size: [1.50, 1.50, 1.50], at: [10.00, 5.25, 0.00], material: crystal}
  - {name: RainbowArc3, slot: Body, size: [1.50, 1.50, 1.50], at: [9.00, 7.25, 0.00], material: crystal}
  - {name: RainbowArc4, slot: Body, size: [1.50, 1.50, 1.50], at: [7.25, 9.00, 0.00], material: crystal}
  - {name: RainbowArc5, slot: Body, size: [1.50, 1.50, 1.50], at: [5.50, 10.25, 0.00], material: crystal}
  - {name: RainbowArc6, slot: Body, size: [1.50, 1.50, 1.50], at: [3.50, 11.25, 0.00], material: crystal}
  - {name: RainbowArc7, slot: Body, size: [1.50, 1.50, 1.50], at: [1.25, 11.75, 0.00], material: crystal}
  - {name: RainbowArc8, slot: Body, size: [1.50, 1.50, 1.50], at: [-1.25, 11.75, 0.00], material: crystal}
  - {name: RainbowArc9, slot: Body, size: [1.50, 1.50, 1.50], at: [-3.50, 11.25, 0.00], material: crystal}
  - {name: RainbowArc10, slot: Body, size: [1.50, 1.50, 1.50], at: [-5.50, 10.25, 0.00], material: crystal}
  - {name: RainbowArc11, slot: Body, size: [1.50, 1.50, 1.50], at: [-7.25, 9.00, 0.00], material: crystal}
  - {name: RainbowArc12, slot: Body, size: [1.50, 1.50, 1.50], at: [-9.00, 7.25, 0.00], material: crystal}
  - {name: RainbowArc13, slot: Body, size: [1.50, 1.50, 1.50], at: [-10.00, 5.25, 0.00], material: crystal}
  - {name: RainbowArc14, slot: Body, size: [1.50, 1.50, 1.50], at: [-10.75, 3.00, 0.00], material: crystal}
  - {name: RainbowArc15, slot: Body, size: [1.50, 1.50, 1.50], at: [-11.00, 0.75, 0.00], material: crystal}
  - {name: RainbowArc16, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [9.50, 0.75, 0.00], material: crystal}
  - {name: RainbowArc17, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [9.25, 2.75, 0.00], material: crystal}
  - {name: RainbowArc18, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [8.75, 4.50, 0.00], material: crystal}
  - {name: RainbowArc19, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [7.75, 6.25, 0.00], material: crystal}
  - {name: RainbowArc20, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [6.25, 7.75, 0.00], material: crystal}
  - {name: RainbowArc21, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [4.75, 9.00, 0.00], material: crystal}
  - {name: RainbowArc22, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [3.00, 9.75, 0.00], material: crystal}
  - {name: RainbowArc23, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [1.00, 10.25, 0.00], material: crystal}
  - {name: RainbowArc24, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-1.00, 10.25, 0.00], material: crystal}
  - {name: RainbowArc25, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-3.00, 9.75, 0.00], material: crystal}
  - {name: RainbowArc26, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-4.75, 9.00, 0.00], material: crystal}
  - {name: RainbowArc27, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-6.25, 7.75, 0.00], material: crystal}
  - {name: RainbowArc28, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-7.75, 6.25, 0.00], material: crystal}
  - {name: RainbowArc29, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-8.75, 4.50, 0.00], material: crystal}
  - {name: RainbowArc30, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-9.25, 2.75, 0.00], material: crystal}
  - {name: RainbowArc31, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-9.50, 0.75, 0.00], material: crystal}
  - {name: RainbowArc32, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [8.00, 0.75, 0.00], material: crystal}
  - {name: RainbowArc33, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [7.75, 2.50, 0.00], material: crystal}
  - {name: RainbowArc34, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [7.25, 4.00, 0.00], material: crystal}
  - {name: RainbowArc35, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [6.50, 5.50, 0.00], material: crystal}
  - {name: RainbowArc36, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [5.25, 6.75, 0.00], material: crystal}
  - {name: RainbowArc37, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [4.00, 7.75, 0.00], material: crystal}
  - {name: RainbowArc38, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [2.50, 8.25, 0.00], material: crystal}
  - {name: RainbowArc39, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [0.75, 8.75, 0.00], material: crystal}
  - {name: RainbowArc40, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-0.75, 8.75, 0.00], material: crystal}
  - {name: RainbowArc41, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-2.50, 8.25, 0.00], material: crystal}
  - {name: RainbowArc42, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-4.00, 7.75, 0.00], material: crystal}
  - {name: RainbowArc43, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-5.25, 6.75, 0.00], material: crystal}
  - {name: RainbowArc44, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-6.50, 5.50, 0.00], material: crystal}
  - {name: RainbowArc45, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-7.25, 4.00, 0.00], material: crystal}
  - {name: RainbowArc46, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-7.75, 2.50, 0.00], material: crystal}
  - {name: RainbowArc47, slot: BodyDark, size: [1.50, 1.50, 1.50], at: [-8.00, 0.75, 0.00], material: crystal}
  - {name: RainbowArc48, slot: Accessory, size: [1.50, 1.50, 1.50], at: [6.50, 0.75, 0.00], material: crystal}
  - {name: RainbowArc49, slot: Accessory, size: [1.50, 1.50, 1.50], at: [6.25, 2.00, 0.00], material: crystal}
  - {name: RainbowArc50, slot: Accessory, size: [1.50, 1.50, 1.50], at: [6.00, 3.50, 0.00], material: crystal}
  - {name: RainbowArc51, slot: Accessory, size: [1.50, 1.50, 1.50], at: [5.25, 4.50, 0.00], material: crystal}
  - {name: RainbowArc52, slot: Accessory, size: [1.50, 1.50, 1.50], at: [4.25, 5.50, 0.00], material: crystal}
  - {name: RainbowArc53, slot: Accessory, size: [1.50, 1.50, 1.50], at: [3.25, 6.50, 0.00], material: crystal}
  - {name: RainbowArc54, slot: Accessory, size: [1.50, 1.50, 1.50], at: [2.00, 7.00, 0.00], material: crystal}
  - {name: RainbowArc55, slot: Accessory, size: [1.50, 1.50, 1.50], at: [0.75, 7.25, 0.00], material: crystal}
  - {name: RainbowArc56, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-0.75, 7.25, 0.00], material: crystal}
  - {name: RainbowArc57, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-2.00, 7.00, 0.00], material: crystal}
  - {name: RainbowArc58, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-3.25, 6.50, 0.00], material: crystal}
  - {name: RainbowArc59, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-4.25, 5.50, 0.00], material: crystal}
  - {name: RainbowArc60, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-5.25, 4.50, 0.00], material: crystal}
  - {name: RainbowArc61, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-6.00, 3.50, 0.00], material: crystal}
  - {name: RainbowArc62, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-6.25, 2.00, 0.00], material: crystal}
  - {name: RainbowArc63, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-6.50, 0.75, 0.00], material: crystal}
  - {name: RainbowArc64, slot: Accessory, size: [1.50, 1.50, 1.50], at: [5.00, 0.75, 0.00], material: crystal}
  - {name: RainbowArc65, slot: Accessory, size: [1.50, 1.50, 1.50], at: [5.00, 1.75, 0.00], material: crystal}
  - {name: RainbowArc66, slot: Accessory, size: [1.50, 1.50, 1.50], at: [4.50, 2.75, 0.00], material: crystal}
  - {name: RainbowArc67, slot: Accessory, size: [1.50, 1.50, 1.50], at: [4.00, 3.75, 0.00], material: crystal}
  - {name: RainbowArc68, slot: Accessory, size: [1.50, 1.50, 1.50], at: [3.25, 4.50, 0.00], material: crystal}
  - {name: RainbowArc69, slot: Accessory, size: [1.50, 1.50, 1.50], at: [2.50, 5.00, 0.00], material: crystal}
  - {name: RainbowArc70, slot: Accessory, size: [1.50, 1.50, 1.50], at: [1.50, 5.50, 0.00], material: crystal}
  - {name: RainbowArc71, slot: Accessory, size: [1.50, 1.50, 1.50], at: [0.50, 5.75, 0.00], material: crystal}
  - {name: RainbowArc72, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-0.50, 5.75, 0.00], material: crystal}
  - {name: RainbowArc73, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-1.50, 5.50, 0.00], material: crystal}
  - {name: RainbowArc74, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-2.50, 5.00, 0.00], material: crystal}
  - {name: RainbowArc75, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-3.25, 4.50, 0.00], material: crystal}
  - {name: RainbowArc76, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-4.00, 3.75, 0.00], material: crystal}
  - {name: RainbowArc77, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-4.50, 2.75, 0.00], material: crystal}
  - {name: RainbowArc78, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-5.00, 1.75, 0.00], material: crystal}
  - {name: RainbowArc79, slot: Accessory, size: [1.50, 1.50, 1.50], at: [-5.00, 0.75, 0.00], material: crystal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
