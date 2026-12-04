# Iris — Epic

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Gloomoth | Existing ID: Gloomoth | World: 1

Design intent: moth, crystal wings

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L3, Spark L4; legacy height: 3.46 studs; ride: not assigned. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, antenna pair, four wing panels, legs, crystal ornaments
- **Idle Signature:** Slow wing open-close; crystal glints travel along edges
- **Locomotion:** Hover and bank with deliberate wing strokes
- **Work Animation:** Wing flutter while handling existing station task
- **Discovery Cue:** Small refracted color patch
- **Capture Reveal:** Four wings unfold into prism-shaped light fan
- **Audio Direction:** Glass chime, soft flutter
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.7 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
kept on the body (Epic), five layers in Effects.luau: a lilac glint twinkles on the left wing (BackL) and a pale blue one on the right (BackR) every 3 s, a slow lilac dust drifts down from the back at 4 a second, a violet light pulses on the back, and the signature: every 7 s and on the flourish the wings shake out a burst of fourteen pink prism sparkles. The flourish (every 10 s) is a wing-shake: a hop, the fore and hind wings flared, the antennae swishing and the gold shard leaping

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
