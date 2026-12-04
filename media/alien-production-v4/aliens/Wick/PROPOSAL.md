# Wick — Rare

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Wisplet | Existing ID: Wisplet | World: 1

Design intent: will-o'-the-wisp, a floating lantern flame with a shy face

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Spark L3; legacy height: 3.49 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, flame core, lantern frame, handle, wisps, face
- **Idle Signature:** Flame curls within frame; handle gently rocks
- **Locomotion:** Slow floating drift, wisps lag behind
- **Work Animation:** Warm light pulse at existing work marker
- **Discovery Cue:** Single pale-blue wisp near spawn
- **Capture Reveal:** Lantern opens visually in light only; wisp spiral re-forms
- **Audio Direction:** Soft glass bell, breathy flicker
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.2 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
a soft light (Rare): Effects.luau's cold blue Light (9BE7FF, brightness 1.2, range 2.6) on the Body pulsing every 1.4 s, a faint wisp mote of the same blue rising off the Body at 0.7 a second, and a lilac Sparkle (C9A8FF) at the Top every 2.5 s; a Hover idle of 0.5 studs over 2.8 s. On the model the flame tip, the tongue tip and the flamelet tips are lilac glow cells. The rig adds the motion and the flourish: the tip flickers, the tongue licks, the bail swings, the flamelets bob and circle, and every 9 s it ducks, hops and spins with the bail swishing

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
