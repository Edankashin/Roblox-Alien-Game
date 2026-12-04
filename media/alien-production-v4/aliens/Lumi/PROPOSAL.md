# Lumi — Uncommon

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Lanternewt | Existing ID: Lanternewt | World: 1

Design intent: newt, glowing tail

Original artwork: approved_source.png (original archive status: contact sheet crop; preliminary). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Spark L2; legacy height: 2.75 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, four legs, tail chain, lantern
- **Idle Signature:** Lantern swings gently; dorsal dots pulse
- **Locomotion:** Low newt trot, tail follows in arcs
- **Work Animation:** Illuminate work station cosmetically while performing job
- **Discovery Cue:** Warm pinprick of light
- **Capture Reveal:** Lantern swings forward and releases amber motes
- **Audio Direction:** Glass tick, quiet croak
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 0.85 s target; repeat 0.85 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
two touches (Uncommon): Effects.luau's held amber glow sprite (FFA94D, PixelHalo) breathing at the Tail lamp, and one warm cream mote (FFE2A8, the second colour) rising off it every 2 s; a Breathe idle of 2 degrees over 2.6 s; no light (that starts at Rare), no glow region. The rig adds the motion: the lamp tail sways, the feathery gills flutter and the body breathes

## v4 visual review
Native source: 307 × 211; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
