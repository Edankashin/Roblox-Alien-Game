# Clod — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Pebblet | Existing ID: Pebblet | World: 1

Design intent: pebble with legs

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L1; legacy height: 2.75 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, cairn stones, feet, face
- **Idle Signature:** Cairn rocks; wink and tongue peek
- **Locomotion:** Sturdy little hops with landing squash
- **Work Animation:** Roll or nudge an assigned resource
- **Discovery Cue:** A pebble shifts; faint grit
- **Capture Reveal:** Three tiny stone chips settle
- **Audio Direction:** Stone clack, muffled giggle
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
none of its own (Common): Effects.luau's one Burst, a puff of four grit motes (B8AFA0) at the Feet every 4 s, falling; a Bob idle of 0.12 studs every 0.8 s (the hop); no light, no glow region. The rig adds the motion: the cairn wobbles, the front feet shuffle, the stone squashes on each hop

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
