---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: CloudPuff
name: Cloud puff
world: 6
kind: prop
status: concept
height: 5.00
blocks: 7
tris: 84
palette: ["#FFF7FC", "#F6DCEE"]
roles: [body, second]
---
# Cloud puff (World 6 Dreamdrift, concept picture 'Cloud Pads' (the cloud pads of the environment kit))

A white pad of soft stacked puffs on a pale pink underside, about 5 studs tall. Its lowest slab collides, so it can be hopped onto; the puffs above are look only. The bounce it will give is not built.

- **Where**: Over the cloud ground and the cloud pads of the Cloud Sea (about 60), scale 0.9 to 1.6.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`CloudPuff`, group `Dream`, emitted into `src/shared/data/WorldKitDream.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud; the palette is the first recipe's three main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Dreamdrift pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/06_Dreamdrift.jpg`. Same pass: [[LollipopTree]], [[CandyCaneArch]], [[CloudPuff]], [[MusicBox]], [[StarLamp]], [[GumdropRock]], [[RibbonPost]], [[MoonSwing]].

## Parts

```yaml
parts:
  - {name: CloudPuff0, slot: Body, size: [6.50, 1.50, 4.75], at: [0.00, 0.75, 0.00], material: crystal}
  - {name: CloudPuff1, slot: BodyDark, size: [7.25, 0.50, 5.50], at: [0.00, 0.25, 0.00], material: crystal}
  - {name: CloudPuff2, slot: Body, size: [4.50, 1.50, 3.50], at: [-0.50, 2.25, 0.25], material: crystal}
  - {name: CloudPuff3, slot: Body, size: [3.00, 1.50, 2.50], at: [0.50, 3.50, 0.00], material: crystal}
  - {name: CloudPuff4, slot: Body, size: [3.50, 1.75, 3.00], at: [2.75, 1.50, -0.50], material: crystal}
  - {name: CloudPuff5, slot: Body, size: [3.00, 1.50, 2.75], at: [-3.00, 1.50, 0.50], material: crystal}
  - {name: CloudPuff6, slot: Body, size: [2.00, 1.00, 1.75], at: [-1.00, 4.50, 0.25], material: crystal}
```

## Reviews

- 2026-12-03, Dreamdrift worker. Block recipe only; nothing looked at in Studio.
