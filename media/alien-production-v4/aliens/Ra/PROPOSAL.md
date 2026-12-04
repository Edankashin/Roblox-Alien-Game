# Ra — Cosmic

Status: proposed visual reconstruction and motion direction; not implemented or geometry-verified.

Source key: Radish | Existing ID: Radish | World: 1

Design intent: radiant radish, sun disk; echo of Ra

Original artwork: approved_source.png (original archive status: full sheet). Candidate: candidate_board.png — compare against original; not engineering truth.

Legacy job: Gather L5, Build L5, Spark L5; legacy height: 3.5 studs; ride: Hover. Never change gameplay from these proposals.

## Animation / effects direction
- **Rig Modules:** root, face, leaf cluster, halo, root limbs, ornaments
- **Idle Signature:** Slow solar disk rotation; leaves sway in phase
- **Locomotion:** Regal hovering drift with root tips curling
- **Work Animation:** Sun medallion pulses during assigned work
- **Discovery Cue:** Warm star-shaped glint and golden mote drift
- **Capture Reveal:** Solar disk aligns; rays unfold once then settle
- **Audio Direction:** Warm bronze chime, short ascending chord
- **Attachments (proposed semantic aliases):** FX_Root, FX_Work, FX_Capture, FX_Signature. Map to existing rig names rather than rename live dependencies.
- **Capture:** first 3.5 s target; repeat 0.9 s max; skip/reduced effects supported.

## Model acceptance
Match silhouette and signature anatomy to source; preserve visible ornaments and palette without inventing hidden geometry. Compare clean hero/front/side/back/top views from the actual reconstructed mesh, neutral lighting, same scale, VFX off. Keep separate animatable parts; no pedestal or terrain; eliminate hidden/internal voxel faces; use existing collision and size contract. Every generated scale, part count, color code, job, ID and label is provisional. Do not ship an incorrect candidate.

## Existing behavior to preserve or explicitly reconcile
to the sky: the rays, the orb, the motes, the forehead gem, the pendant and the wing tips glow and step through gold, amber and white every 2 s; the halo turns once in 12 s; eight satellites orbit the root; a ground ring of light; a sunlight trail while it hovers; the flourish (every 12 s) is a hop and a full turn with the wings flared, the disk popping and the orb leaping, the moment Effects.luau can hang a flare and a column of light on (World.RigAnimator.OnFlourish)

## v4 visual review
Native source: 1254 × 1254; dedicated candidate board: 1448 × 1086. Compare all visible anatomy, colors and detail to original; do not treat generated dimensions or rarity/job labels as authoritative.
