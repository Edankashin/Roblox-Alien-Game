# Fidget — Uncommon

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Flapsicle | Existing ID: Flapsicle | World: 2

Design intent: bat, icicle wings, hangs upside down from nothing

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — review against original before implementing.

Legacy job: Spark L2; legacy height: 2.88 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, ears, wing pair, face, feet
- **Idle Signature:** Hangs upside down during idle if safe; ears twitch
- **Locomotion:** Quick flutter and tiny hover corrections
- **Work Animation:** Hover beside station; wing flick at contact
- **Discovery Cue:** A short wing rustle
- **Capture Reveal:** Quick upside-down flip and icy flecks
- **Audio Direction:** High chirp, thin ice tinkle
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.85 s target; repeat 0.85 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
Uncommon, two layers (Effects.luau): an Emitter sheds pixel frost flakes (BFE9FF) falling from BackL at 2 a second, and a lilac Sparkle (C9B8FF) twinkles at BackR every 3.5 s, the second colour; the idle flaps the wings 20 degrees every 0.5 s; no light; the wings beat, the ears twitch, the perch shimmers and it sways in the rig

## v4 visual review
Native source: 306 × 188; dedicated candidate board: 1536 × 1024. Purple bat with cyan membranes; verify ear and wing silhouette, avoid new role labels.
