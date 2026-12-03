---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: GiantClam
name: Giant clam
world: 5
kind: prop
status: concept
height: 4.01
blocks: 8
tris: 96
palette: ["#D9A8D8", "#F2C6E8", "#FFFFFF"]
roles: [body, second, glow]
---
# Giant clam with a pearl (World 5 Pearlreef, concept picture 'Pearl Clusters' and the clam under the temple)

A wide open clam: a pearl-pink lower shell (the only collision, so a player can stand on it), a glowing pink inner, a lid tilted back, a tooth row, and a white Neon pearl on a smaller glow stud. One pink point light (range 16). The Pearl Temple's heart at scale 1.8; three smaller clams elsewhere.

- **Where**: The Pearl Temple (22, 88) at 1.8; the tide pools (-44, -44), the kelp edge (60, -8) and the reef (-76, 40) at 1.0 to 1.3.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`GiantClam`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud. The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]].

## Parts

```yaml
parts:
  - {name: GiantClam0, slot: Body, size: [5.25, 1.5, 4.5], at: [0.0, 0.75, 0.0], material: stone}
  - {name: GiantClam1, slot: Glow, size: [4.5, 0.5, 3.75], at: [0.0, 1.5, 0.0], material: glow}
  - {name: GiantClam2, slot: Body, size: [5.0, 1.0, 2.25], at: [0.0, 2.5, -2.0], rot: [0, 0, -25], material: stone}
  - {name: GiantClam3, slot: Body, size: [5.5, 0.5, 0.75], at: [0.0, 1.75, 2.0], material: stone}
  - {name: GiantClam4, slot: Body, size: [1.0, 1.25, 1.0], at: [-2.0, 0.625, 2.25], material: stone}
  - {name: GiantClam5, slot: Body, size: [1.0, 1.25, 1.0], at: [2.0, 0.625, 2.25], material: stone}
  - {name: GiantClam6, slot: Glow, size: [1.5, 1.5, 1.5], at: [0.0, 2.5, 0.25], material: glow}
  - {name: GiantClam7, slot: Glow, size: [0.75, 0.75, 0.75], at: [0.0, 3.375, 0.25], material: glow}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
