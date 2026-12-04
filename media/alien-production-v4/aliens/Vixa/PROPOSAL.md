# Vixa — Rare

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Sparkfox | Existing ID: Sparkfox | World: 1

Design intent: fox, glowing paintbrush tail

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Build L3; legacy height: 3.1 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, ears, four legs, tail chain, armor
- **Idle Signature:** Ear twitch; charged paintbrush tail curls
- **Locomotion:** Quick quadruped trot, tail traces short arc
- **Work Animation:** Tail gestures with energy at existing station
- **Discovery Cue:** Short cyan flicker along ground
- **Capture Reveal:** Tail draws one lightning stroke around body
- **Audio Direction:** Buzzy fox chirp, electric zip
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.2 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
a soft light (Rare), three layers in Effects.luau: ember sparks rise off the brush tip at 6 a second, an amber light pulses at the tail, and every 4 s a gold sparkle where the paint drop falls from the brush and reforms. The flourish (every 8 s) is a painter's twirl: a hop and a full turn with the brush sweeping a stroke, the ears flared and the drop leaping

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1536 × 1024. Orange electric fox only; preserve original intricate armor/tail; reject purple tech fox substitutions.
