---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: VineArch
name: Vine arch
world: 1
kind: prop
status: build
height: 6.75
blocks: 9
tris: 108
budget: 300
collision: Box
collision_slots: {Trim: None, Accessory: None}
footprint: [8.5, 1, 6.75]
palette: ["#6A4A38", "#2E8B3A", "#9BCB3A", "#FF7ACB"]
roles: [body, second, trim, accent]
---
# Vine arch (World 1 Verdant Wilds, B64)

Two root-wood posts holding a leafy lintel across a path, with three vine strands hanging from it that a player walks straight through (the strands do not collide). The posts stand 7.2 studs apart, outside the 6-stud path, so the way stays clear. A pink bud at the end of the longest strand.

- **Cells**: `wood` on the posts, `moss` on the lintel and strands, the bud plain (`glow` in the game recipe)
- **Scale**: a gateway, not a wall: the lintel's underside at 6 studs, the strands end at 2.5
- **Footprint**: [8.5, 1, 6.75] studs (W x D x H), the pivot at the bottom centre; the front faces -Z here and +Z in the game (the landmark contract).
- **Budget**: 300 triangles (the estimate before culling is 108, not yet measured: the mesh is not exported); collision `Box` once a mesh exists (in the game today the block-built recipe in `tools/blocky/worlds/kit.json` stands in, and `src/shared/data/Props.luau` needs a row only when the mesh is exported).

Rules: [[Blocky-Style]] "Environment" and its "Verdant re-dress (B64)" section (the pack's Verdant palette: dark green 2E8B3A, lime 9BCB3A, yellow FFC93C, cyan, violet, pink FF7ACB). Decision B64 in [[Decisions]]; background in [[Redesign-Review]] item 5. Built and exported by `tools/blocky/export_models.py --props` (not run yet).

## Parts

```yaml
parts:
  - {name: Post, slot: BodyDark, size: [1, 6, 1], at: [3.625, 3, 0], mirror: x, material: wood}
  - {name: Lintel, slot: Body, size: [8.5, 0.75, 1], at: [0, 6.375, 0], material: moss}
  - {name: Strand, slot: Trim, size: [0.25, 3.25, 0.25], at: [-1.75, 4.375, 0], material: moss}
  - {name: StrandMid, slot: Body, size: [0.25, 2.5, 0.25], at: [0.5, 4.75, 0.125], material: moss}
  - {name: StrandLong, slot: Body, size: [0.25, 3.75, 0.25], at: [2.25, 4.125, -0.125], material: moss}
  - {name: Bud, slot: Accessory, size: [0.5, 0.5, 0.5], at: [2.25, 2.25, -0.125]}
```

## Reviews

- 2026-12-02, world worker (B64). Spec and block recipe only; nothing looked at in Studio, no mesh exported. Status spec: waiting for Ethan's look at the pilot.
