---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: RootLedge
name: Root ledge
world: 1
kind: prop
status: build
height: 3.75
blocks: 10
tris: 120
budget: 300
collision: Hull
footprint: [5.5, 4.75, 3.75]
palette: ["#6A4A38", "#4FA83A", "#5A3F30"]
roles: [body, second, accent]
---
# Root ledge (World 1 Verdant Wilds, B64)

A chunky root step for the root-and-ledge parkour: a thick root block with a flat, mossy top and a root running off each side. The top is a flat 4 by 3.5 stud surface, 3.75 studs up, so a jump from the ground (about 7 studs) clears it with room and a run of them reads as a trail up and across. Placed in runs of four, about 8 studs apart (gaps under 5 studs), never one precision jump in a row.

- **Cells**: `wood` on the block and roots, `moss` on the flat top
- **Scale**: placed at 0.95 to 1.1 times, a rise of 3.6 to 4.3 studs
- **Footprint**: [5.5, 4.75, 3.75] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 120, not yet measured: the mesh is not exported); collision `Hull` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported).

Rules: [[Blocky-Style]] "Environment" and its "Verdant re-dress (B64)" section (the pack's Verdant palette: dark green 2E8B3A, lime 9BCB3A, yellow FFC93C, cyan, violet, pink FF7ACB). Decision B64 in [[Decisions]]; background in [[Redesign-Review]] item 5. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Block, slot: BodyDark, size: [4, 3.5, 3.5], at: [0, 1.75, 0], material: wood}
  - {name: Top, slot: Body, size: [4.25, 0.25, 3.75], at: [0, 3.625, 0], material: moss}
  - {name: RootR, slot: Accessory, size: [1.25, 1.5, 4.5], at: [2.25, 0.75, 0], material: wood}
  - {name: RootL, slot: Accessory, size: [1, 1, 4], at: [-2.25, 0.5, 0.25], material: wood}
  - {name: Knuckle, slot: BodyDark, size: [0.75, 0.75, 0.75], at: [1.75, 2.25, -2], material: wood}
```

## Reviews

- 2026-12-02, world worker (B64). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status spec: waiting for Ethan's look at the pilot.
