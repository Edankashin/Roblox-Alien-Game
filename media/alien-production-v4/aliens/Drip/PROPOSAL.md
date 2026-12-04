# Drip — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Drippo | Existing ID: Drippo | World: 2

Design intent: icicle drop, stubby legs, drips when nervous

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L1; legacy height: 2.5 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, body, icicle tip, arms, feet, face
- **Idle Signature:** Nervous drip; compresses and rebounds
- **Locomotion:** Small waddles with water wobble
- **Work Animation:** Tap assigned work prop; drop falls at contact
- **Discovery Cue:** One water droplet splashes
- **Capture Reveal:** Single droplet splash, cheerful hop
- **Audio Direction:** Plink, tiny water splash
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Common, one layer (Effects.luau): a Burst of one meltwater drop sprite (A9D6F5) falls from the Mouth every 3 s; the idle bob is 0.06 studs every 1.6 s; no light; the arm waves, the drip stretches and the fallen bead wobbles in the rig

## v4 visual review
Native source: 310 × 187; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
