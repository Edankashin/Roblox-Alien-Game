---
tags: [alien-game, prop, blocky]
up: "[[Alien-Game]]"
id: PearlLantern
name: Pearl lantern
world: 5
kind: prop
status: concept
height: 2.25
blocks: 2
tris: 24
palette: ["#FFFFFF", "#FFE9F6", "#FFD6F0"]
roles: [body, second, glow]
---
# Pearl lantern (World 5 Pearlreef, the light of the Trench Beacon)

Two glowing white Neon blocks and one big pearl-pink point light (range 60, brightness 2.4). It stands hidden inside the beacon's pearl at (64, -70) so the Trench Beacon, a pearl in a shell cup on a pink stalk, lights the water round it; the rest of the beacon is ground solids (`shellViolet`, `shellPink`, `templePearl`, `pearlGlow`, `lanternAqua` in `kit.json`).

- **Where**: The Trench Beacon, once, 16 studs above the water top.
- **Budget**: the game's block recipe in `tools/blocky/worlds/kit.json` (`PearlLantern`) stands in; no mesh exported, `src/shared/data/Props.luau` needs a row only when one is. The parts below are the recipe rounded to the quarter-stud grid, so the note and the recipe agree to within a quarter stud. The recipe carries a light the mesh would not.
- **Nothing looked at in Studio.**

Rules: [[Blocky-Style]] "Pearlreef pilot". Concept: `media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg`. Same pass: [[GiantClam]], [[ShellArch]], [[CoralFan]], [[KelpStalk]], [[BubbleVent]], [[Anemone]], [[SeaStarRock]], [[BrainCoral]], [[TubeCoral]], [[TableCoral]], [[PearlLantern]].

## Parts

```yaml
parts:
  - {name: PearlLantern0, slot: Glow, size: [2.25, 2.25, 2.25], at: [0.0, 1.125, 0.0], material: glow}
  - {name: PearlLantern1, slot: Glow, size: [1.25, 1.25, 1.25], at: [0.0, 1.625, 0.0], material: glow}
```

## Reviews

- 2026-12-03, Pearlreef worker. Block recipe only; nothing looked at in Studio.
