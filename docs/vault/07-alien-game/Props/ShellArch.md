---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: ShellArch
name: Shell arch
world: 5
kind: prop
status: concept
height: 11.25
blocks: 12
tris: 144
palette: ["#F2C6D8", "#E8B8D4", "#FFD36B"]
roles: [body, second, glow]
---
# Shell arch (World 5 Pearlreef, concept picture 'Shell Arch (Gateway)')

A stepped arch in pearl pink: two pillars (collide, 2 studs wide, 8 studs apart so an avatar walks through), stepped shoulders and a keystone, gold Neon strips on the pillar faces and a white Neon pearl over the keystone. 11 studs tall.

- **Where**: Six gateways over the paths: the reef road, the temple road, the kelp road, the tide-pool road and the trench road.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`ShellArch`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]].

## Parts

```yaml
parts:
  - {name: ShellArch0, slot: Body, size: [2.0, 7.0, 2.0], at: [-5.0, 3.5, 0.0], material: stone}
  - {name: ShellArch1, slot: Body, size: [2.0, 7.0, 2.0], at: [5.0, 3.5, 0.0], material: stone}
  - {name: ShellArch2, slot: Body, size: [2.5, 0.5, 2.5], at: [-5.0, 0.25, 0.0], material: stone}
  - {name: ShellArch3, slot: Body, size: [2.5, 0.5, 2.5], at: [5.0, 0.25, 0.0], material: stone}
  - {name: ShellArch4, slot: Body, size: [2.5, 1.5, 2.0], at: [-4.25, 7.75, 0.0], material: stone}
  - {name: ShellArch5, slot: Body, size: [2.5, 1.5, 2.0], at: [4.25, 7.75, 0.0], material: stone}
  - {name: ShellArch6, slot: Body, size: [2.5, 1.5, 2.0], at: [-2.5, 8.75, 0.0], material: stone}
  - {name: ShellArch7, slot: Body, size: [2.5, 1.5, 2.0], at: [2.5, 8.75, 0.0], material: stone}
  - {name: ShellArch8, slot: Body, size: [3.25, 1.5, 2.0], at: [0.0, 9.75, 0.0], material: stone}
  - {name: ShellArch9, slot: Glow, size: [0.5, 2.5, 0.5], at: [-5.0, 4.5, 1.0], material: glow}
  - {name: ShellArch10, slot: Glow, size: [0.5, 2.5, 0.5], at: [5.0, 4.5, 1.0], material: glow}
  - {name: ShellArch11, slot: Glow, size: [1.0, 1.0, 1.0], at: [0.0, 10.75, 0.0], material: glow}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
