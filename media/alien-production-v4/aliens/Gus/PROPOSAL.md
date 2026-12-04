# Gus — Uncommon

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Snailbyte | Existing ID: Snailbyte | World: 1

Design intent: snail, metal shell

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L2; legacy height: 2.75 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, eye stalks, shell, beacon, foot
- **Idle Signature:** Eye stalks look independently; spiral glints
- **Locomotion:** Slow creeping ripple; no wheeled locomotion
- **Work Animation:** Brace shell and move gathered item
- **Discovery Cue:** A small lime light blinks in a cave
- **Capture Reveal:** Spiral briefly lights in sequence
- **Audio Direction:** Quiet mechanical tick, happy squeak
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.85 s target; repeat 0.85 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
two touches (Uncommon): Effects.luau's pale glint Sparkle (D6E6F2) on the shell at the Back every 4 s and a slow copper mote (E8A15A, the second colour) drifting off it at 0.8 a second; a Bob idle of 0.05 studs over 2.8 s; no light, no glow region. The rig adds the motion: the feelers wave out of step, the dish turns, the body creeps

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
