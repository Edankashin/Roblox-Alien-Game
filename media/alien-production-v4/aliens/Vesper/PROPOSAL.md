# Vesper — Epic

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Shimmerlynx | Existing ID: Shimmerlynx | World: 2

Design intent: lynx, glowing aurora crest, purrs in colours

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L3, Spark L4; legacy height: 3.42 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, ears, legs, tail chain, crystal crest, rune socket
- **Idle Signature:** Aurora colors drift through crest; catlike purr and ear flick
- **Locomotion:** Agile cat gait with crystal tail lag
- **Work Animation:** Paw tap timed to job; brief rune pulse
- **Discovery Cue:** Small moving aurora patch
- **Capture Reveal:** Aurora crest fans out in a prismatic wave
- **Audio Direction:** Layered purr, short crystal tone
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.7 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
kept on the body (Epic, Effects.luau): a mint aurora trail waves off its crest back to its tail (the Trail from Top to Tail), violet motes rise off the crest at 4 a second (the Emitter at Top), a mint light on the crest pulses every 3 s, every 6 s it purrs in colours, a burst of twelve pink twinkles off the crest (the flourish Burst at Top), and a catchlight winks in its eyes every 5 s (the Sparkle at Eyes); the crest, the ear tufts and the tail tip glow and step through violet, mint and pink every 6 s (the glow cycle); it bobs gently; in the rig the crest ribbons wave, the ears flick, the whiskers twitch and the tail sways, and every 12 s it hops into a full turn with the crest swished

## v4 visual review
Native source: 306 × 188; dedicated candidate board: 1536 × 1024. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
