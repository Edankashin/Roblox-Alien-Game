# Ruckus — Epic

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Thunderhog | Existing ID: Thunderhog | World: 1

Design intent: hedgehog, lightning quills

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Spark L3, Build L3; legacy height: 3.45 studs; ride: Sprint. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, head, legs, layered quill groups, armor
- **Idle Signature:** Quills ripple from front to back; paw scrape
- **Locomotion:** Heavy short charge steps, quill follow-through
- **Work Animation:** Controlled quill discharge at job contact
- **Discovery Cue:** Distant small rumble and local spark
- **Capture Reveal:** Quills flare then one contained thunder ring
- **Audio Direction:** Low grunt, dry thunder snap
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 1.7 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
kept on the body (Epic), five layers in Effects.luau: a storm-yellow arc flickers across its back between the quill rows (BackL to BackR, eight segments), sparks leave the back at 5 a second, a violet light, a yellow catchlight sparkles in its star eyes every 4.5 s, and the signature: every 6 s and on the flourish the quills discharge a crackle of twelve sparks. The flourish (every 8 s) is that discharge: a hop, the bolt popping, the lightning rods and the tail whipping, a squash on landing

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
