# Mitt — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Flufflet | Existing ID: Flufflet | World: 2

Design intent: snowball, knitted scarf, mitten ears

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L1; legacy height: 2.5 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, face, earmuffs, scarf tail, feet
- **Idle Signature:** Shivers once; scarf tip wiggles
- **Locomotion:** Tiny stomps with fluffy bounce
- **Work Animation:** Hug small work prop and shuffle
- **Discovery Cue:** Small puff of snow
- **Capture Reveal:** Soft snow puff and scarf flick
- **Audio Direction:** Muffled squeak, fabric brush
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Common, one layer (Effects.luau): a Burst of one pixel snowflake (F2F6FA) drifts down onto its head every 6 s and melts; the idle breathes 2.5 percent every 2.8 s; no light; the mitten ears flick, the scarf tail swings and the ball rocks in the rig

## v4 visual review
Native source: 307 × 187; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
