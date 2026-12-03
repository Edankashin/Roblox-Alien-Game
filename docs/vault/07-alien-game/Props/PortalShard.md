---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: PortalShard
name: Portal shard
world: 7
kind: prop
status: concept
height: 4.39
blocks: 9
tris: 108
palette: ["#9C98B2", "#F5C842"]
roles: [body, glow]
---
# Portal shard (World 7 The Eclipse, concept picture the Portal Shard of the environment kit)

A broken fragment of the ring: three tilted grey stone chips with gold and magenta neon edges hover over a small lilac glow. 4 studs tall; no collision, no light.

- **Where**: Scattered over the ground (about 14), on the isles and the crystal hill.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`PortalShard`, group `Eclipse`, emitted into `src/shared/data/WorldKitEclipse.luau`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe as built, every size and face on the eighth-stud grid (tilts 10 to 25 degrees), so the note and the recipe agree; the palette is the recipe's main colours (a part takes the nearest).
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Eclipse pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/07_The_Eclipse.jpg`. Same pass: [[EclipseGate]], [[EclipseArchway]], [[CrystalPedestal]], [[RuneColumn]], [[PortalShard]], [[VoidCrystal]], [[RingRuin]], [[VoidRoot]], [[GoldBrazier]].

## Parts

```yaml
parts:
  - {name: PortalShard0, slot: Glow, size: [1.00, 0.25, 1.00], at: [0.00, 0.125, 0.00], material: glow}
  - {name: PortalShard1, slot: Body, size: [2.00, 1.25, 1.50], at: [-1.50, 1.625, 0.00], rot: [0, 0, 15], material: stone}
  - {name: PortalShard2, slot: Body, size: [2.75, 1.25, 1.50], at: [0.375, 2.375, 0.00], rot: [0, 0, -12], material: stone}
  - {name: PortalShard3, slot: Body, size: [2.50, 1.25, 1.50], at: [1.75, 3.375, 0.00], rot: [0, 0, 20], material: stone}
  - {name: PortalShard4, slot: Glow, size: [1.75, 0.50, 0.50], at: [0.375, 1.00, 0.00], material: glow}
  - {name: PortalShard5, slot: Glow, size: [1.75, 0.50, 0.50], at: [-0.875, 2.25, 0.00], rot: [0, 0, -12], material: glow}
  - {name: PortalShard6, slot: Glow, size: [1.50, 0.50, 0.50], at: [2.00, 3.50, 0.00], rot: [0, 0, 20], material: glow}
  - {name: PortalShard7, slot: Glow, size: [0.50, 0.50, 0.50], at: [3.00, 1.00, 0.00], material: glow}
  - {name: PortalShard8, slot: Glow, size: [0.50, 0.50, 0.50], at: [-3.00, 2.75, 0.00], material: glow}
```

## Reviews

- 2026-12-03, The Eclipse pilot worker. Block recipe only; nothing looked at in Studio.
