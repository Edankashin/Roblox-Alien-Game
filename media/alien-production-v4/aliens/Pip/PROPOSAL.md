# Pip — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Puffpuff | Existing ID: Puffpuff | World: 1

Design intent: dandelion puff, face

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Build L1; legacy height: 2.5 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, puff shell, leaf collar, stem, face
- **Idle Signature:** Puff gently expands; single seed drifts
- **Locomotion:** Light floating bob with stem lag
- **Work Animation:** Lean into a carry or build task
- **Discovery Cue:** One drifting seed
- **Capture Reveal:** Puff expands then settles in seed motes
- **Audio Direction:** Airy puff, soft whistle
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
none of its own (Common): Effects.luau's one Burst, a single white seed (FFFFFF, the PixelSeed sprite) lifting off the Top every 5 s and floating away for 3.5 s; a Spin idle, one slow turn on the spot in 16 s; no light, no glow region. The rig adds the motion: the loose seed bobs and drifts, the seeds on the puff sway, the two leaves rise and fall

## v4 visual review
Native source: 306 × 232; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
