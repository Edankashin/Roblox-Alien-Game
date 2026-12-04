# Naps — Rare

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Capybubble | Existing ID: Capybubble | World: 2

Design intent: capybara, tangerine hat, snores bubbles

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Build L3; legacy height: 3.25 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, four feet, fruit hat, face, bubble socket
- **Idle Signature:** Eyes half-close; snore bubble rises and pops
- **Locomotion:** Slow capybara walk; fruit hat bobs
- **Work Animation:** Leisurely carry with a little head tilt
- **Discovery Cue:** A drifting bubble glints
- **Capture Reveal:** Bubble expands and pops into small rainbow droplets
- **Audio Direction:** Soft snore, bubble pop
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.2 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
a soft light (Rare, Effects.luau): three snore bubbles drift out of its nose every 4 s (the Burst at Mouth, pale aqua), a soft teal light breathes on its body (pulse 3.4 s) and a white sparkle winks on its tangerine every 4 s (the Sparkle at Halo); the body breathes 3 percent; in the rig its three lit bubbles bob and circle, its ears twitch and the tangerine's leaf sways, and every 9 s it snorts awake: a hop and a full turn, ears flared, bubbles popping up, the leaf swishing

## v4 visual review
Native source: 257 × 206; dedicated candidate board: 1448 × 1086. Capybara with fruit hat; check original accessories and bubble effect rather than alternate dream creature.
