# Boo — Epic

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Spookum | Existing ID: Spookum | World: 1

Design intent: round ghost, pumpkin grin, drifts an inch off the ground

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L3, Spark L4; legacy height: 3.46 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, pumpkin head, hat, wing pair, ghost tail, candle
- **Idle Signature:** Hat tip wiggles; pumpkin grin flickers gently
- **Locomotion:** Bobbing hover and short ghost-tail swish
- **Work Animation:** Spectral wings flutter at job contact
- **Discovery Cue:** A little blue flame flickers around a corner
- **Capture Reveal:** Pumpkin grin brightens; witch hat spins once; spirit wings fan
- **Audio Direction:** Playful hollow laugh, soft pop
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.7 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
kept on the body (Epic): Effects.luau's pumpkin-orange Light (FF9F1C) at the Mouth pulsing every 2.4 s, so the grin glows from inside; a ghost-white mist (E9E2FF) pooling at the Feet at 3 a second; ember flickers (FFB347) rising off the Top at 2.5 a second; its signature Burst, a ring of twelve violet wisps (C77DFF) every 5 s and on the flourish (the boo); a violet Sparkle at the Tail every 3 s; a Hover idle of 0.35 studs over 3 s. On the model the tatter tips, the little lantern's face, the lock's keyhole and the back emblem's eyes are violet glow cells. The rig adds the motion and the flourish: the arms wave, the hem and tatters stir, the stem sways, a little jack-o'-lantern floats and turns at its side, and every 10 s it says boo (a squash, a hop and a full turn, the arms flung wide)

## v4 visual review
Native source: 306 × 211; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
