# Gloop — Common

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Glimmo | Existing ID: Glimmo | World: 1

Design intent: jelly firefly

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Spark L1; legacy height: 2.5 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, lure joints, wings, face, feet
- **Idle Signature:** Bulb swings and jelly gently squishes
- **Locomotion:** Bouncy hovering with tiny wing flicks
- **Work Animation:** Pulse lure at assigned station
- **Discovery Cue:** A faint warm glint
- **Capture Reveal:** Soft jelly bounce and yellow sparkle
- **Audio Direction:** Rubbery plop, tiny bell
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.65 s target; repeat 0.65 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
none of its own (Common): Effects.luau's one Sparkle, the firefly yellow FFE066 at the Back (the bulb) every 3 s, 0.14 studs for half a second; a Hover idle of 0.25 studs over 2.4 s; no light, no glow region. The rig adds the motion: the covers flick, the bulb swings, the tendrils trail and the bell pulses

## v4 visual review
Native source: 306 × 232; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
