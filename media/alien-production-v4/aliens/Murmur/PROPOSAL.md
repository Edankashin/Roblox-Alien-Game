# Murmur — Legendary

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Nebulyn | Existing ID: Nebulyn | World: 1

Design intent: a small nebula cloud with two bright eyes and a trailing tail of stars

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Build L4, Spark L5; legacy height: 3.5 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, cloud lobes, orbit ring, eyes, star nodes, trailing cloud
- **Idle Signature:** Slow amorphous cloud drift; eyes twinkle; ring rotates
- **Locomotion:** Soft floating swirls without violent distortion
- **Work Animation:** Cloud curls gently around work prop
- **Discovery Cue:** Two star motes drift toward spawn
- **Capture Reveal:** Nebula gathers into a star cluster then relaxes into cloud
- **Audio Direction:** Airy hum, distant mellow chimes
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 2.5 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
touches the ground (Legendary): Effects.luau's four white stars orbiting the Body (radius 0.6, a lap in 6 s), a violet trail (B79CFF) from the Tail, cream twinkles (FFF6D8) streaming back off the Tail at 6 a second, a violet light (8F6BFF) on the Body pulsing every 3.4 s, violet puffs (9D7BFF) round the Body at 4 a second, and the flourish every 12 s, a burst of 24 white twinkles, with the tier's gold ground ring and orbit in its pale gold accent (FFE9A8); a Hover idle of 0.45 studs over 3.2 s. On the model the stars, the sparkle crosses and the tail's tip are cream glow cells. The rig adds the motion and the flourish: the tail swishes, the top puff breathes, the shoulder stars bob and turn, the ringed planet circles, the fallen star twinkles, and every 12 s it hops and turns once round with its tail swishing, the stars leaping and the planet popping

## v4 visual review
Native source: 310 × 211; dedicated candidate board: 1536 × 1024. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
