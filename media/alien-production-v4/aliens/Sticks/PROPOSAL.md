# Sticks — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Twiglet | Existing ID: Twiglet | World: 1

Design intent: stick bug, leaf hat

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L1; legacy height: 2.49 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, six legs, leaf hat, antennae, tail
- **Idle Signature:** Antennae nod asynchronously; hat tilts
- **Locomotion:** Six-leg alternating tripod gait
- **Work Animation:** Brace and tug lightweight items
- **Discovery Cue:** A loose leaf drifts down
- **Capture Reveal:** Leaf-shaped confetti
- **Audio Direction:** Wood taps, dry leaf rustle
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
none of its own (Common): Effects.luau's one Burst, a single leaf (9CB84A, the PixelLeaf sprite, spinning) letting go of the Top every 8 s and drifting down for 3 s; a Bob idle of 0.08 studs every 1.2 s; no light, no glow region. The rig adds the motion: the hat sways, the antennae nod, the twig wags and the whole stick rocks

## v4 visual review
Native source: 307 × 232; dedicated candidate board: 1448 × 1086. Verify six legs across all views; image count inconsistent.
