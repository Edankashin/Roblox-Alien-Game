# Boris — Rare

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Rocklobber | Existing ID: Rocklobber | World: 1

Design intent: crab, boulder claws

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L3; legacy height: 3.12 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, claws L/R, eight legs, shell, face
- **Idle Signature:** Claws tap together; rocky shell shifts
- **Locomotion:** Sideways crab scuttle
- **Work Animation:** Grip and lower resource with claw
- **Discovery Cue:** A loose amber rock rattles
- **Capture Reveal:** Claws close then stone chips fan outward
- **Audio Direction:** Stone knock, cheerful clack
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.2 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
a soft light (Rare), three layers in Effects.luau: a warm amber light pulsing on its left claw (FrontL) where the gem sits; every 5 s the claws clack and a puff of six grey grit chips falls from that claw; a gold sparkle on the right claw's gem (FrontR) every 3 s. The flourish (every 9 s) raises both boulders overhead, hops and clacks them twice

## v4 visual review
Native source: 306 × 211; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
