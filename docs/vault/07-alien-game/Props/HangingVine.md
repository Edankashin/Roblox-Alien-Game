---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: HangingVine
name: Hanging vine
world: 1
kind: prop
status: build
height: 7
blocks: 5
tris: 60
budget: 200
collision: None
collision_slots: {Trim: None, Accessory: None}
footprint: [1, 1, 7]
palette: ["#3E9B45", "#7CC443", "#2E8B3A", "#9BCB3A"]
roles: [body, second, trim, accent]
---
# Hanging vine (World 1 Verdant Wilds, B64)

A one-wide strip of leaf-green cells that hangs down a cliff face from the rim, with a few lighter cells. It does not collide. Placed 10 to 14 along the rim of the cascade cliff and beside the fall ([[Blocky-Style]] B64 terrain pass); scaled 0.7 to 1.4 so the strips run about 4.5 to 9 studs.

- **Cells**: `moss` throughout, the lighter cells `trim`
- **Origin**: the bottom of the strip, like every prop; the world lifts each vine so its top (7 studs times its scale up) meets the rim, with `onSolid` at the rim height minus 7 times the scale
- **Budget**: 200 triangles (an estimate, no mesh exported); collision none. Companion of [[VineArch]].

## Parts

```yaml
parts:
  - {name: Top, slot: Body, size: [1, 2, 1], at: [0, 6, 0], material: moss}
  - {name: Light, slot: Trim, size: [1, 1, 1], at: [0, 4.5, 0], material: moss}
  - {name: Mid, slot: BodyDark, size: [1, 2, 1], at: [0, 3, 0], material: moss}
  - {name: Light2, slot: Trim, size: [1, 1, 1], at: [0, 1.5, 0], material: moss}
  - {name: Tip, slot: Body, size: [1, 1, 1], at: [0, 0.5, 0], material: moss}
```

## Reviews

- 2026-12-03, world worker. Spec and block recipe only; not looked at in Studio, no mesh exported.
