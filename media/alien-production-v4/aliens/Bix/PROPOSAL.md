# Bix — Uncommon

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Buzzlebee | Existing ID: Buzzlebee | World: 1

Design intent: bee, tiny backpack

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L2; legacy height: 2.58 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, wing pair, legs, goggles, pack
- **Idle Signature:** Buzz in place; adjust goggles with body tilt
- **Locomotion:** Quick dart and hover, gentle banking
- **Work Animation:** Carry assigned item under body
- **Discovery Cue:** A brief pollen drift
- **Capture Reveal:** Small honey-yellow hexagonal burst
- **Audio Direction:** Soft buzz, leather buckle click
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.85 s target; repeat 0.85 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
two touches (Uncommon): Effects.luau's yellow pollen Emitter (FFD84D) at the Back, 3 motes a second drifting down for 1.3 s, and a white Sparkle at BackL every 2.5 s, the second colour; a Flap idle on its wings (25 degrees, 0.14 s); no light, no glow region. The rig adds the motion: the four wings beat, the antennae nod, the stinger wags and the body hovers

## v4 visual review
Native source: 310 × 232; dedicated candidate board: 1448 × 1086. Verify antennae and wing count from original/live rig; candidate may omit features.
