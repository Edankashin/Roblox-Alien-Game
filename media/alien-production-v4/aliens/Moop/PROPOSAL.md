# Moop — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Mossbop | Existing ID: Mossbop | World: 1

Design intent: moss ball, eyes

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L1; legacy height: 2.87 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, leaf pair, face
- **Idle Signature:** Leaf tips unfold; shy blink and tiny bounce
- **Locomotion:** Short waddles with leaf lag
- **Work Animation:** Nudge and lift small gathered items
- **Discovery Cue:** One leaf rustles near the existing spawn
- **Capture Reveal:** Two petals and a soft pop
- **Audio Direction:** Leaf rustle, tiny chirrup
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
none (Common): the sprout's two leaves unfurl and fold every 6 s and the spore bobs beside it, procedural moves of the sprout and float parts; no particles, no light

## v4 visual review
Native source: 307 × 232; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
