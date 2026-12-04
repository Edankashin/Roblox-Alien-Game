# Ezekiel — Legendary

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Skaddle | Existing ID: Skaddle | World: 2

Design intent: snow owl, tiny skis, frosty crest; echo of Skadi

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L5, Build L5, Spark L5; legacy height: 3.43 studs; ride: Hover. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, wings, crest, goggles, scarf, skis
- **Idle Signature:** Adjusts goggles by wing gesture; scarf flutters
- **Locomotion:** Ski glide on compatible surfaces, wing-assisted hover if supported
- **Work Animation:** Swift delivery gesture using existing job
- **Discovery Cue:** Soft snow spray and distant wing flutter
- **Capture Reveal:** Wing spread, ski spin and snowflake landing
- **Audio Direction:** Owl hoot, ski swish, brass chime
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 2.5 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
touches the ground (Legendary, Effects.luau): a snow flurry of six flakes circles its body (the Orbit at Body), frost ski-tracks trail between its skis (the Trail from FrontL to FrontR), flakes drift down off its crest at 3 a second (the Emitter at Top) and a cold periwinkle light hangs over the crest (pulse 3 s); every 10 s the gust (the flourish): a burst of twenty-two flakes off its skis and a ring of frost rolling out on the ground (the RingPulse at Feet); it hovers a little; in the rig the four wings beat, the crest crystals glimmer, the ear tufts flick and the scarf end swings, and the gust lifts it in a hop and a full turn with every wing flared and the scarf streaming

## v4 visual review
Native source: 257 × 206; dedicated candidate board: 1448 × 1086. Original wing cropped; verify both wings, goggles, scarf and skis; no unapproved accessories.
